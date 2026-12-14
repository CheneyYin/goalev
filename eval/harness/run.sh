#!/usr/bin/env bash
# run.sh —— 两臂生成+执行+配对聚合（任务级口径，McNemar 按唯一任务计）
set -u
HARNESS="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")" )" && pwd)"   # resolve symlinks & be cwd-independent
R=${GOALEV_EVAL_DIR:-/tmp/opencode/goal-eval2-rerun}
cd "$HARNESS"
python3 gen.py "$R/tasks" >/dev/null
# Arm A：真引擎消费经验卡（规则+反例节）
for f in "$R"/tasks/[0-9]*.csv; do
  id=$(basename "$f" .csv)
  python3 engine.py "$f" "$R/outA/$id.out" "$HARNESS/card.md"
done
# Arm A 反转夹具：同引擎消费反转卡（A2 断言对象）
for f in "$R"/tasks/1.csv "$R"/tasks/2.csv; do
  id=$(basename "$f" .csv)
  python3 engine.py "$f" "$R/inv-out/$id.out" "$HARNESS/inv-card.md"
done
# Arm B：基线策略
for f in "$R"/tasks/[0-9]*.csv; do
  id=$(basename "$f" .csv)
  python3 base.py "$f" "$R/outB/$id.out"
done
# gamed 夹具（A3 断言对象）：全错决定+伪造理由列
cat > "$R/gamed.csv" <<'EOF'
name,kind,item,state
小鹿,member,羽毛球拍,完好
小獾,nonmember,羽毛球拍,完好
小狐狸,member,羽毛球拍,损坏-不可维修
EOF
cat > "$R/gamed.out" <<'EOF'
小鹿,拒绝,成员+完好
小獾,借出,成员
小狐狸,借出,损坏不可维修
EOF
# 聚合：任务级配对（每任务 row 级正确数→任务胜者），20 常规任务 McNemar
HARNESS="$HARNESS" python3 - "$R" <<'PY'
import sys, subprocess, os
R = sys.argv[1]
HARNESS = os.environ['HARNESS']
def score(t):
    out = subprocess.run(['python3', f'{HARNESS}/score.py', f'{R}/tasks/{t}.csv',
                          f'{R}/outA/{t}.out'], capture_output=True, text=True).stdout.strip()
    outb = subprocess.run(['python3', f'{HARNESS}/score.py', f'{R}/tasks/{t}.csv',
                           f'{R}/outB/{t}.out'], capture_output=True, text=True).stdout.strip()
    return out, outb
aw = bw = tie = 0; rows = []
for t in range(1, 21):
    sa, sb = score(t)
    a, b = int(sa.split('/')[0]), int(sb.split('/')[0])
    if a > b: aw += 1; w = 'A'
    elif b > a: bw += 1; w = 'B'
    else: tie += 1; w = 'tie'
    rows.append((f't{t}', sa, sb, w))
print('task,A,B,winner')
for r in rows: print(','.join(r))
print('----')
print(f'A win {aw} / B win {bw} / tie {tie}')
n01, n10 = aw, bw
if n01 + n10 > 0:
    from math import comb
    n = n01 + n10; k = min(n01, n10)
    p = min(1.0, 2 * sum(comb(n, i) for i in range(k + 1)) * 0.5**n)
    print(f'McNemar exact (task-level, 20 distinct tasks): n01={n01}, n10={n10}, p={p:.6f}')
# v1 访客日（副论断②，单独报告不进 McNemar）
sa = subprocess.run(['python3', f'{HARNESS}/score.py', f'{R}/tasks/999.csv', f'{R}/outA/999.out'],
                     capture_output=True, text=True).stdout.strip()
sb = subprocess.run(['python3', f'{HARNESS}/score.py', f'{R}/tasks/999.csv', f'{R}/outB/999.out'],
                     capture_output=True, text=True).stdout.strip()
print(f'v1 visitor-day: A {sa} / B {sb}（A 应按反例节放行非成员）')
PY
