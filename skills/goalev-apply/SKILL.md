---
name: goalev-apply
description: goalev 经验应用。经 harness 原生渐进披露路由，description 命中时载入正文指导当前任务，agent 可主动引用反例节避坑。用于任务执行期经验复用；本技能只声明消费契约，无独立动作。
---

# goalev-apply

## 何时用

无显式调用。formal 区经验卡的 description 常驻路由面（约 100 tokens/卡，票 001），任务与 description 匹配时 harness 载入正文（004-Q1）。goalev 不自建检索器。

## 消费契约

1. **挂载（v0.2）**：命中时读目标仓 `experiences/formal/<agent>/<域>-<规则>/SKILL.md`，按 description 索引选卡载正文。staging 隔离= formal 路径约定加 frontmatter status=formal 双条件，任一不满足即不载。
2. **双验（v0.2）**：载入前查 `experiences/.feedback/admission.log` 有该卡记录；手写 status 无台账即拒载，不一致以台账为准并提示报警。
3. 命中卡正文四节按序生效：条件化规则先判情境（若情境则规则），适用边界划定范围，反例节给出「除非」路径，证据链供核验。
4. 反例节可被主动引用于避开错误路径（009 副论断②）。遇到与本卡情境相似但反例节覆盖的情形，先避坑再考虑规则的适用性。
5. 任务收尾时向 feedback 技能回报本任务用了哪些卡（006-Q3），命中即记账。

## 边界

- 常驻封顶 20 卡（004-Q2）。满员后新卡准入挤出零命中卡，由 judge 准入流程执行，本技能不处理挤出。
- 只读注入。本技能不写任何文件、不修改经验卡。
- 只消费 formal 区（004-Q3）。staging 卡不可见，不参与路由。
- 遇到命中卡与当前判据冲突（goal_version 戳旧于 goal.md 版本号），提示「goal 已变更，该卡待重评」，不自行裁决（011）。
