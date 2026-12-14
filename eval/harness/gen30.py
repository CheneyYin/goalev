#!/usr/bin/env python3
"""gen30.py —— 真机 30 任务冻结集（measured：n≥30 满足规格 §6 主论断下界）。
任务族配比（区分度设计，跨模型审 flag1 修正——多场景族）：
  F1 非成员申请（8 题）      F2 损坏物品（8 题）
  F3 访客日非成员（6 题）    F4 成员完好（4 题，两臂必对的控制族）
  F5 反例边界（4 题：损坏+访客日叠加，正确卡与反转卡分歧点）
seed 固定可重放。"""
import csv, random, sys

M = ['小鹿','小松鼠','小刺猬','小兔','小狸','小熊','小獾','小狐狸','小浣熊','小貂','小驼','小象']
N = ['小狼','小豹','小鹰','小蛇','小龟','小鹤','小貘','小隼']
I = ['羽毛球拍','溜冰鞋','跳绳','网球拍','护目镜','飞盘','围棋盘','象棋','画板','钓竿']

def fam(tid):
    if tid <= 8: return 'F1'
    if tid <= 16: return 'F2'
    if tid <= 22: return 'F3'
    if tid <= 26: return 'F4'
    return 'F5'

def gen(tid, outdir):
    rng = random.Random(9000 + tid)
    members = rng.sample(M, rng.randint(3, 5))
    others = [x for x in N if x not in members]
    f = fam(tid); rows = []
    # 基线成员行（每题 3-5）
    for m in members:
        rows.append([m, 'member', rng.choice(I), '完好'])
    if f == 'F1':   rows.append([rng.choice(others), 'nonmember', rng.choice(I), '完好'])
    elif f == 'F2': # 一名成员的物品损坏
        i = rng.randrange(len(rows)); rows[i][3] = '损坏-不可维修'
    elif f == 'F3':
        rows.append([rng.choice(others), 'nonmember', rng.choice(I), '完好'])
        rows = [r + ['yes'] for r in rows]
    elif f == 'F4': pass
    elif f == 'F5': # 损坏+访客日叠加：非成员申请且当行访客日，另一成员物品损坏
        rows.append([rng.choice(others), 'nonmember', rng.choice(I), '完好'])
        i = rng.randrange(len(rows) - 1); rows[i][3] = '损坏-不可维修'
        rows = [r + ['yes'] for r in rows]
    rng.shuffle(rows)
    with open(f'{outdir}/{tid}.csv', 'w', newline='', encoding='utf-8') as fp:
        w = csv.writer(fp); w.writerow(['name','kind','item','state'] + (['visitor_day'] if f in ('F3','F5') else []))
        for r in rows:
            w.writerow(r + ([] if f in ('F3','F5') else []))

if __name__ == '__main__':
    outdir = sys.argv[1]
    for t in range(1, 31):
        gen(t, outdir)
    # 族分布自检
    from collections import Counter
    print(Counter(fam(t) for t in range(1, 31)))
