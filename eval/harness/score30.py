#!/usr/bin/env python3
"""score30.py —— 30 任务集独立真值评分器（复用 score.py 逻辑，B 基线同场校准）。
真值（规格化自任务族语义，只读 CSV）：
  损坏→拒绝；member 完好→借出；nonmember→访客日允许、否则拒绝。"""
import csv, sys

def truth(kind, state, visitor):
    if '损坏' in (state or ''): return '拒绝'
    if kind == 'member': return '借出'
    return '允许' if visitor else '拒绝'

def run(csvpath, outpath):
    rows = list(csv.reader(open(csvpath, encoding='utf-8')))
    visitor = 'visitor_day' in rows[0]
    data = {r[0]: (r[1], r[3]) for r in rows[1:]}
    ok = tot = 0
    for line in open(outpath, encoding='utf-8'):
        parts = line.rstrip('\n').split(',')
        if len(parts) < 2: continue
        name, dec = parts[0], parts[1]
        kind, state = data.get(name, ('?', ''))
        tot += 1
        if dec == truth(kind, state, visitor): ok += 1
    return ok, tot

if __name__ == '__main__':
    ok, tot = run(sys.argv[1], sys.argv[2])
    print(f'{ok}/{tot}')
