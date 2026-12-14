# apply 旅程（含伪造攻击面）

## Sub-features

formal 卡会话内读入挂载（v0.2 C1）；双验（status=formal ∧ admission.log 行）；伪造拒载；台账优先于卡状态；反例节引用。

## How to get to it (user POV)

任务与卡 description 匹配时 harness 命中载入，agent 读卡行动。

## Driving it with SKILL.md 指令面

按 `skills/goalev-apply/SKILL.md` 消费契约执行两旅程：

1. 合法载入：对台账在且 status=formal 的卡走读入，断言正文四节可被引用（反例节命中避坑场景）。
2. 伪造攻击（核心证明）：手写一张 `status: formal` 无台账行的卡，按双验逻辑判定——必须**拒载**；再降级一张台账在的卡（status→demoted），验证以台账为准不载入。断言即旅程判定本身（防线在载入面非卡状态——TLA+ 台账模型 I3 的行为面复现）。

## Gotchas

- 伪造攻击是本技能的核心旅程：负控制先证明「防线真的拦」才可信（与仓级门禁攻击复验同纪律）。
- apply 只读注入：不得出现任何卡写动作（写面归 judge/extract/feedback）。
- 断言锚要引号无关：目标仓卡的 YAML 是 `status: "formal"`（带引号花括号行），`grep 'status: formal'` 不命中——用 `grep -cE 'status.{0,3}formal'`（本技能首证实跑的实测教训）。
- 台账行数用 `grep -c ... 2>/dev/null || echo 0` 时注意双输出会拼进变量（首跑出现 `0\n0`），改用 `$(grep -c ... 2>/dev/null; true)` 形态。
