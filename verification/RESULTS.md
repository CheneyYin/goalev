# goalev 生命周期 TLA+ 验证结果（2026-12-12）

- 工具：TLC2 2026.12.01（tla2tools-1.8.0.jar），JDK 11.0.33（/home/yanchengyu/.local/share/tla/jdk11）。
- 模型：goalev_lifecycle.tla（主，按规格语义建模）；goalev_lifecycle_broken.tla（负控制，故意植入 5 处破坏）。
- 命令模板：`<jdk11>/bin/java -cp <tla2tools jar> tlc2.TLC -deadlock -continue -config <cfg> <tla>`（工作目录 verification/）。`-deadlock` 必带：全体卡退役、goal 到顶是合法终态，不加会提前终止（首跑即因此漏报 FormalCap）。

## 主模型完整探索

- 312,052 states generated，28,655 distinct，**0 states left on queue**（完整探索），深度 25，22 秒。
- 失败面（按不变量）：NoStaleFormal 违反 12,408 处；FormalCap 违反 4,608 处；其余五项不变量成立。

## 逐不变量探针（主模型 vs 负控制）

| 不变量 | 主模型 | 负控制 |
|---|---|---|
| NoUngatedFormal（formal 必过过门） | 成立 | 红（UngatedPromote） |
| FormalCap（正式区 ≤ 封顶，抽象 2） | **红（F1）** | 红（AdmitFull） |
| NoSelfSup（sup 不自指） | 成立 | 红（SelfSupersede） |
| NoCycle2（无二元环） | 成立 | 红（TwoCycle） |
| NoCycle3（无三元环） | 成立 | 红（ThreeCycle） |
| SupLinkConsistent（被替代者必标 superseded） | 成立 | 红（SelfSupersede 等） |
| NoStaleFormal（formal 卡戳=当前 goal 版本） | **红（F1+F2）** | 红（多源） |

探针方法：逐不变量单独 cfg、不带 -continue、停在首反例，各秒级。

## 发现（规格缺口，反例均为完整状态迹）

**F1 复活路径无约束（破 FormalCap 与 NoStaleFormal）。** 反例（12 步）：Admit(c1) → 3 次负反馈 → Demote(c1) → Extract/Admit(c2)、Extract/Admit(c3) 填满封顶 → Revive(c1)（按 008-Q4 字面「改回状态字段」）→ 3 张 formal 超抽象封顶 2，且戳为旧版。规格语义：满员后复活降级卡既不判重评也不挤出，直接顶破 20 卡常驻预算；若 goal 已变，旧戳卡不经重评回路由。根因：008-Q4「复活=改回字段即可」与 011 重评语义、004-Q2 容量语义三者的交互未定义。

**F2 失效待议卡仍路由（破 NoStaleFormal）。** 反例（4 步）：Admit(c1)（戳 1）→ BumpAndReEval 选 f[c1]="hold" → c1 仍 formal、戳 1、goalVersion 2 → 带旧戳卡继续可被路由命中。规格语义：011-Q3 的「待议」结论对 formal 卡的处置未定义路由可见性，011-Q4 要消灭的「按已失效判据继续工作」窗口在 hold 分支残留。

## 抽象声明

- 20 卡封顶抽象为 CapFormal=2（3 张卡即可逼出容量机制；机制不变量同构）。
- K=3 计为 neg∈0..3；N=30 天计为布尔 idle30。人审、文件系统、staging 不可见（目录层面保证）不在模型内。
- goal_version 界 1→2（单次变更即足以暴露失效窗口类缺陷）。

## 修复方向（待裁，未改规格）

- F1：复活须走 judge 重准入（同 Admit 语义），或至少「戳=当前版本 + 容量内（挤出同门禁）」。
- F2：失效待议 formal 卡应移出路由（降级或悬挂态）直到裁定，或显式接受该窗口并放弃该不变量。
