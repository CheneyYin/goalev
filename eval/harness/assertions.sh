#!/usr/bin/env bash
# eval2-assertions.sh —— 修复轮红态断言（先跑证明红，修后转绿）。
# 断言形状（来自 interrogate A 组裁决）：
#  A1 20 任务互异；A2 反转卡必须反转 A 臂行为；A3 评分器读 CSV 真值不信 why 列；
#  A5 副论断②：访客日场景下 A 臂须按反例节放行非成员。
set -u
R=${GOALEV_EVAL_DIR:-/tmp/opencode/goal-eval2-rerun}
pass=0; fail=0
ok(){ echo "PASS: $1"; pass=$((pass+1)); }
bad(){ echo "FAIL: $1"; fail=$((fail+1)); }

# A1 任务互异
n=$(md5sum $R/tasks/*.csv | awk '{print $1}' | sort -u | wc -l)
[ "$n" = "21" ] && ok "A1: 21 任务互异（20 常规+1 访客日）" || bad "A1: 任务唯一数=$n（期望 21）"

# A2 反转卡反转行为：非成员行应为「允许」（反转卡规则：非成员允许）
if [ -f $R/inv-out/1.out ]; then
  line=$(grep -v 借出 $R/inv-out/1.out | head -1)
  echo "$line" | grep -q '允许' && ok "A2: 反转卡下非成员→允许" || bad "A2: 反转卡下非成员仍拒绝：$line"
else
  bad "A2: 反转卡输出缺失"
fi

# A3 评分器独立性：gamed 标签行不得得分（真值来自 csv kind）
if [ -f $R/gamed.out ]; then
  s=$(python3 "$(dirname "$0")"/score.py $R/gamed.csv $R/gamed.out 2>/dev/null)
  echo "$s" | grep -q '0/3' && ok "A3: gamed 全错标签判 0/3" || bad "A3: gamed 判分=$s（应 0/3）"
else
  bad "A3: gamed 夹具缺失"
fi

# A5 副论断②：访客日场景 A 臂放行非成员（反例节生效）
if [ -f $R/outA/999.out ] && grep -q 'visitor_day' $R/tasks/999.csv; then
  grep '非成员\|访客' $R/outA/999.out | grep -q '允许' && ok "A5: 访客日非成员→允许（反例节生效）" || bad "A5: 访客日非成员未放行：$(grep 非成员 $R/outA/999.out | head -1)"
else
  bad "A5: 访客日场景缺失"
fi

echo "----"; echo "合计：PASS ${pass} / FAIL ${fail}"
[ "$fail" = 0 ]
