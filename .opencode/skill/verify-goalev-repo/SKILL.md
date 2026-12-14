---
name: verify-goalev-repo
description: 一条命令自检 goal 仓整体一致性（票据闭环、地图索引、规格 DoD、TLC 全绿、负控制红、技能锚定、工作树干净）。当 issues/ 票据、spec/设计规格-v0.md、verification/ 模型或验证技能被改动后，交付或收口前各跑一次。
---

# verify-goalev-repo

## 证明什么

goal 仓的产品是地图+规格+验证套件，不是可运行代码。本技能把「仓自洽」变成脚本可证的行为，九族检查全部第三方可判定（看输出与退出码）：票据闭环、规格结构、五件套契约、eval 产物+复核链+live30 哈希防篡改、TLC 全绿、负控制逐项红、技能锚定+doctor 实跑红绿双态、真机 90 产物锚、工作树。

1. **票据闭环**：每张闭票（issues/0NN）有 Resolution 节；地图 Decisions so far 行数=闭票数；status: open 只剩地图本身（到达态）。
2. **规格完备**：六件章节+DoD+rationale 齐；票号括注≥30；阈值标 v0 标定值；修订记录节在。
3. **TLC 主模型全绿**：完整探索无不变量违反、0 剩队（约 2 秒）。
4. **负控制红**：broken 模型必须报红，证明检查器有牙齿。
5. **技能锚定**：verify-goalev-lifecycle 在位，其同步提交存在于 git 历史。
6. **工作树干净**：git status 为空。

## 怎么跑（一条命令）

```
bash /home/yanchengyu/workspace/goal/.opencode/skill/verify-goalev-repo/check.sh
```

退出码 0=全绿；非 0=有 FAIL 行，每行已指明问题位置。全程约 16 秒（实测 36 项，含两趟 TLC+doctor 实跑红绿双态+live30 哈希链）。

依赖声明：doctor 实跑段引用仓外目标仓实例（grape-demo，机器本地路径）——公开仓独立 clone 跑本门禁时，该段以 GOALEV_TARGET 提供实例才全绿；无实例机器上该项 FAIL 属环境缺失非代码缺陷。

## 怎么读结果

任何 FAIL 即仓不自洽：票据 FAIL=闭环破了（闭票缺 Resolution、地图漏记账、或新开了未闭票据）；规格 FAIL=章节/括注被删；TLC FAIL=模型或语义回归，去 verification/ 用 verify-goalev-lifecycle 技能跑反例；负控制 FAIL=不变量或模型被改坏，检查无效；同步提交 FAIL=技能覆盖记录失锚；工作树 FAIL=有未落账的变更。TLC 反例的解读用 pstack 的 /statechart 技能。

## 覆盖记录

- 检查对象：issues/000-地图.md 及 15 张票据、spec/设计规格-v0.md（v0.1）、verification/goalev_lifecycle.tla 与 broken 孪生、.opencode/skill/verify-goalev-lifecycle/SKILL.md、git 工作树。
- 脚本：check.sh（本目录）。JDK/jar 路径为本机实测路径（同 verify-goalev-lifecycle）。
- 负对照演示（2026-12-12 实跑）：把票 001 的 status 改为 open 后，票据闭环与地图行数两项 FAIL，还原后全绿；TLC 族的红由 broken 模型常设承担。
- 确认提交：check.sh 首次全绿即其落盘提交（git log -- .opencode/skill/verify-goalev-repo/ 的首个提交）；首次运行时工作树未清为预期（技能自身未落账），落账后此族转绿。
- 同步提交：e211438（2026-12-12，规格 v0.1+模型全绿的仓锚点；本技能在其后落盘）。

## 改动后怎么更新

1. 新增票据或规格改节：第 1、2 族的清单（章节表、票号数）随之改 check.sh，再跑全绿。
2. 规格大版（v0.2+）：更新脚本里的章节名与「修订记录」检查，并把本文件同步提交移到新确认点。
3. 生命周期实现代码落仓：本技能继续作仓级冒烟；代码行为另建黑盒验证技能。
4. 前沿检查是到达态断言：新 wayfinder 努力开新票据时，第 1 族的 open 白名单要加回票据，或改断言语义。
