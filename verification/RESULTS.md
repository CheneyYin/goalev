# goalev 生命周期 TLA+ 验证结果（v0.1，2026-12-12）

- 工具：TLC2 2026.12.01（tla2tools-1.8.0.jar），JDK 11.0.33（/home/yanchengyu/.local/share/tla/jdk11）。
- 模型：goalev_lifecycle.tla（主，按规格 v0.1 语义建模）；goalev_lifecycle_broken.tla（负控制，含五处故意破坏与 v0 原语义两处）。
- 命令模板：`<jdk11>/bin/java -cp <tla2tools jar> tlc2.TLC -deadlock -continue -config <cfg> <tla>`（工作目录 verification/）。`-deadlock` 必带：全体卡退役、goal 到顶是合法终态，不加会提前终止（v0 首跑即因此漏报）。

## v0.1 修复验证（当前态）

- **主模型全绿**：154,258 states generated，11,159 distinct，**0 states left on queue**（完整探索），深度 20，2 秒，七不变量全部成立。
- 规格修订见 spec/设计规格-v0.md §4 与修订记录（commit b8aedac）。

## 发现与修复（v0 草案缺口 → v0.1）

**F1 复活无约束（真实规格缺口，已修）。** v0 反例（12 步）：Admit(c1) → 3 次负反馈 → Demote → c2、c3 填满 → 复活 c1（按 008-Q4 字面）→ 3 张 formal 超抽象封顶 2，且戳为旧版。修复：spec §4 复活=重新准入（judge 重审三态 + 容量门禁满员挤出 + 判据戳刷新）；模型 Revive 加同 Admit 的门禁与重戳。

**F2 失效判据窗口（含一次误诊更正，已修）。** v0 报告归因「hold 分支保持路由」。修复复核发现主因是**模型筛版本条件错编码**：`stamp < goalVersion` 比的是 bump 前旧版本，与所有卡戳恒等，永久筛空，重评整体空转——这是模型错误，规格原文「低于新版本」本是对的。规格侧 hold 分支的路由处置确也未定义。两处都修：筛条件改为比新版本（`goalVersion + 1`）；spec §4 hold 分支 demote 移出路由、裁定 keep 后走复活重准入。反例路径保留作回归证据（v0 踪：Admit(c1) 戳 1 → Bump → c1 仍 formal 带旧戳）。

## 准入台账模型（goalev_admission，2026-12-14，v0.2 C4 语义）

主模型：1297 states generated，343 distinct，0 left，深度 10，秒级，全绿。

| 不变量 | 白话 | 负控制破坏 |
|---|---|---|
| LoadableVerified | 载入集合内每张卡都过了双验（status formal 且台账行） | 载入集合去掉台账合取（naive 载入）→ 首反例红 |
| LedgerAuthority | 台账行的卡只处于 formal 或 demoted（全程不删除） | 台账越权写 absent 卡 → 488 处红 |
| LoadableBackedByLedger | 载入集合恒为台账子集（拒载伪造的直接表达） | 同 naive 载入靶红 |

建模决定（一次真实更正）：初版把不变量写成「凡 formal 必在台账」按卡状态断言——恒红，因为攻击动作（ForgeStatus 手写 status）在 TLA+ 里是合法可达态。**防线不在卡状态、在载入面拒载**，不变量改到消费侧（Loadable/VerifiedLoad/Demote 前置）后全绿。这条与 interrogate F2 的误诊同族：防线建在它真实所在的那一层。

负控制（goalev_admission_broken）：两处破坏各自命中各自不变量（judge 漏写台账 → LedgerAuthority 488 红；naive 载入 → LoadableBackedByLedger 红），检查器有牙齿且靶点分离。

抽象声明：Card 3 张；stamp 简化为界内 +1；人审环节不在模型内（judge 准入含高影响人审前置被抽象为单一 JudgeAdmit 动作）；`.feedback/admission.log` 的追加式文本抽象为 admitted 集合。

## 逐不变量探针（v0.1 主模型 vs 负控制）

