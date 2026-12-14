#!/usr/bin/env bash
# verify-goalev-repo：goal 仓一致性控制检查。真源=.opencode/skill/verify-goalev-repo/SKILL.md
# 退出码 0=全绿，1=有失败项。八族检查：票据/规格/四件套契约/eval 产物/TLC 全绿/负控制逐项红/技能锚定/工作树。
set -u
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$REPO"
JDK=/home/yanchengyu/.local/share/tla/jdk11/bin/java
JAR=/home/yanchengyu/.local/share/tla/tla2tools-1.8.0.jar
pass=0; fail=0
ok(){ echo "PASS: $1"; pass=$((pass+1)); }
bad(){ echo "FAIL: $1"; fail=$((fail+1)); }

# 1. 票据闭环
closed=0; missing_res=0
for f in issues/0[0-9][0-9]-*.md; do
  case "$f" in issues/000-*) continue;; esac
  if grep -q '^status: closed' "$f"; then
    closed=$((closed+1))
    grep -q '^## Resolution' "$f" || { bad "票据 $f 缺 Resolution 节"; missing_res=1; }
  fi
done
[ "$missing_res" = 0 ] && [ "$closed" -gt 0 ] && ok "闭票 ${closed} 张均含 Resolution"
decisions=$(sed -n '/^## Decisions so far/,/^## Not yet specified/p' issues/000-地图.md | grep -c '^- \[')
[ "$decisions" = "$closed" ] && ok "地图 Decisions 行数(${decisions})=闭票数(${closed})" \
  || bad "地图 Decisions 行数(${decisions})≠闭票数(${closed})"
# 后续批白名单：到达后新开的修订批票据显式列出（现无——012 已闭）
ALLOWED_OPEN="issues/000-地图.md issues/014-经验发布出口.md "
open_list=$(grep -l '^status: open' issues/0[0-9][0-9]-*.md | sort | tr '\n' ' ')
[ "$open_list" = "$ALLOWED_OPEN" ] && ok "前沿只剩地图（到达态）" \
  || bad "未预期未闭票据：${open_list}"

# 2. 规格完备
spec=spec/设计规格-v0.md
heads=('## 0. 结论' '## 1. goal 判据层' '## 2. 经验卡形态与仓布局' '## 3. 四张 SKILL.md 接口契约' '## 4. 生命周期与门禁' '## 5. judge 独立性机制' '## 6. 评测协议（预注册论断）' '## DoD' '## rationale')
miss=0
for h in "${heads[@]}"; do grep -qF "$h" "$spec" || { bad "规格缺章节：$h"; miss=1; }; done
[ "$miss" = 0 ] && ok "规格六件+DoD+rationale 章节齐"
annots=$(grep -oE '0[01][0-9]-Q[0-9]' "$spec" | wc -l)
[ "$annots" -ge 30 ] && ok "规格票号括注 ${annots} 处（≥30）" || bad "规格票号括注仅 ${annots} 处（<30）"
grep -qF 'v0 标定值' "$spec" && ok "阈值标定声明在" || bad "缺阈值标定声明"
grep -qF '## 修订记录' "$spec" && ok "修订记录节在（含 v0.1）" || bad "缺修订记录节"

# 3. 四件套契约门禁（gen-skills-check.sh，fail 传染）
gensk=$(bash .opencode/skill/gen-skills-check.sh)
genfail=$(echo "$gensk" | grep -c '^FAIL')
[ "$genfail" = 0 ] && ok "四件套契约门禁全绿（$(echo "$gensk"|grep -c '^PASS') 项）" \
  || { bad "四件套契约门禁 ${genfail} 项失败"; echo "$gensk" | grep '^FAIL'; }

# 4. eval 产物（claims/holdout/run-record/RESULTS 四件+关键锚）+ **harness 可复核链**（eval2 套件入仓，清 /tmp 后仍可重放）
for f in claims.md holdout.md run-record.md RESULTS.md; do
  [ -f "eval/$f" ] && ok "eval/$f 在" || bad "eval/$f 缺失"
done
[ -f eval/harness/run.sh ] && ok "eval/harness 复核链在" || bad "eval/harness 缺失（结论不可复核）"
[ -f eval/harness/run30.sh ] && ok "run30 复核链在" || bad "run30 缺失（真机结论不可复核）"
[ "$(find eval/harness/live30 -name '*.out' 2>/dev/null | wc -l)" -ge 90 ] && ok "真机 90 会话产物仓内存档（清 /tmp 仍可复核）" || bad "真机产物不在仓内（/tmp 依赖复发）"
bash eval/harness/live30-verify.sh >/dev/null 2>&1 && ok "live30 三臂产物哈希与清单一致（防篡改）" || bad "live30 产物哈希漂移（篡改或伪批次）"
grep -q '任务级' eval/RESULTS.md && grep -q 'McNemar' eval/RESULTS.md && grep -q '反转' eval/RESULTS.md \
  && ok "RESULTS 口径锚齐（任务级/McNemar/反转卡）" || bad "RESULTS 缺口径锚（任务级/McNemar/反转卡）"
nh=$(grep -cE '^[0-9a-f]{64}' eval/holdout.md)
[ "$nh" -ge 21 ] && ok "holdout 哈希 ${nh} 条（≥21）" || bad "holdout 哈希仅 ${nh} 条"

# 5. TLC 主模型全绿
out=$(cd verification && "$JDK" -cp "$JAR" tlc2.TLC -deadlock -continue -config goalev_lifecycle.cfg goalev_lifecycle.tla 2>&1)
echo "$out" | grep -q 'Model checking completed. No error has been found.' \
  && ok "TLC 主模型无不变量违反" || bad "TLC 主模型有违反"
