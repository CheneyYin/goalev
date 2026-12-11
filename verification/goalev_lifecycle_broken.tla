---- MODULE goalev_lifecycle_broken ----
(***************************************************************************)
(* 负控制（错引用）：故意植入五处破坏。                                     *)
(* 1. UngatedPromote：无门禁晋升 → 破 NoUngatedFormal                      *)
(* 2. AdmitFull：无视容量准入 → 破 FormalCap                                *)
(* 3. SelfSupersede：自我替代 → 破 NoSelfSup 与 SupLinkConsistent           *)
(* 4. TwoCycle / 5. ThreeCycle：sup 环 → 破 NoCycle2 / NoCycle3             *)
(* 另含 v0 原语义两处（即 v0.1 修复前的主模型行为）：                       *)
(* 6. Revive 无约束（不带容量与重戳）→ 破 FormalCap 与 NoStaleFormal        *)
(* 7. BumpAndReEval 旧筛版本条件（恒筛空，重评空转）→ 破 NoStaleFormal      *)
(* 此模型必须红；红了检查器才算有牙齿，且证明 v0.1 两项修复是承重的。       *)
(* 正确语义见主模型 goalev_lifecycle.tla。                                  *)
(***************************************************************************)
EXTENDS Naturals, FiniteSets

Card == {"c1", "c2", "c3"}
CapFormal == 2
NONE == "none"
Status == {"absent", "staging", "formal", "demoted", "sunset", "superseded"}
Verdict == {"keep", "reject", "hold"}

VARIABLES status, sup, stamp, everAdmitted, neg, idle30, goalVersion
vars == <<status, sup, stamp, everAdmitted, neg, idle30, goalVersion>>

TypeOK ==
  /\ status \in [Card -> Status]
  /\ sup \in [Card -> Card \cup {NONE}]
  /\ stamp \in [Card -> {1, 2}]
  /\ everAdmitted \in [Card -> BOOLEAN]
  /\ neg \in [Card -> 0..3]
  /\ idle30 \in [Card -> BOOLEAN]
  /\ goalVersion \in {1, 2}

FormalCards == {c \in Card : status[c] = "formal"}

Init ==
  /\ status = [c \in Card |-> "absent"]
  /\ sup = [c \in Card |-> NONE]
  /\ stamp = [c \in Card |-> 1]
  /\ everAdmitted = [c \in Card |-> FALSE]
  /\ neg = [c \in Card |-> 0]
  /\ idle30 = [c \in Card |-> FALSE]
  /\ goalVersion = 1

Extract(c) ==
  /\ status[c] = "absent"
  /\ status' = [status EXCEPT ![c] = "staging"]
  /\ stamp' = [stamp EXCEPT ![c] = goalVersion]
  /\ everAdmitted' = [everAdmitted EXCEPT ![c] = FALSE]
  /\ neg' = [neg EXCEPT ![c] = 0]
  /\ idle30' = [idle30 EXCEPT ![c] = FALSE]
  /\ sup' = [sup EXCEPT ![c] = NONE]
  /\ goalVersion' = goalVersion

Admit(c) ==
  /\ status[c] = "staging"
  /\ \E e \in Card \cup {NONE} :
       /\ (e = NONE => Cardinality(FormalCards) < CapFormal)
       /\ (e # NONE => status[e] = "formal" /\ idle30[e]
                        /\ Cardinality(FormalCards) = CapFormal)
       /\ status' = IF e = NONE
                    THEN [status EXCEPT ![c] = "formal"]
                    ELSE [status EXCEPT ![c] = "formal", ![e] = "sunset"]
       /\ everAdmitted' = [everAdmitted EXCEPT ![c] = TRUE]
       /\ stamp' = [stamp EXCEPT ![c] = goalVersion]
       /\ neg' = [neg EXCEPT ![c] = 0]
       /\ idle30' = [idle30 EXCEPT ![c] = FALSE]
       /\ sup' = sup
       /\ goalVersion' = goalVersion

