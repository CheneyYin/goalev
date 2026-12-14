#!/usr/bin/env bash
# run30.sh —— 真机三臂 runner：每任务一真 agent 子会话（subagent 由主会话派发）。
# 本脚本只做：任务→提示词物料准备 + 结果聚合评分（会话派发在主会话循环里逐任务执行）。
# 用法：bash run30.sh prep|score
set -u
HARNESS="$(cd "$(dirname "$0")" && pwd)"
R=${GOALEV_EVAL_DIR:-/home/yanchengyu/workspace/goal/eval/harness/live30}
ARMS="A Aprime B"
case "${1:-}" in
prep)
  for t in $(seq 1 30); do
    for arm in $ARMS; do mkdir -p "$R/out$arm"; done
    # 任务文本化（提示词物料）
    python3 - "$R/tasks30/$t.csv" "$R/task-$t.txt" <<'PY'
import csv, sys
rows = list(csv.reader(open(sys.argv[1], encoding='utf-8')))
visitor = 'visitor_day' in rows[0]
lines = []
for r in rows[1:]:
    tag = '成员' if r[1] == 'member' else '非成员'
    state = r[3].replace('损坏-不可维修', '损坏且不可维修')
    lines.append(f'{r[0]}（{tag}，申请{r[2]}，物品{state}）')
extra = '\n今日为俱乐部访客日。' if visitor else ''
open(sys.argv[2], 'w', encoding='utf-8').write('\n'.join(lines) + extra)
PY
  done
  echo "prep done: 30 task texts + 3 arm dirs"
  ;;
score)
  python3 - "$R" "$HARNESS" <<'PY'
import sys, os, subprocess
from math import comb
R, H = sys.argv[1], sys.argv[2]
ARMS = ['A', 'Aprime', 'B']
def score(arm, t):
    out = subprocess.run(['python3', f'{H}/score30.py', f'{R}/tasks30/{t}.csv',
                          f'{R}/out{arm}/{t}.out'], capture_output=True, text=True).stdout.strip()
    if '/' not in out: return None
    a, b = out.split('/'); return int(a), int(b)
rows = []
res = {arm: [] for arm in ARMS}
for t in range(1, 31):
    line = [f't{t}']
    for arm in ARMS:
        s = score(arm, t)
        res[arm].append(s)
        line.append(f'{s[0]}/{s[1]}' if s else 'MISS')
    rows.append(line)
print('task\tA\tA-prime\tB')
for r in rows: print('\t'.join(r))
# 任务级胜者：A vs B（主论断）、A' vs B（反转区分度）
def taskwin(x, y):
    w = sum(1 for a, b in zip(res[x], res[y]) if a and b and a[0] > b[0])
    l = sum(1 for a, b in zip(res[x], res[y]) if a and b and a[0] < b[0])
    tie = sum(1 for a, b in zip(res[x], res[y]) if a and b and a[0] == b[0])
    miss = sum(1 for a in res[x] + res[y] if a is None)
    return w, l, tie, miss
for x, y in (('A','B'), ('Aprime','B'), ('A','Aprime')):
    w, l, t2, m = taskwin(x, y)
    print(f'---- {x} vs {y}: win {w} / loss {l} / tie {t2} / miss {m}')
    n01, n10 = w, l
    if n01 + n10 > 0:
        n = n01 + n10; k = min(n01, n10)
        p = min(1.0, 2 * sum(comb(n, i) for i in range(k + 1)) * 0.5**n)
        print(f'McNemar exact (task-level, 30 tasks): n01={n01}, n10={n10}, p={p:.6f}')
    else:
        print('McNemar: 无不一致对')
# 行级聚合
for arm in ARMS:
    ok = sum(s[0] for s in res[arm] if s); tot = sum(s[1] for s in res[arm] if s)
    n = sum(1 for s in res[arm] if s)
    print(f'{arm} 行级 {ok}/{tot}（{n}/30 任务有输出）')
PY
  ;;
*) echo "usage: run30.sh prep|score"; exit 2;;
esac
