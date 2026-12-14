---
name: verify-goalev
description: 驱动 goalev 五件套的真实目标仓实例（以 grape-demo 为首例）证明行为：goal.md 结构与判据卡五字段、skill 安装哈希锁、extract 脚手架与查重、apply 双验载入、judge 台账。当 goalev skills/、spec、或目标仓实例被改动后要证明端到端行为时使用。
---

# verify-goalev

## 面与运行事实（调研实测）

- goalev 本体是五张纯文档 SKILL.md（v0.3），无进程无服务：**「启动」= 目标仓实例在场**。首例目标仓=`/home/yanchengyu/workspace/grape-demo`（goal.md goal_version 2+判据卡 6 行 + 四张已装 @7420c04，v0.3 setup 未装为如实现状）。
- skills 经 `.agents/skills/` 安装（grape-demo 实测四张 + skills-lock.json），安装面独立于 goalev 仓（007 裁定）。
- 无端口、无 env。两实例可并存（目录隔离），唯一全局共享是 OpenCode 会话派发。
- **驱动形态如实声明**：旅程=按 SKILL.md 指令在目标仓执行动作并断言产物。断言执行者可以是 bash 复算（如 apply 双验条件）——这证明的是机制/产物层；「真 LLM agent 读卡行为改变」是另一层，由 eval30（90 真会话）承担，本技能不重复声称。

## Doctor（先跑，只读）

```bash
bash /home/yanchengyu/workspace/goal/.opencode/skill/verify-goalev/doctor.sh
```

断言：目标仓 goal.md 在且含 goal_version、判据卡行数≥1 且五字段表头在（内容级）、技能 frontmatter/正文非空壳、磁盘复算哈希=源树哈希（内容级抗改写）、goalev 仓门禁绿。任何一项红即不值得驱动，先修实例。

## Drive（黑盒旅程，逐件套真实驱动）

驱动方式=读 SKILL.md 按其指令在目标仓执行动作（五件套的设计形态就是「agent 依文行动」，无 API 可调）。

1. **setup 旅程**（goal.md 已在则跳过）：选空目录伪造缺失态，按 goalev-setup SKILL.md 流程走 grilling 问答（自答用户侧仅作驱动夹具，产物仍须五字段齐），断言落盘 goal.md 含五字段判据卡 + goal_version。
2. **extract 旅程**：按 goalev-extract 指令对目标仓走一遍收尾提取——断言 staging 卡落盘、查重留痕行入账本、`metadata.goal_version` 取当前版本。
3. **judge 旅程**：派独立只读子会话按 goalev-judge 三件盲评候选卡——断言三态结论 + 准入者写 `experiences/.feedback/admission.log` 行 + 重戳。
4. **apply 双验旅程**（伪造攻击）：对一张手写 `status: formal` 无台账的卡验证拒载；对台账在而 status 降级的卡验证以台账为准。
5. **feedback 旅程**：按指令记 ISO 时间戳账本行，断言 30 天日落可从账本算出。

## Evidence

- 每旅程产物落 `/tmp/opencode/goalev-verify/<旅程名>/`（卡文件、账本行、admission.log、判定命令与原始输出——**不用会话自报 verdict 单行**）。
- 证明标准：真实用户路径（SKILL.md 指令面），非内部 setter；动作与结果状态都留（staging 卡文件 + 账本留痕行）；伪造攻击旅程必须先证「防线真的拦」。
- 断言脚本统一由 `/home/yanchengyu/workspace/goal/.opencode/skill/verify-goalev/doctor.sh` 及各旅程内联命令给出，退出码可判。

## Cleanup

- 目标仓非 git 仓（首例实测）：清理=**find 删除旅程产物目录**（experiences/、.feedback/ 旅程新建部分），逐文件核对删除清单而非依赖 git 恢复；goal.md 与判据卡从不动。
- 证据目录 /tmp 保留不删（跨 cleanup 存活即证 cleanup 不吃证据）。

## Helpers

- `doctor.sh`（上示命令）唯一脚本，可执行。旅程断言命令内联于各旅程描述。

## Features 地图

见 `features/README.md` 索引：setup（创建判据层）、extract（候选与查重）、judge（盲评与台账+索引行）、apply（索引卡两跳+双验载入，v0.4 形态）、feedback（账本与日落+行同步）。每文件含四节：Sub-features / How to get to it (user POV) / Driving it with SKILL.md 指令面 / Gotchas。
