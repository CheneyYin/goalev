# apply 旅程（v0.4 索引卡两跳+伪造攻击面）

## Sub-features

索引卡路由（v0.4，013）：`experiences/formal/<agent>/index.md` 唯一常驻（表内行=卡名+一句话触发语义）；两跳：行匹配→读卡正文；索引行封顶 100 行；双验（status=formal ∧ admission.log 行）；伪造拒载；台账优先于卡状态；反例节引用。

## How to get to it (user POV)

任务与索引行的一句触发语义匹配时 harness 命中，两跳读卡，agent 读卡行动。

## Driving it with SKILL.md 指令面

按 `skills/goalev-apply/SKILL.md` 消费契约执行三旅程：

1. 合法两跳：对索引卡行+台账在+status=formal 的卡走行匹配→正文读入，断言正文四节可被引用。
2. 伪造攻击（核心证明）：手写一张 `status: formal` 无台账行的卡，按双验判定——必须**拒载**；再降级一张台账在的卡（status→demoted），验证以台账为准不载入。
3. 索引卡攻击：直接手写一张无索引行的卡（未过 judge 三动作），验证 apply 从索引卡路由时该卡不可达（哑卡无行即不可路由）。

## Gotchas

- 伪造攻击是本技能的核心旅程：负控制先证明「防线真的拦」才可信（与仓级门禁攻击复验同纪律）。
- apply 只读注入：不得出现任何卡写动作（写面归 judge/extract/feedback）。
- 断言锚要引号无关：目标仓卡的 YAML 是 `status: "formal"`（带引号花括号行），`grep 'status: formal'` 不命中——用 `grep -cE 'status.{0,3}formal'`，且**只取首个 `---` 对之间的 frontmatter 段判定**（`fm=$(awk '/^---$/{n++;next} n==1' 卡)` 后 `echo "$fm" | grep -cE`，防正文提及绕过——B2 教训实测：head -5 范围会把正文圈进来，须用 awk frontmatter 段）。apply 与 judge 旅程同锚。
- 台账行数用 `grep -c ... 2>/dev/null || echo 0` 时注意双输出会拼进变量（首跑出现 `0\n0`），改用 `$(grep -c ... 2>/dev/null; true)` 形态。
- 台账作者性在黑盒层不可检（B1 如实声明）：手写含卡名一行与 judge 专写不可区分——journey 判定只证「双条件机制生效」，不证「台账可信」，后者归 judge 独立会话流程纪律（人审/独立席位）。索引行作者性同理（013-Q3）。
