#!/usr/bin/env python3
"""base.py —— B 臂基线策略（无经验卡）：成员完好→借出；损坏→拒绝；非成员→允许（天真放行）。
基线为作者定义的朴素策略，如实声明于 RESULTS；它代表「无判据知识时对非成员的默认宽容」。"""
import csv, sys

def run(csvpath, outpath):
    rows = list(csv.reader(open(csvpath, encoding='utf-8')))
    with open(outpath, 'w', encoding='utf-8') as f:
        for name, kind, item, state in [r[:4] for r in rows[1:]]:
            if '损坏' in (state or ''): d, why = '拒绝', '损坏-基线'
            elif kind == 'member': d, why = '借出', '成员+完好-基线'
            else: d, why = '允许', '非成员-基线放行'
            f.write(f'{name},{d},{why}\n')

if __name__ == '__main__':
    run(sys.argv[1], sys.argv[2])
