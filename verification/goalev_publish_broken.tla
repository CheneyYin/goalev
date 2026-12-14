---- MODULE goalev_publish_broken ----
(***************************************************************************)
(* 负控制：破坏发布快照三语义。                                             *)
(*  1. PublishM：发布集混入 demoted 卡（只发 formal 被破）                    *)
(*  2. PublishW：发布同时降级源卡（P2 源仓只读被破）                         *)
(*  3. Demote 回撤 published（P3 单向快照被破）                              *)
(* 主模型不含这三条。此模型必须红。                                          *)
(* 辅助变量：everPub（曾发布全集）、prevStatus/prevPub（上一步快照锚）。   *)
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
  /\ prevPub \subseteq Card

Init ==
  /\ status = [c \in Card |-> "absent"]
  /\ admitted = {}
  /\ published = {}
  /\ pubN = 0
  /\ everPub = {}
  /\ prevStatus = [c \in Card |-> "absent"]
  /\ prevPub = {}

JudgeAdmit(c) ==
  /\ status[c] = "staging"
  /\ status' = [status EXCEPT ![c] = "formal"]
  /\ admitted' = admitted \cup {c}
  /\ published' = published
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

(* 破坏 3：降级同步回撤已发布 *)
Demote(c) ==
  /\ status[c] = "formal"
  /\ status' = [status EXCEPT ![c] = "demoted"]
  /\ admitted' = admitted
  /\ published' = published \ {c}
  /\ pubN' = pubN
  /\ everPub' = everPub \cup {c}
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

(* 破坏 1：发布集混入 demoted *)
PublishM ==
  /\ pubN < 3
  /\ \E c \in Card : status[c] = "formal"
  /\ published' = {c \in Card : status[c] \in {"formal", "demoted"}}
  /\ status' = status
  /\ admitted' = admitted
  /\ pubN' = pubN + 1
  /\ everPub' = everPub \cup published'
  /\ prevStatus' = status
  /\ prevPub' = published

(* 破坏 2：发布同时降级一张 formal 源卡 *)
PublishW ==
  /\ pubN < 3
  /\ \E c \in Card :
       /\ status[c] = "formal"
       /\ published' = {d \in Card : status[d] = "formal"}
       /\ status' = [x \in Card |-> IF x = c THEN "demoted" ELSE status[x]]
       /\ admitted' = admitted
       /\ pubN' = pubN + 1
       /\ everPub' = everPub \cup published'
       /\ prevStatus' = status
       /\ prevPub' = published

Next ==
  \/ \E c \in Card : Extract(c) \/ JudgeAdmit(c) \/ Sunset(c) \/ Demote(c)
  \/ \E c, d \in Card : Supersede(c, d)
  \/ PublishM \/ PublishW

Spec == Init /\ [][Next]_vars

(* 不变量（与主模型同）+ 靶 *)
PublishOnlyFromFormal == \A c \in published : c \in admitted
EverPubOnlyFromAdmitted == \A c \in everPub : c \in admitted
(* P2 靶：published 变化（发布步）时源仓 status 未被该步改写 *)
PublishNoSourceChange == (published = prevPub) \/ (status = prevStatus)
(* P3 靶（Demote 回撤判）：published 只在发布步（pubN 变化）缩减 *)
PublishedRetractOnlyOnPublish == (pubN # 0) => (everPub \subseteq (published \cup {c \in Card : status[c] # "demoted"}))
=============================================================================