Supersede(c, e) ==
  /\ status[c] = "staging"
  /\ status[e] = "formal"
  /\ c # e
  /\ status' = [status EXCEPT ![c] = "formal", ![e] = "superseded"]
  /\ sup' = [sup EXCEPT ![c] = e]
  /\ everAdmitted' = [everAdmitted EXCEPT ![c] = TRUE]
  /\ stamp' = [stamp EXCEPT ![c] = goalVersion]
  /\ neg' = [neg EXCEPT ![c] = 0, ![e] = 0]
  /\ idle30' = [idle30 EXCEPT ![c] = FALSE, ![e] = FALSE]
  /\ goalVersion' = goalVersion

FeedbackNeg(c) ==
  /\ status[c] = "formal"
  /\ neg' = [neg EXCEPT ![c] = IF neg[c] < 3 THEN neg[c] + 1 ELSE 3]
  /\ idle30' = [idle30 EXCEPT ![c] = FALSE]
  /\ status' = status /\ sup' = sup /\ stamp' = stamp
  /\ everAdmitted' = everAdmitted /\ goalVersion' = goalVersion

FeedbackPos(c) ==
  /\ status[c] = "formal"
  /\ neg' = [neg EXCEPT ![c] = 0]
  /\ idle30' = [idle30 EXCEPT ![c] = FALSE]
  /\ status' = status /\ sup' = sup /\ stamp' = stamp
  /\ everAdmitted' = everAdmitted /\ goalVersion' = goalVersion

TickIdle(c) ==
  /\ status[c] = "formal"
  /\ idle30' = [idle30 EXCEPT ![c] = TRUE]
  /\ status' = status /\ sup' = sup /\ stamp' = stamp
  /\ neg' = neg /\ everAdmitted' = everAdmitted /\ goalVersion' = goalVersion

Demote(c) ==
  /\ status[c] = "formal" /\ neg[c] = 3
  /\ status' = [status EXCEPT ![c] = "demoted"]
  /\ neg' = [neg EXCEPT ![c] = 0]
  /\ idle30' = [idle30 EXCEPT ![c] = FALSE]
  /\ sup' = sup /\ stamp' = stamp
  /\ everAdmitted' = everAdmitted /\ goalVersion' = goalVersion

Sunset(c) ==
  /\ status[c] = "formal" /\ idle30[c]
  /\ status' = [status EXCEPT ![c] = "sunset"]
  /\ neg' = [neg EXCEPT ![c] = 0]
  /\ idle30' = [idle30 EXCEPT ![c] = FALSE]
  /\ sup' = sup /\ stamp' = stamp
  /\ everAdmitted' = everAdmitted /\ goalVersion' = goalVersion

Revive(c) ==
  /\ status[c] = "demoted"
  /\ status' = [status EXCEPT ![c] = "formal"]
  /\ sup' = sup /\ stamp' = stamp
  /\ neg' = neg /\ idle30' = idle30
  /\ everAdmitted' = everAdmitted /\ goalVersion' = goalVersion

BumpAndReEval ==
  /\ goalVersion < 2
  /\ \E f \in [Card -> Verdict] :
       /\ goalVersion' = goalVersion + 1
       /\ status' = [c \in Card |->
             IF stamp[c] < goalVersion /\ status[c] = "formal" /\ f[c] = "reject"
               THEN "demoted"
               ELSE status[c]]
       /\ stamp' = [c \in Card |->
             IF stamp[c] < goalVersion /\ status[c] \in {"formal", "staging"}
                /\ f[c] = "keep"
               THEN goalVersion + 1
               ELSE stamp[c]]
       /\ everAdmitted' = everAdmitted
       /\ neg' = [c \in Card |->
             IF stamp[c] < goalVersion /\ status[c] = "formal" /\ f[c] = "reject"
               THEN 0
               ELSE neg[c]]
       /\ idle30' = [c \in Card |->
             IF stamp[c] < goalVersion /\ status[c] = "formal" /\ f[c] = "reject"
               THEN FALSE
               ELSE idle30[c]]
       /\ sup' = sup

(* ---- 破坏 1：无门禁晋升（不经 judge 直接进 formal） -------------------- *)
UngatedPromote(c) ==
  /\ status[c] = "staging"
  /\ status' = [status EXCEPT ![c] = "formal"]
  /\ everAdmitted' = everAdmitted
  /\ stamp' = [stamp EXCEPT ![c] = goalVersion]
  /\ neg' = [neg EXCEPT ![c] = 0]
  /\ idle30' = [idle30 EXCEPT ![c] = FALSE]
  /\ sup' = sup
  /\ goalVersion' = goalVersion

