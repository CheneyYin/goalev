# extract 旅程

## Sub-features

会话收尾提取；goal.md 判据锚定；两级查重（name 精确撞 + description 近撞「同情境+同动作」）；近撞三路处置；一行留痕入账本；goal_version 戳。

## How to get to it (user POV)

被进化 agent 任务收尾时主动调用，从本会话上下文提炼条件化经验卡入 staging。

## Driving it with SKILL.md 指令面

在目标仓按 `skills/goalev-extract/SKILL.md` 流程执行（会话上下文用一段演示轨迹充当），产出一张候选卡。断言：

```bash
ls experiences/staging/<agent>/<域>-<规则>/SKILL.md  # 卡落盘
head -5 experiences/staging/<agent>/<域>-<规则>/SKILL.md | grep -E 'goal_version'  # 戳=当前版本（frontmatter 范围）
grep -E '撞|查重|近撞' experiences/.feedback/ledger.md 2>/dev/null  # 留痕行词根（A4：不绑单一措辞）
```

## Gotchas

- goal.md 缺失时必须指引 setup 而非提取——这本身是断言点（C3 闭合行为）。
- 查重扫描限本 agent 域（C5 语义），驱动时不得跨 agent 误并。
