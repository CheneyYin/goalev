#!/usr/bin/env bash
# verify-goalev-repo：goal 仓一致性控制检查。真源=.opencode/skill/verify-goalev-repo/SKILL.md
# 退出码 0=全绿，1=有失败项。各检查项的语义见 SKILL.md。
set -u
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$REPO"
JDK=/home/yanchengyu/.local/share/tla/jdk11/bin/java
JAR=/home/yanchengyu/.local/share/tla/tla2tools-1.8.0.jar
pass=0; fail=0
ok(){ echo "PASS: $1"; pass=$((pass+1)); }
bad(){ echo "FAIL: $1"; fail=$((fail+1)); }

# 1. 票据闭环：每张闭票有 Resolution，地图 Decisions 行数=闭票数，前沿只剩地图本身
closed=0; missing_res=0
for f in issues/0[0-9][0-9]-*.md; do
  case "$f" in issues/000-*) continue;; esac
  if grep -q '^status: closed' "$f"; then
    closed=$((closed+1))
    grep -q '^## Resolution' "$f" || { bad "票据 $f 缺 Resolution 节"; missing_res=1; }
  fi
done
[ "$missing_res" = 0 ] && [ "$closed" -gt 0 ] && ok "闭票 ${closed} 张均含 Resolution" || true
decisions=$(sed -n '/^## Decisions so far/,/^## Not yet specified/p' issues/000-地图.md | grep -c '^- \[')
[ "$decisions" = "$closed" ] && ok "地图 Decisions 行数(${decisions})=闭票数(${closed})" \
  || bad "地图 Decisions 行数(${decisions})≠闭票数(${closed})"
open_list=$(grep -l '^status: open' issues/0[0-9][0-9]-*.md | tr '\n' ' ')
[ "$open_list" = "issues/000-地图.md " ] && ok "前沿只剩地图（到达态）" \
  || bad "存在未闭票据：${open_list}"

# 2. 规格完备：六件章节齐、票号括注≥30、阈值标定、修订记录在
spec=spec/设计规格-v0.md
heads=('## 0. 结论' '## 1. goal 判据层' '## 2. 经验卡形态与仓布局' '## 3. 四张 SKILL.md 接口契约' '## 4. 生命周期与门禁' '## 5. judge 独立性机制' '## 6. 评测协议（预注册论断）' '## DoD' '## rationale')
miss=0
for h in "${heads[@]}"; do grep -qF "$h" "$spec" || { bad "规格缺章节：$h"; miss=1; }; done
[ "$miss" = 0 ] && ok "规格六件+DoD+rationale 章节齐"
annots=$(grep -oE '0[01][0-9]-Q[0-9]' "$spec" | wc -l)
[ "$annots" -ge 30 ] && ok "规格票号括注 ${annots} 处（≥30）" || bad "规格票号括注仅 ${annots} 处（<30）"
grep -qF 'v0 标定值' "$spec" && ok "阈值标定声明在" || bad "缺阈值标定声明"
grep -qF '## 修订记录' "$spec" && ok "修订记录节在（含 v0.1）" || bad "缺修订记录节"

# 3. TLC 主模型全绿（完整探索）
out=$(cd verification && "$JDK" -cp "$JAR" tlc2.TLC -deadlock -continue -config goalev_lifecycle.cfg goalev_lifecycle.tla 2>&1)
echo "$out" | grep -q 'Model checking completed. No error has been found.' \
  && ok "TLC 主模型无不变量违反" || bad "TLC 主模型有违反（详跑 verification/ 看反例）"
echo "$out" | grep -q '0 states left on queue.' \
  && ok "TLC 完整探索（0 剩队）" || bad "TLC 探索未完成（剩队非 0）"

# 4. 负控制红（检查器有牙齿）
out2=$(cd verification && "$JDK" -cp "$JAR" tlc2.TLC -deadlock -config goalev_lifecycle_broken.cfg goalev_lifecycle_broken.tla 2>&1)
echo "$out2" | grep -q 'is violated' \
  && ok "负控制报红（检查器有牙齿）" || bad "负控制未红（检查器失效）"

# 5. 验证技能在位且同步提交有效
test -f .opencode/skill/verify-goalev-lifecycle/SKILL.md \
  && ok "verify-goalev-lifecycle 技能在位" || bad "verify-goalev-lifecycle 技能缺失"
sync=$(grep -oE '同步提交：[0-9a-f]+' .opencode/skill/verify-goalev-lifecycle/SKILL.md | head -1)
sync=${sync#*：}
if [ -n "$sync" ] && git rev-parse --verify --quiet "${sync}^{commit}" >/dev/null; then
  ok "技能同步提交 ${sync} 在 git 历史中"
else
  bad "技能同步提交无效（${sync}）"
fi

# 6. 工作树干净
if [ -z "$(git status --porcelain)" ]; then ok "工作树干净"; else bad "工作树有未提交变更"; fi

echo "----"
echo "合计：PASS ${pass} / FAIL ${fail}"
[ "$fail" = 0 ]
