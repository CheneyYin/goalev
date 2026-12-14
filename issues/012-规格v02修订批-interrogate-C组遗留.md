---
id: "012"
title: "规格 v0.2 修订批（interrogate C 组遗留三项）"
type: grilling
status: closed
assignee: "yanchengyu"
blocked-by: []
labels: ["wayfinder:grilling"]
---

## Question

interrogate（2026-12-13，17 条发现）C 组中三项需设计裁定、不可机械修复，须规格 v0.2 逐项裁：
①**C1 formal 卡挂载路径**（席位2 F6）：规格只有 skills 安装路径，经验卡无任何进 harness 路由的路径约定；「staging 不可见靠目录保证」同证否证 formal 可见性。候选：apply skill 会话内读入约定 / harness skills 目录 symlink / 每 agent 一技能包派生。裁定的同时给出 staging 隔离的机制化保证（非目录位置）。
②**C4 status 伪造防线**（席位2 F9）：准入结论载体是普通 frontmatter 字符串，手写 status: formal 即绕过 judge；judge 派发与写回均在提取者会话。候选：准入由独立 judge 会话直接写回+人工终审留痕 / 准入清单单独记账（judge 专写 admission.log）/ git commit 签名链。连带裁定「盲评不见作者」与「按 commit 引用核验」的互斥调和。
③**C6 hold 语义模型化**（席位2 F11）：hold 与 reject 同落 demoted、模型 Status 无 hold 字段，「没把握≠不行」无可观测语义。候选：Status 加 hold / demoted 加 reason 字段 / 显式接受不可区分并在规格声明。

## Resolution（2026-12-14，逐问 grilling 三项全裁 A）

1. **C1 挂载=apply 会话内读入约定（Q1=A）**：goalev-apply SKILL.md 声明「命中时读目标仓 `experiences/formal/<agent>/<域>-<规则>/SKILL.md`，按 description 索引选卡载正文」。staging 隔离机制化=**formal 路径约定+frontmatter status=formal 双条件**（任一不满足即不载，目录位置不再是唯一防线）。与 006 纯 skills 零冲突、载入面收敛 apply 单点（C4 防线顺延只需守此一处）。symlink 方案（description 真常驻路由、20 卡封顶原生保证）记为未来升级路径不进 v0.2；派生技能包出局（生成物+缓存一致性）。
2. **C4 伪造防线=judge 独立会话写回+准入台账双验（Q2=A）**：准入动作（写 status=formal、重戳）只许 judge 独立子会话执行，同步追加 `experiences/.feedback/admission.log` 一行（卡名、判据版本、结论、证据引用，judge 专写）。apply 读入双验：status=formal **且** admission.log 有该卡记录，手写 status 无台账即拒载；不一致以台账为准并报警。攻击面从「写一个字符串」升为「伪造台账行」（台账在 .feedback/ 与账本同域可审计）。签名链出局（纯 skills 下密钥管理重）；抽查维持现状已被 interrogate 证伪（实验卡即活例）。盲评互斥调和=**核物证不核人证**：judge 核验 commit 引用只读 diff 内容不读 author 字段。
3. **C6 hold=demoted 加 reason 字段（Q3=A）**：`metadata.reason: hold|reject|feedback` 三源可区分（feedback=K=3 负向降级入）。复活统一走重准入（v0.1 F1 已裁），「没把握≠不行」落为可审计字段——台账可统计 hold 复活成功率 vs reject 复活率。独立 hold 状态出局（新状态机分支+轻门禁又要裁一轮）；显式放弃区分出局（删 011-Q3 裁定语义）。TLA+ 模型加 reason 变量为可选增强，规格先锁字段语义。
