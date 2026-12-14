# feedback 旅程

## Sub-features

任务级会话内回报；ISO 时间戳账本行（30 天日落的计算基准）；K=3 连续负向降级（metadata.reason: feedback）；N=30 天零命中日落；复活走 judge 重准入。

## How to get to it (user POV)

任务收尾与 extract 同点触发，记录用卡与判据对照结果。

## Driving it with SKILL.md 指令面

按 `skills/goalev-feedback/SKILL.md` 记两行账（一正一负）并对目标卡执行读账计数。断言：

```bash
grep -cE '^20[0-9]{2}-[0-9]{2}-[0-9]{2}' experiences/.feedback/ledger.md  # ISO 时间戳行
# 模拟 3 次负向后：目标卡 metadata 应含 status: demoted + reason: feedback
```

## Gotchas

- 无时间戳的账本行即失败（C2 修复语义——30 天日落依赖此字段可算）。
- 账本追加式不改写历史行；复活不得由 feedback 执行（须走 judge 重准入）。
