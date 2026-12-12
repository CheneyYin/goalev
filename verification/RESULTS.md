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
