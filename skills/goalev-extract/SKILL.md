---
name: goalev-extract
description: goalev 经验提取。任务会话收尾时由被进化 agent 主动调用，从本会话上下文按模板提炼条件化经验卡入暂存区，落盘前两级查重与近撞处置。用于「提取经验」「会话收尾沉淀经验」。
---

# goalev-extract

## 何时用

任务会话收尾时调用（goalev 规格触发语义，006-Q2）。不装自动钩子。无 server 无工具调用，本技能只编排会话内动作。

## 流程

1. 定位目标仓。判据层在 `goals/<agent>/goal.md`，经验区在 `experiences/`。目录不存在则按需脚手架（003-Q3）。**goal.md 缺失时指引调 goalev-setup**（grilling 式逐问起草，用户裁定判据卡，005-Q4 人审后生效）；判据就位前不得提取候选卡。
2. 读 goal.md 判据卡。候选经验须可挂到某条判据的观测指标（判据外置原则）。
3. 从本会话上下文提炼条件化经验卡，模板固定：

   - frontmatter（六字段封闭集，票 001）：`name: <域>-<规则>`（kebab-case，003-Q4）；`description:` 写清什么情境用哪条规则（路由面，约 100 tokens）；`metadata:` 键为 goal_version（落卡时判据版本号）、status、supersedes、domain（001）。
   - 正文四节（004-Q1）：条件化规则（若情境则规则）、适用边界、反例/失效场景（失败轨迹摘录加依据，004-Q4）、证据链（可核验引用：仓路径、commit、issue）。

4. 落盘前两级查重（010-Q1），扫描范围限定**本 agent 目录域**（`experiences/{staging,formal}/<agent>/`，多 agent 同仓不互扫，防跨 agent 并库）：
   - 一级 name 精确撞。扫本 agent 域内 staging 与 formal 现存卡，目录名相同即撞。
   - 二级 description 近撞（010-Q2）。判准为「同情境加同动作」，材料不同不算近撞（新证据走合入）。
5. 近撞处置三路（010-Q3）：
   - 佐证增强。合入既有卡，更新反例节，依据级可升（Direct > Supported > Inferred）。
   - 新旧更替。建新卡，旧卡标 superseded 并移出常驻路由，属高影响须人审（005-Q4）。
   - 性质不明。转待议，留 judge 裁（005 三态）。
6. 留痕。每次查重处置在 `experiences/.feedback/ledger.md` 追加一行：撞了哪张、走了哪路、判近撞理由（010-Q4）。
7. 新卡落 `experiences/staging/<agent>/<域>-<规则>/SKILL.md`，goal_version 取当前 goal.md 版本号（011-Q2）。

## 边界

- 候选卡未过 judge 不塑造行为。staging 完全不可见（004-Q3）。
- 不判断经验好坏。好坏由 judge 按判据卡裁（评判者分离）。
- 不做 memexp 毕业桥（007）。本技能与 memexp 零耦合。
