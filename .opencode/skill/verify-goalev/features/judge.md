# judge 旅程

## Sub-features

独立只读子会话盲评三件；三态结论（准入/驳回/待议）；准入写回 status+重戳+admission.log 台账行；核物证不核人证；批量重评模式。

## How to get to it (user POV)

候选卡在 staging 后由用户/流程触发评审；goal 变更合入后触发批量重评。

## Driving it with SKILL.md 指令面

派一个独立子会话按 `skills/goalev-judge/SKILL.md` 盲评驱动夹具产出的候选卡。断言（v0.2 C4 核心）：

```bash
grep '<卡名>' experiences/.feedback/admission.log 2>/dev/null  # 台账行在
grep -E 'status.{0,3}formal' experiences/formal/<agent>/<卡>/SKILL.md 2>/dev/null  # 准入卡状态+戳（YAML 引号无关锚）
```

## Gotchas

- 台账是 judge 专写：驱动夹具若由提取会话代写台账即攻击（见 apply 旅程伪造面）。
- 结论三态缺一即旅程不完整（待议=退回补证也是合法终态）。