负控制口径（interrogate F14 修正）：full cfg 一趟复跑触红 6/7（TLC 首反例终止顺序使 SupLinkConsistent 不先触）；**逐项探针=每不变量单独 cfg、首反例即停、秒级**，七项全红。下表数据来自逐项 cfg（命令：`printf 'SPECIFICATION Spec\nINVARIANT TypeOK\nINVARIANT <名>\n' > p.cfg; TLC -deadlock -config p.cfg goalev_lifecycle_broken.tla`）：

| 不变量 | 主模型 v0.1 | 负控制（逐项 cfg） |
|---|---|---|
| NoUngatedFormal（formal 必过过门） | 成立 | 红（UngatedPromote） |
| FormalCap（正式区 ≤ 封顶，抽象 2） | 成立 | 红（AdmitFull；无约束复活） |
| NoSelfSup（sup 不自指） | 成立 | 红（SelfSupersede） |
| NoCycle2（无二元环） | 成立 | 红（TwoCycle） |
| NoCycle3（无三元环） | 成立 | 红（ThreeCycle） |
| SupLinkConsistent（被替代者必标 superseded） | 成立 | 红（SelfSupersede 等） |
| NoStaleFormal（formal 卡戳=当前 goal 版本） | 成立 | 红（旧筛条件空转；无约束复活） |

负控制在 FormalCap 与 NoStaleFormal 上的红证明 v0.1 两项修复是承重的：回退任一修复（复活去门禁、或筛条件改回旧版本）都会重新打开缺口。

## v0 历史数据（修复前，回归对照）

- 完整探索：312,052 states generated，28,655 distinct，0 left，深度 25。
- 失败面：NoStaleFormal 12,408 处；FormalCap 4,608 处（反例各留于 v0 会话，路径已转录上文 F1/F2 节）。

## 抽象声明

- 20 卡封顶抽象为 CapFormal=2（3 张卡即可逼出容量机制；机制不变量同构）。
- K=3 计为 neg∈0..3；N=30 天计为布尔 idle30。人审、文件系统、staging 不可见（目录层面保证）不在模型内。
- goal_version 界 1→2（单次变更即足以暴露失效窗口类缺陷）。
- staging 卡在重评中：keep 重戳、reject/hold 原地不动（staging 不路由，无 NoStaleFormal 责任；再准入时 Admit 会重戳）。

## 发布出口模型（goalev_publish，2026-12-14，v0.5 014 快照语义）

主模型：8029 states generated，3054 distinct，0 left，深度 12，秒级，四不变量全绿：

| 不变量 | 白话 |
|---|---|
| PublishOnlyFromFormal | 发布集元素必经 judge 准入（未过门卡不得借发布外泄） |
| EverPubOnlyFromAdmitted | 曾发布全集同样只含准入卡（历史方向同锁） |
| PublishNoSourceChange | 发布步源仓 status 未被改写（发布只读源仓，P2） |
| TypeOK | 状态类型 |

负控制（goalev_publish_broken）：破坏 2（PublishW 发布同时降级源卡）→ PublishNoSourceChange 1968 处红 ✓。检查器有牙齿。

**如实声明（状态级可判性边界）**：
- 破坏 1（发布混入 demoted）状态级不可判——demoted 卡曾是准入卡（admitted 不减），「发布时刻 formal」是 action 级性质，需 history 变量才能状态级化；主模型由 Publish 动作定义（快照={status=formal}）保证。
- 破坏 3（降级回撤已发布）状态级与「合法重发布覆盖」同形不可分——`published'={formal 全集}` 快照重置与 Demote 回撤都表现为 published 缩减；P3 由动作定义（Demote/Sunset 等保持 published'=published）保证，重发布覆盖是 014-Q3 明文合法。
- 主模型 Publish 动作是 P2/P3 的唯一写手（`published'` 仅出现在 Publish），action 级单一写手 + 状态级不变量组构成完整防线。

**过程教训（建模自更正两处）**：
1. pubN ∈ Nat 无界 → 27M 态不收敛（实测 killed）；界 0..3 后 3054 态秒级。上界抽象声明入档。
2. PublishedNeverRetracts（everPub ⊆ published）初版在**主模型**也红——重发布覆盖旧发布是 014-Q3 合法语义词；不变量语义过强，改用「发布集 ⊆ 准入集」+「发布步源仓不变」两不变量组正确收口。防线（时序性质）建在状态层 vs 动作层的教训与生命周期 F2 同族。
