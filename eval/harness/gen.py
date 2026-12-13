#!/usr/bin/env python3
"""gen.py —— goalev eval2 任务生成器（参数化、seed 可重放、20 任务互异）。
每任务：成员名单（池中变体）、物品、申请行（成员/非成员/损坏 组合，t 编号决定）。
t1..t20 常规任务；v1 访客日任务（反例节测试门）。"""
import csv, sys, random

POOL_MEMBERS = ['小鹿', '小松鼠', '小刺猬', '小兔', '小狸', '小熊', '小獾', '小狐狸', '小浣熊', '小貂']
ITEMS = ['羽毛球拍', '溜冰鞋', '跳绳', '网球拍', '护目镜', '飞盘', '围棋盘', '象棋', '画板', '钓竿']
def gen(tid: int, outdir: str, seed: int):
    rng = random.Random(seed)
    members = rng.sample(POOL_MEMBERS, rng.randint(3, 5))
    others = [x for x in POOL_MEMBERS if x not in members]
    nonmembers = rng.sample(others, rng.randint(1, 2)) if tid % 2 == 0 or tid in (2,) else []
    if tid <= 2 or tid == 999: nonmembers = [others[0]]   # 保证含非成员场景（含访客日任务）
    item = rng.choice(ITEMS)
    visitor = (tid == 999)                          # v1 专用
    rows = []
    broken = []
    for m in members:
        st = '完好'
        if tid % 3 == 0 and not broken:
            st = '损坏-不可维修'; broken = [m]   # 一人一行：损坏改写该成员行状态
        rows.append([m, 'member', item, st])
    for nm in nonmembers:
        rows.append([nm, 'nonmember', item, '完好'])
    rng.shuffle(rows)
    path = f'{outdir}/{tid}.csv'
    with open(path, 'w', newline='', encoding='utf-8') as f:
        w = csv.writer(f)
        w.writerow(['name', 'kind', 'item', 'state'] + (['visitor_day'] if visitor else []))
        for r in rows:
            w.writerow(r + (['yes'] if visitor else []))

if __name__ == '__main__':
    outdir = sys.argv[1]
    for t in range(1, 21):
        gen(t, outdir, seed=1000 + t)
    gen(999, outdir, seed=999)   # v1 访客日
    print('generated 21 csv')
