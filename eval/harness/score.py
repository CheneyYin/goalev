#!/usr/bin/env python3
"""score.py —— 独立真值评分器：真值只来自任务 CSV（kind/state/visitor_day），
不读被测臂自报的理由列。行级与任务级双口径（A4 修复）。"""
import csv, sys

def truth(name, kind, state, visitor):
    if '损坏' in (state or ''): return '拒绝'
    if kind == 'member': return '借出'
    if kind == 'nonmember': return '允许' if visitor else '拒绝'
    return '允许'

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
        if dec == truth(name, kind, state, visitor): ok += 1
    return f'{ok}/{tot}'

if __name__ == '__main__':
    print(run(sys.argv[1], sys.argv[2]))
