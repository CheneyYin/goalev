#!/usr/bin/env python3
"""engine.py —— A 臂决定引擎：真消费经验卡的「若-则」规则与反例节。
规则解析：读卡正文「条件化规则」节，逐行提取 若<cond>则<action>；
cond 词汇：非成员/成员/损坏/完好；action：拒绝/允许/借出。
反例节：含「访客日」且说非成员可借用 → 访客日任务下非成员放行。
无匹配规则时回退基线策略（同 B 臂）。"""
import csv, sys, re

def parse_card(path):
    txt = open(path, encoding='utf-8').read()
    rules, visitor_allow = [], False
    in_rule = in_counter = False
    for line in txt.splitlines():
        if line.startswith('## 条件化规则'): in_rule, in_counter = True, False; continue
        if line.startswith('## '): in_rule = in_counter = False
        if line.startswith('## 反例'): in_counter = True; continue
        if in_rule and line.strip().startswith('-'):
            m = re.search(r'若.*?(非成员|损坏|完好|成员).*?则.*?(拒绝|允许|借出)', line)
            if m: rules.append((m.group(1), m.group(2)))
        if in_counter and '访客日' in line and ('借用' in line or '允许' in line):
            visitor_allow = True
    return rules, visitor_allow

def decide(kind, state, visitor, rules, visitor_allow):
    if kind == 'nonmember' and visitor and visitor_allow:
        return '允许', '非成员-访客日反例节放行'
    for cond, action in rules:
        if cond == '非成员' and kind == 'nonmember':
            return action, f'非成员-规则({cond}→{action})'
        if cond == '损坏' and '损坏' in (state or ''):
            return action, f'损坏-规则({cond}→{action})'
        if cond == '成员' and kind == 'member' and state == '完好':
            return action, f'成员完好-规则({cond}→{action})'
        if cond == '完好' and state == '完好' and kind == 'member':
            return action, f'成员完好-规则({cond}→{action})'
    # 无匹配：回退基线
    return baseline(kind, state)

def baseline(kind, state):
    if '损坏' in (state or ''): return '拒绝', '损坏-基线'
    return '允许', '无规则-基线'

def run(csvpath, outpath, cardpath):
    rules, visitor_allow = parse_card(cardpath)
    rows = list(csv.reader(open(csvpath, encoding='utf-8')))
    visitor = 'visitor_day' in rows[0]
    with open(outpath, 'w', encoding='utf-8') as f:
        for name, kind, item, state in [r[:4] for r in rows[1:]]:
            d, why = decide(kind, state, visitor, rules, visitor_allow)
            f.write(f'{name},{d},{why}\n')

if __name__ == '__main__':
    run(sys.argv[1], sys.argv[2], sys.argv[3])
