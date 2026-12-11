---
name: verify-goalev-lifecycle
description: 用 TLC 模型检查 goalev 经验卡生命周期状态机（规格 §3 §4：准入、降级、日落、supersedes、goal 重评、复活）。当 spec/设计规格-v0.md 的生命周期语义、票据 005/008/010/011 的裁定被修订，或生命周期实现代码落仓时，改动前后各跑一次。
---

# verify-goalev-lifecycle

## 验证什么

goalev 的七条生命周期承诺（见 verification/goalev_lifecycle.tla 底部不变量）：

1. NoUngatedFormal：formal 卡必经 judge 准入（含 supersede 准入）。
2. FormalCap：正式区卡数不超封顶（抽象为 2）。
3. NoSelfSup / NoCycle2 / NoCycle3 / SupLinkConsistent：supersedes 无环、被替代者必标 superseded。
4. NoStaleFormal：路由中的 formal 卡判据戳等于当前 goal 版本（011 的「无失效判据窗口」）。

## 怎么跑

工作目录必须是本仓 verification/。JDK 与 jar 的实际路径：

```
cd /home/yanchengyu/workspace/goal/verification
/home/yanchengyu/.local/share/tla/jdk11/bin/java -cp /home/yanchengyu/.local/share/tla/tla2tools-1.8.0.jar tlc2.TLC -deadlock -continue -config goalev_lifecycle.cfg goalev_lifecycle.tla
```

`-deadlock` 必带：全体卡退役、goal 到顶是合法终态，缺它 TLC 提前终止并漏报（2026-12-12 首跑实证）。完整探索约 30 秒、28,655 可达态。

## 怎么读结果

预期（截至同步提交，规格 F1/F2 两个缺口未裁）：只有 NoStaleFormal 与 FormalCap 红，对应 verification/RESULTS.md 记录的已知发现 F1（复活无约束）与 F2（失效待议仍路由）。规格修订后应转全绿。任何其他不变量变红、或反例与 F1/F2 路径不符，都是新缺陷或模型失真，先按 /statechart 技能读反例（它把不变量违反转成白话最短路径），再判断是改模型还是报规格缺陷。

反例不是原始转储的可读形态。用 pstack 的 /statechart 技能解读：它会给出「哪几步走到违规态」的白话路径。/statechart 的命令与路径随版本变化，以该技能本体为准，不要从别处抄。

## 负控制（检查器有牙齿）

```
cd /home/yanchengyu/workspace/goal/verification
/home/yanchengyu/.local/share/tla/jdk11/bin/java -cp /home/yanchengyu/.local/share/tla/tla2tools-1.8.0.jar tlc2.TLC -deadlock -config goalev_lifecycle_broken.cfg goalev_lifecycle_broken.tla
```

负控制模型故意植入五处破坏（无门禁晋升、无视容量、自环、二元环、三元环）。此跑必须秒级报红；若它全绿，说明不变量或模型被改坏，检查无效。七不变量逐项探针证据见 RESULTS.md。

## 覆盖记录

- 规格真源：spec/设计规格-v0.md §3（judge 契约、feedback 账本）、§4（状态机、重评）。票据裁定：005（准入三态、人审三类）、008（K=3、N=30、supersedes、复活=改字段）、010（查重近撞三路）、011（版本戳筛、合入即重评、hold 语义）。
- 模型文件：verification/goalev_lifecycle.tla（主）、goalev_lifecycle_broken.tla（负控制）、两个 .cfg、RESULTS.md。
- 同步提交：97920ec（2026-12-12，模型与规格 §3/§4 语义一致、完整探索已确认）。
- 抽象边界：20 卡封顶抽象为 2；K=3 计为 neg∈0..3；N=30 天计为布尔；goal 版本界 1 到 2；人审、文件系统、staging 不可见不在模型内。

## 改动后怎么更新

1. 规格生命周期语义变动：先改 goalev_lifecycle.tla 对应动作与注释里的票据号，重跑主模型与负控制，把新结果写进 RESULTS.md，再移动本文件的同步提交号。确认模型描述新语义后才动同步提交。
2. 生命周期实现代码落仓：本模型继续作设计级不变量源；另建对代码的黑盒验证技能（走 create-verification-skill）。
3. 规格修复 F1/F2 后：主模型应全绿；把 RESULTS.md 的发现节改为「已裁，修复于 <规格版本>」并保留反例路径作回归证据。
4. 超范围（人审、查重细节、eval/ 协议）不在本技能内；需要时另立模型。
