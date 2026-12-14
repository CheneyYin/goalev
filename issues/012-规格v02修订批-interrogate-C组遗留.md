---
id: "012"
title: "规格 v0.2 修订批（interrogate C 组遗留三项）"
type: grilling
status: open
assignee: "yanchengyu"
blocked-by: []
labels: ["wayfinder:grilling"]
---

## Question

interrogate（2026-12-13，17 条发现）C 组中三项需设计裁定、不可机械修复，须规格 v0.2 逐项裁：
①**C1 formal 卡挂载路径**（席位2 F6）：规格只有 skills 安装路径，经验卡无任何进 harness 路由的路径约定；「staging 不可见靠目录保证」同证否证 formal 可见性。候选：apply skill 会话内读入约定 / harness skills 目录 symlink / 每 agent 一技能包派生。裁定的同时给出 staging 隔离的机制化保证（非目录位置）。
②**C4 status 伪造防线**（席位2 F9）：准入结论载体是普通 frontmatter 字符串，手写 status: formal 即绕过 judge；judge 派发与写回均在提取者会话。候选：准入由独立 judge 会话直接写回+人工终审留痕 / 准入清单单独记账（judge 专写 admission.log）/ git commit 签名链。连带裁定「盲评不见作者」与「按 commit 引用核验」的互斥调和。
③**C6 hold 语义模型化**（席位2 F11）：hold 与 reject 同落 demoted、模型 Status 无 hold 字段，「没把握≠不行」无可观测语义。候选：Status 加 hold / demoted 加 reason 字段 / 显式接受不可区分并在规格声明。