(* ---- 破坏 2：无视容量准入（满员仍直入不挤出） -------------------------- *)
AdmitFull(c) ==
  /\ status[c] = "staging"
  /\ Cardinality(FormalCards) >= CapFormal
  /\ status' = [status EXCEPT ![c] = "formal"]
  /\ everAdmitted' = [everAdmitted EXCEPT ![c] = TRUE]
  /\ stamp' = [stamp EXCEPT ![c] = goalVersion]
  /\ neg' = [neg EXCEPT ![c] = 0]
  /\ idle30' = [idle30 EXCEPT ![c] = FALSE]
  /\ sup' = sup
  /\ goalVersion' = goalVersion

(* ---- 破坏 3：自我替代（sup 指向自己成环） ------------------------------ *)
SelfSupersede(c) ==
  /\ status[c] = "staging"
  /\ status' = [status EXCEPT ![c] = "formal"]
  /\ sup' = [sup EXCEPT ![c] = c]
  /\ everAdmitted' = [everAdmitted EXCEPT ![c] = TRUE]
  /\ stamp' = [stamp EXCEPT ![c] = goalVersion]
  /\ neg' = [neg EXCEPT ![c] = 0]
  /\ idle30' = [idle30 EXCEPT ![c] = FALSE]
  /\ goalVersion' = goalVersion

(* ---- 破坏 4：二元环（c 与 d 互为 sup） --------------------------------- *)
TwoCycle(c, d) ==
  /\ status[c] = "staging"
  /\ status[d] = "formal"
  /\ c # d
  /\ status' = [status EXCEPT ![c] = "formal", ![d] = "formal"]
  /\ sup' = [sup EXCEPT ![c] = d, ![d] = c]
  /\ everAdmitted' = [everAdmitted EXCEPT ![c] = TRUE]
  /\ stamp' = [stamp EXCEPT ![c] = goalVersion]
  /\ neg' = [neg EXCEPT ![c] = 0]
  /\ idle30' = [idle30 EXCEPT ![c] = FALSE]
  /\ goalVersion' = goalVersion

(* ---- 破坏 5：三元环（c1→c2→c3→c1） ------------------------------------ *)
ThreeCycle(c, d, e) ==
  /\ c # d /\ d # e /\ e # c
  /\ status[c] = "staging" /\ status[d] = "staging" /\ status[e] = "staging"
  /\ status' = [status EXCEPT ![c] = "formal", ![d] = "formal", ![e] = "formal"]
  /\ sup' = [sup EXCEPT ![c] = d, ![d] = e, ![e] = c]
  /\ everAdmitted' = [everAdmitted EXCEPT ![c] = TRUE]
  /\ stamp' = [stamp EXCEPT ![c] = goalVersion, ![d] = goalVersion, ![e] = goalVersion]
  /\ neg' = neg
  /\ idle30' = idle30
  /\ goalVersion' = goalVersion

Next ==
  \/ \E c \in Card :
        Extract(c) \/ Admit(c) \/ FeedbackNeg(c) \/ FeedbackPos(c)
        \/ TickIdle(c) \/ Demote(c) \/ Sunset(c) \/ Revive(c)
  \/ \E c, e \in Card : Supersede(c, e)
  \/ BumpAndReEval
  \/ \E c \in Card : UngatedPromote(c) \/ AdmitFull(c) \/ SelfSupersede(c)
  \/ \E c, d \in Card : TwoCycle(c, d)
  \/ \E c, d, e \in Card : ThreeCycle(c, d, e)

Spec == Init /\ [][Next]_vars

NoUngatedFormal == \A c \in Card : status[c] = "formal" => everAdmitted[c]
FormalCap == Cardinality(FormalCards) <= CapFormal
NoSelfSup == \A c \in Card : sup[c] # c
NoCycle2 == \A c, d \in Card : ~ (sup[c] = d /\ sup[d] = c)
NoCycle3 == \A c, d, e \in Card :
              ~ (sup[c] = d /\ sup[d] = e /\ sup[e] = c
                 /\ c # d /\ d # e /\ e # c)
SupLinkConsistent == \A c \in Card : sup[c] # NONE => status[sup[c]] = "superseded"
NoStaleFormal == \A c \in Card : status[c] = "formal" => stamp[c] = goalVersion
=============================================================================
