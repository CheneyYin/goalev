---- MODULE goalev_admission_broken ----
(***************************************************************************)
(* 负控制（错引用）：故意破坏双验防线两处。                                 *)
(* 1. Demote 前置去掉台账合取（消费面放行伪造卡）→ 破 LoadableBackedByLedger *)
(*    的消费侧语义（Demote 作用于无台账 formal 卡）。                       *)
(* 2. JudgeAdmit 写 status 忘写台账（准入通道自身漏台账）→ 破 LedgerAuthority *)
(* 主模型不含这两条破坏。此模型必须红；红了检查器才有牙齿。                 *)
(***************************************************************************)
EXTENDS Naturals, FiniteSets

Card == {"c1", "c2", "c3"}
CapFormal == 2
Status == {"absent", "staging", "formal", "demoted"}

VARIABLES status, admitted, stamp
vars == <<status, admitted, stamp>>

TypeOK ==
  /\ status \in [Card -> Status]
  /\ admitted \subseteq Card
  /\ stamp \in [Card -> {1, 2}]

Loadable == {c \in Card : status[c] = "formal" /\ c \in admitted}
VerifiedLoad(c) == status[c] = "formal" /\ c \in admitted

Init ==
  /\ status = [c \in Card |-> "absent"]
  /\ admitted = {}
  /\ stamp = [c \in Card |-> 1]

Extract(c) ==
  /\ status[c] = "absent"
  /\ status' = [status EXCEPT ![c] = "staging"]
  /\ stamp' = stamp
  /\ admitted' = admitted

ForgeStatus(c) ==
  /\ status[c] # "formal"
  /\ status' = [status EXCEPT ![c] = "formal"]
  /\ admitted' = admitted
  /\ stamp' = stamp

ForgeLedger(c) ==
  /\ status[c] \in {"absent", "staging", "formal"}
  /\ c \notin admitted
  /\ admitted' = admitted \cup {c}
  /\ status' = status
  /\ stamp' = stamp

(* 破坏 1：judge 准入只写 status 不写台账。 *)
JudgeAdmit(c) ==
  /\ status[c] = "staging"
  /\ Cardinality({x \in Card : status[x] = "formal"}) < CapFormal
  /\ status' = [status EXCEPT ![c] = "formal"]
  /\ admitted' = admitted               \* 漏写台账行
  /\ stamp' = [stamp EXCEPT ![c] = stamp[c] + 1]
  /\ \A x \in Card : stamp'[x] \leq 2

(* 破坏 2：Demote 不查台账（消费面放行无台账 formal 卡）。 *)
Demote(c) ==
  /\ status[c] = "formal"
  /\ c \notin admitted                   \* 故意取无台账卡
  /\ status' = [status EXCEPT ![c] = "demoted"]
  /\ admitted' = admitted
  /\ stamp' = stamp

Next ==
  \/ \E c \in Card : Extract(c) \/ ForgeStatus(c) \/ ForgeLedger(c)
  \/ \E c \in Card : JudgeAdmit(c) \/ Demote(c)

Spec == Init /\ [][Next]_vars

LoadableVerified == \A c \in Loadable : VerifiedLoad(c)
(* 破坏面 1 的靶：载入集合改为「status formal 即载」——去掉台账合取， *)
(* 伪造卡进载入集合，LoadableBackedByLedger 即红。 *)
LoadableNaive == Loadable
LedgerAuthority == \A c \in admitted : status[c] \in {"formal", "demoted"}
LoadableBackedByLedger == Loadable \subseteq admitted
LoadableConsumedByDemoteOnlyIfVerified == \A c \in Card :
  (status[c] = "formal" /\ c \notin admitted) => status[c] # "demoted"
=============================================================================