echo "$out" | grep -q '0 states left on queue.' \
  && ok "TLC 完整探索（0 剩队）" || bad "TLC 探索未完成"

# 6. 负控制逐项探针（七不变量各单 cfg，首反例即停，秒级；逐项红）
cd verification
invred=0; invtot=0
for inv in NoUngatedFormal FormalCap NoSelfSup NoCycle2 NoCycle3 SupLinkConsistent NoStaleFormal; do
  invtot=$((invtot+1))
  printf 'SPECIFICATION Spec\nINVARIANT TypeOK\nINVARIANT %s\n' "$inv" > /tmp/opencode/probe.cfg
  r=$("$JDK" -cp "$JAR" tlc2.TLC -deadlock -config /tmp/opencode/probe.cfg goalev_lifecycle_broken.tla 2>&1 | grep -c "Invariant $inv is violated")
  [ "$r" -ge 1 ] && invred=$((invred+1)) || bad "负控制 $inv 未红（探针失效）"
done
[ "$invred" = "$invtot" ] && ok "负控制七不变量逐项全红（检查器有牙齿）"
# 台账负控制（v0.2）：两靶各自红
ainv=0
printf 'SPECIFICATION Spec\nINVARIANT TypeOK\nINVARIANT LoadableVerified\nINVARIANT LedgerAuthority\nINVARIANT LoadableBackedByLedger\n' > /tmp/opencode/probe2.cfg
r2=$("$JDK" -cp "$JAR" tlc2.TLC -deadlock -continue -config /tmp/opencode/probe2.cfg goalev_admission_broken.tla 2>&1)
echo "$r2" | grep -q 'Invariant LedgerAuthority is violated' && ainv=$((ainv+1)) || bad "台账负控制 LedgerAuthority 未红"
[ "$ainv" = 1 ] && ok "台账负控制红（双验靶有牙齿）"
cd "$REPO"

# 7. 技能锚定
for sk in verify-goalev-lifecycle verify-goalev-repo verify-goalev; do
  test -f .opencode/skill/$sk/SKILL.md && ok "$sk 技能在位" || bad "$sk 技能缺失"
done
# verify-goalev 本体锚（C3 修复：黑盒驱动技能纳入门禁，防内容删改）
[ -f .opencode/skill/verify-goalev/doctor.sh ] && ok "verify-goalev doctor 在位" || bad "verify-goalev doctor 缺失"
[ -x .opencode/skill/verify-goalev/doctor.sh ] && ok "doctor 可执行" || bad "doctor 不可执行"
for f in setup extract judge apply feedback; do
  test -f .opencode/skill/verify-goalev/features/$f.md && ok "verify-goalev 特性地 $f 在" || bad "特性地 $f 缺失"
done
# F3 修复：门禁锚 doctor 实跑输出（非词根在场）——doctor 在破坏实例上必须红、在真实例上必须绿
# F3 修复（防递归）：门禁锚 doctor 实跑输出。doctor 内嵌本体门禁时设 GUARD 跳过，此处直接调 doctor 但本体门禁段以 GUARD 短路——所以此处 doctor 实跑不嵌套 check。
dout=$(VERIFY_DOCTOR_NESTED=1 GOALEV_TARGET=/home/yanchengyu/workspace/grape-demo bash .opencode/skill/verify-goalev/doctor.sh 2>&1 | tail -1)
echo "$dout" | grep -q 'FAIL 0' && ok "doctor 实跑真实例绿（$dout）" || bad "doctor 实跑真实例红：$dout"
# 破坏实例负控制：克隆目标仓目录（轻量：仅必要面）→ 篡改一张技能 → doctor 必须红
D=/tmp/opencode/checksh-negctl; rm -rf $D; mkdir -p $D/.agents/skills $D/goals/grape-ask
cp /home/yanchengyu/workspace/grape-demo/goals/grape-ask/goal.md $D/goals/grape-ask/
cp /home/yanchengyu/workspace/grape-demo/skills-lock.json $D/
for s in goalev-apply goalev-extract goalev-feedback goalev-judge; do
  mkdir -p $D/.agents/skills/$s; cp /home/yanchengyu/workspace/grape-demo/.agents/skills/$s/SKILL.md $D/.agents/skills/$s/
done
printf '\nHACKED\n' >> $D/.agents/skills/goalev-apply/SKILL.md
dout2=$(VERIFY_DOCTOR_NESTED=1 GOALEV_TARGET=$D bash .opencode/skill/verify-goalev/doctor.sh 2>&1 | tail -1)
echo "$dout2" | grep -q 'FAIL' && [ "$(echo "$dout2" | grep -oE 'FAIL [0-9]+')" != 'FAIL 0' ] && ok "doctor 实跑破坏实例红（负控制有牙齿）" || bad "doctor 对破坏实例未红：$dout2"
rm -rf $D
sync=$(grep -oE '同步提交：[0-9a-f]+' .opencode/skill/verify-goalev-lifecycle/SKILL.md | head -1)
sync=${sync#*：}
if [ -n "$sync" ] && git rev-parse --verify --quiet "${sync}^{commit}" >/dev/null; then
  ok "lifecycle 技能同步提交 ${sync} 在 git 历史中"
else
  bad "技能同步提交无效（${sync}）"
fi

# 8. 工作树干净
if [ -z "$(git status --porcelain)" ]; then ok "工作树干净"; else bad "工作树有未提交变更"; fi

echo "----"
echo "合计：PASS ${pass} / FAIL ${fail}"
[ "$fail" = 0 ]
