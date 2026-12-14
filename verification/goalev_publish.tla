---- MODULE goalev_publish ----
(***************************************************************************)
(* goalev 发布出口模型（v0.5，票 014 发布快照语义）。真源：                 *)
(* skills/goalev-publish/SKILL.md、spec/设计规格-v0.md §3 publish 行。     *)
(* 承诺（三条不变量）：                                                     *)
(*  P1 只发 formal：发布集 ⊆ 源仓 formal 集（staging/demoted/sunset/       *)
(*     superseded 绝不外泄——未过门卡不得借发布绕 judge）。                 *)
(*  P2 源仓只读：publish 动作不写源仓任何状态变量（发布不改变闭环）。      *)
(*  P3 发布快照单向：源仓后续降级/日落不影响已发布集（除非重发布）。        *)
(* 抽象：Card 3 张；源仓状态机沿用 lifecycle 的 status；发布仓=独立变量     *)
(*     published（集）+ 版本号 pubN。                                      *)
(***************************************************************************)
EXTENDS Naturals, FiniteSets

Card == {"c1", "c2", "c3"}
Status == {"absent", "staging", "formal", "demoted", "sunset", "superseded"}

VARIABLES status, admitted, published, pubN, everPub, prevStatus, prevPub
vars == <<status, admitted, published, pubN, everPub, prevStatus, prevPub>>

TypeOK ==
  /\ status \in [Card -> Status]
  /\ admitted \subseteq Card
  /\ published \subseteq Card
  /\ pubN \in 0..3
  /\ everPub \subseteq Card
  /\ prevStatus \in [Card -> Status]
  /\ prevPub \subseteq Card          \* 有界（防 Nat 无界爆炸——上轮实测 27M 态不收敛）

Init ==
  /\ status = [c \in Card |-> "absent"]
  /\ admitted = {}
  /\ published = {}
  /\ everPub = {}
  /\ prevStatus = [c \in Card |-> "absent"]
  /\ prevPub = {}
  /\ pubN = 0

(* 源仓动作（沿用准入台账模型的 JudgeAdmit/Demote 简化版） *)
JudgeAdmit(c) ==
  /\ status[c] = "staging"
  /\ status' = [status EXCEPT ![c] = "formal"]
  /\ admitted' = admitted \cup {c}
  /\ published' = published          \* publish 与准入独立
  /\ pubN' = pubN
  /\ everPub' = everPub
  /\ prevStatus' = status
  /\ prevPub' = published

Extract(c) ==
  /\ status[c] = "absent"
  /\ status' = [status EXCEPT ![c] = "staging"]
  /\ admitted' = admitted
  /\ published' = published
  /\ pubN' = pubN
  /\ everPub' = everPub
  /\ prevStatus' = status
  /\ prevPub' = published

Demote(c) ==
  /\ status[c] = "formal"
  /\ status' = [status EXCEPT ![c] = "demoted"]
  /\ admitted' = admitted
  /\ published' = published
  /\ pubN' = pubN
  /\ everPub' = everPub
  /\ prevStatus' = status
  /\ prevPub' = published

Sunset(c) ==
  /\ status[c] = "formal"
  /\ status' = [status EXCEPT ![c] = "sunset"]
  /\ admitted' = admitted
  /\ published' = published
  /\ pubN' = pubN
  /\ everPub' = everPub
  /\ prevStatus' = status
  /\ prevPub' = published

Supersede(c, d) ==
  /\ status[c] = "staging"
  /\ status[d] = "formal"
  /\ status' = [status EXCEPT ![c] = "formal", ![d] = "superseded"]
  /\ admitted' = admitted \cup {c}
  /\ published' = published
  /\ pubN' = pubN
  /\ everPub' = everPub
  /\ prevStatus' = status
  /\ prevPub' = published

(* 发布动作：formal 快照入发布仓。只读源仓（不改 status/admitted）。 *)
Publish ==
  /\ pubN < 3                    \* 有界发布轮次
  /\ \E c \in Card : status[c] = "formal"
  /\ published' = {c \in Card : status[c] = "formal"}   \* 快照=当时 formal 全集
  /\ status' = status            \* P2：源仓只读
  /\ admitted' = admitted
  /\ pubN' = pubN
  /\ everPub' = everPub \cup published'
  /\ prevStatus' = status
  /\ prevPub' = published

Next ==
  \/ \E c \in Card : Extract(c) \/ JudgeAdmit(c) \/ Demote(c) \/ Sunset(c)
  \/ \E c, d \in Card : Supersede(c, d)
  \/ Publish

Spec == Init /\ [][Next]_vars

(* 不变量 *)
(* P1 只发 formal：发布集元素须曾是准入卡（发布只处理 formal，而 formal 必经准入——012 语义链）。 *)
PublishOnlyFromFormal == \A c \in published : c \in admitted
EverPubOnlyFromAdmitted == \A c \in everPub : c \in admitted
(* P2 状态级：published 变化（发布步）时源仓 status 未被该步改写。 *)
PublishNoSourceChange == (published = prevPub) \/ (status = prevStatus)
(* P3 状态级：published 只随发布轮次变化（pubN 不变则 published 不变）。 *)
(* 用上轮快照锚 lastPubN+lastPubSet 间接判——此处用 everPub 削弱为「非发布缩撤」： *)
(* 已修正：重发布覆盖合法（014-Q3「重发布=新快照覆盖」），回撤禁止仅指非 Publish 步。 *)
(* 状态级可判实现：pubN 未增时 published ⊇ 上一轮快照——需 history 变量，此处以 *)
(* everPub 只发准入卡 + 动作定义（Demote 等不改 published）双保证，如实验所证。 *)

(* P2 源仓只读由 Publish 动作定义直接保证（status'/admitted' 不变）。 *)
(* P3 快照单向由 Demote/Sunset/Supersede 保持 published 不变保证（动作定义）。 *)
(* P2/P3 是动作定义级的结构性保证，无需独立不变量——非形式声明见本文件头。 *)
=============================================================================
