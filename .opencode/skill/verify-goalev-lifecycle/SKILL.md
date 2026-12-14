---
name: verify-goalev-lifecycle
description: 用 TLC 模型检查 goalev 生命周期与准入台账状态机（生命周期：准入、降级、日落、supersedes、goal 重评、复活；台账：双验载入、伪造拒载、台账权威）。当 spec/设计规格-v0.md 的生命周期或准入台账语义、票据 005/008/010/011/012 的裁定被修订，或相关实现落仓时，改动前后各跑一次。
---

# verify-goalev-lifecycle

## 验证什么

goalev 的两组状态机承诺：

生命周期模型（goalev_lifecycle.tla，七条不变量）：

1. NoUngatedFormal：formal 卡必经 judge 准入（含 supersede 准入）。
2. FormalCap：正式区卡数不超封顶（抽象为 2）。
3. NoSelfSup / NoCycle2 / NoCycle3 / SupLinkConsistent：supersedes 无环、被替代者必标 superseded。
4. NoStaleFormal：路由中的 formal 卡判据戳等于当前 goal 版本（011 的「无失效判据窗口」）。

准入台账模型（goalev_admission.tla，v0.2 C4 三条不变量）：

1. LoadableVerified：载入集合内每张卡都过双验（status formal ∧ admission.log 台账行）。
2. LedgerAuthority：台账行的卡只处于 formal 或 demoted（降级保行，全程不删除）。
3. LoadableBackedByLedger：载入集合恒为台账子集（手写 status 无台账 → 拒载）。

## 怎么跑

工作目录必须是本仓 verification/。JDK 与 jar 的实际路径：

```
cd /home/yanchengyu/workspace/goal/verification
/home/yanchengyu/.local/share/tla/jdk11/bin/java -cp /home/yanchengyu/.local/share/tla/tla2tools-1.8.0.jar tlc2.TLC -deadlock -continue -config goalev_lifecycle.cfg goalev_lifecycle.tla
```

准入台账模型（v0.2 C4 双验语义，同目录同跑法）：

```
cd /home/yanchengyu/workspace/goal/verification
/home/yanchengyu/.local/share/tla/jdk11/bin/java -cp /home/yanchengyu/.local/share/tla/tla2tools-1.8.0.jar tlc2.TLC -deadlock -continue -config goalev_admission.cfg goalev_admission.tla
```

`-deadlock` 必带：全体卡退役、goal 到顶是合法终态，缺它 TLC 提前终止并漏报（2026-12-12 首跑实证）。完整探索约 3 秒、11,159 可达态（154,258 states generated）。

## 怎么读结果

预期（v0.2 起）：**两主模型全绿**——生命周期（154,258 态、0 剩队、3 秒）与准入台账（343 distinct 态、深度 10、秒级）。任何不变量变红都是回归或模型失真：先按 /statechart 技能读反例（它把不变量违反转成白话最短路径），再判断是改模型还是报规格缺陷。发现与修复史见 verification/RESULTS.md（F1 复活重准入；F2 失效待议移出路由含一次筛版本条件误诊更正；台账模型初版把防线建在卡状态层、更正到载入面拒载）。

反例不是原始转储的可读形态。用 pstack 的 /statechart 技能解读：它会给出「哪几步走到违规态」的白话路径。/statechart 的命令与路径随版本变化，以该技能本体为准，不要从别处抄。

## 负控制（检查器有牙齿）

```
cd /home/yanchengyu/workspace/goal/verification
/home/yanchengyu/.local/share/tla/jdk11/bin/java -cp /home/yanchengyu/.local/share/tla/tla2tools-1.8.0.jar tlc2.TLC -deadlock -config goalev_lifecycle_broken.cfg goalev_lifecycle_broken.tla
```

负控制模型故意植入五处破坏（无门禁晋升、无视容量、自环、二元环、三元环），并保留 v0 原语义两处（无约束复活、旧筛版本条件）。此跑必须秒级报红；若它全绿，说明不变量或模型被改坏，检查无效。七不变量逐项探针证据见 RESULTS.md；负控制在 FormalCap 与 NoStaleFormal 上的红同时证明 v0.1 两项修复是承重的（回退任一即重新打开缺口）。

## 覆盖记录

- 规格真源：spec/设计规格-v0.md v0.1 §3（judge 契约、feedback 账本）、§4（状态机、复活重准入、重评、修订记录）。票据裁定：005（准入三态、人审三类）、008（K=3、N=30、supersedes；复活原字面已在 v0.1 收紧为重准入）、010（查重近撞三路）、011（版本戳筛、合入即重评、hold 移出路由）。
- 模型文件：verification/goalev_lifecycle.tla（主）、goalev_lifecycle_broken.tla（负控制）、两个 .cfg、RESULTS.md。
- 覆盖记录：生命周期模型覆盖 spec §3/§4（票据 005/008/010/011）；准入台账模型覆盖 spec §5 第 5 条与 apply/judge SKILL.md 的 v0.2 增补（票据 012-Q2 C4）。改动对应面时两个模型各跑各的。
- 同步提交：037295b（2026-12-14，v0.3 五件套时的两模型全绿：生命周期 154,258 态、台账 343 distinct）。
- 抽象边界：20 卡封顶抽象为 2；K=3 计为 neg∈0..3；N=30 天计为布尔；goal 版本界 1 到 2；人审、文件系统、staging 不可见不在模型内。

## 改动后怎么更新

1. 规格生命周期语义变动：先改 goalev_lifecycle.tla 对应动作与注释里的票据号，重跑主模型与负控制，把新结果写进 RESULTS.md，再移动本文件的同步提交号。确认模型描述新语义后才动同步提交。
2. 生命周期实现代码落仓：本模型继续作设计级不变量源；另建对代码的黑盒验证技能（走 create-verification-skill）。
3. F1/F2 已于 v0.1 修复（spec b8aedac、模型 e211438），主模型全绿；RESULTS.md 保留 v0 失败面与反例路径作回归对照。回退任一修复语义时，负控制对应探针红即预警。
4. 超范围（人审、查重细节、eval/ 协议）不在本技能内；需要时另立模型。
