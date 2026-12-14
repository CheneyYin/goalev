#!/usr/bin/env bash
# doctor.sh —— goalev 目标仓实例体检（只读，exit 0=值得驱动）
set -u
GOALEV=/home/yanchengyu/workspace/goal
TARGET=${GOALEV_TARGET:-/home/yanchengyu/workspace/grape-demo}
pass=0; fail=0
ok(){ echo "PASS: $1"; pass=$((pass+1)); }
bad(){ echo "FAIL: $1"; fail=$((fail+1)); }

# 1. 目标仓 goal.md 在且结构面齐
[ -f "$TARGET/goals/grape-ask/goal.md" ] && ok "目标仓 goal.md 在" || bad "goal.md 缺失"
grep -q 'goal_version' "$TARGET/goals/grape-ask/goal.md" 2>/dev/null && ok "goal_version 字段在" || bad "goal_version 缺失"
for f in 目标陈述 子目标拆解 判据卡区; do
  grep -q "## $f" "$TARGET/goals/grape-ask/goal.md" 2>/dev/null && ok "goal.md 三节含 $f" || bad "goal.md 缺节 $f"
done
# 2. 五件套安装面（grape-demo 实测四张@7420c04——v0.3 setup 未装，如实断言现状）
n=$(ls "$TARGET/.agents/skills/" 2>/dev/null | grep -c '^goalev-')
[ "$n" -ge 4 ] && ok "目标仓安装 ${n} 张 goalev skill（≥4）" || bad "安装仅 ${n} 张"
for s in goalev-apply goalev-extract goalev-feedback goalev-judge; do
  [ -f "$TARGET/.agents/skills/$s/SKILL.md" ] && ok "$s 在目标仓安装" || bad "$s 未安装"
done
[ -f "$TARGET/skills-lock.json" ] && ok "skills-lock 哈希锁在" || bad "skills-lock 缺失"
# 3. goalev 本体仓门禁（黑盒依赖本体自洽）
out=$(bash "$GOALEV/.opencode/skill/verify-goalev-repo/check.sh" 2>&1 | tail -1)
echo "$out" | grep -q 'FAIL 0' && ok "goalev 本体仓门禁全绿" || bad "本体门禁：$out"

echo "----"; echo "PASS ${pass} / FAIL ${fail}"
[ "$fail" = 0 ]
