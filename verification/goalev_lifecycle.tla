---- MODULE goalev_lifecycle ----
(***************************************************************************)
(* goalev 经验卡生命周期模型。真源：spec/设计规格-v0.md §3 §4，票据      *)
(* 005/008/010/011 的 Resolution。验证不变量见 .cfg。                      *)
(* 抽象：20 卡封顶抽象为 CapFormal=2（机制不变、界缩小）；K=3 计满抽象为   *)
(* neg∈0..3；N=30 天抽象为布尔 idle30；人审与文件系统语义不在模型内。      *)
(***************************************************************************)
EXTENDS Naturals, FiniteSets

Card == {"c1", "c2", "c3"}
CapFormal == 2            \* 抽象规格 20 卡封顶（004-Q2）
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

(* 006-Q2 extract：候选卡落 staging，戳取落卡时的 goal_version（011-Q2）。 *)
Extract(c) ==
  /\ status[c] = "absent"
  /\ status' = [status EXCEPT ![c] = "staging"]
  /\ stamp' = [stamp EXCEPT ![c] = goalVersion]
  /\ everAdmitted' = [everAdmitted EXCEPT ![c] = FALSE]
  /\ neg' = [neg EXCEPT ![c] = 0]
  /\ idle30' = [idle30 EXCEPT ![c] = FALSE]
  /\ sup' = [sup EXCEPT ![c] = NONE]
  /\ goalVersion' = goalVersion

(* 005 judge 准入。满员时必须同一步挤出一张零命中正式卡（004-Q2）。       *)
(* everAdmitted 记「过过门」；judge 读当前 goal.md，故准入即重戳（005-Q3）。 *)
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

(* 008-Q3 新旧更替：新候选替换旧正式卡，旧卡当刻移出并标 superseded。     *)
(* supersede 正式卡属高影响须人审（005-Q4），人审在模型外。               *)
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

(* 006-Q3 feedback：负反馈累加（K=3 抽象为计数满 3）；命中清零命中钟。    *)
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

(* 时间抽象：某正式卡 30 天零命中（N=30 抽象为布尔置位）。                 *)
TickIdle(c) ==
  /\ status[c] = "formal"
  /\ idle30' = [idle30 EXCEPT ![c] = TRUE]
  /\ status' = status /\ sup' = sup /\ stamp' = stamp
  /\ neg' = neg /\ everAdmitted' = everAdmitted /\ goalVersion' = goalVersion

(* 008-Q1 K=3 连续负向降级；30 天零命中日落。全程只改状态字段（008-Q4）。 *)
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

(* v0.1 修订 F1（spec §4）：复活=重新准入。容量门禁同 Admit（满员挤出零命中卡），*)
(* 判据戳刷新；judge 重审三态在模型外（005-Q1，同其余 judge 动作）。              *)
Revive(c) ==
  /\ status[c] = "demoted"
  /\ \E e \in Card \cup {NONE} :
       /\ (e = NONE => Cardinality(FormalCards) < CapFormal)
       /\ (e # NONE => status[e] = "formal" /\ idle30[e]
                        /\ Cardinality(FormalCards) = CapFormal)
       /\ status' = IF e = NONE
                    THEN [status EXCEPT ![c] = "formal"]
                    ELSE [status EXCEPT ![c] = "formal", ![e] = "sunset"]
       /\ stamp' = [stamp EXCEPT ![c] = goalVersion]
       /\ neg' = [neg EXCEPT ![c] = 0]
       /\ idle30' = [idle30 EXCEPT ![c] = FALSE]
       /\ sup' = sup
       /\ everAdmitted' = everAdmitted
       /\ goalVersion' = goalVersion

(* 011 goal 变更全库重评：人审合入后立即原子扫一遍受影响卡（staging 同评）。 *)
(* keep=保持并重戳；reject=驳回即降级；hold=失效待议，当刻移出路由（v0.1 修 F2，*)
(* spec §4：进 demoted 理由标 hold，裁定 keep 后走复活重准入）。staging 卡的   *)
(* hold 仍为原地待议补证（011-Q3）。受影响=戳低于新版本（goalVersion+1）；v0.1 *)
(* 修正编码：原筛条件误比旧版本致永久筛空。                                 *)
BumpAndReEval ==
  /\ goalVersion < 2
  /\ \E f \in [Card -> Verdict] :
       /\ goalVersion' = goalVersion + 1
       /\ status' = [c \in Card |->
             IF stamp[c] < goalVersion + 1 /\ status[c] = "formal" /\ f[c] # "keep"
               THEN "demoted"
               ELSE status[c]]
       /\ stamp' = [c \in Card |->
             IF stamp[c] < goalVersion + 1 /\ status[c] \in {"formal", "staging"}
                /\ f[c] = "keep"
               THEN goalVersion + 1
               ELSE stamp[c]]
       /\ everAdmitted' = everAdmitted
       /\ neg' = [c \in Card |->
             IF stamp[c] < goalVersion + 1 /\ status[c] = "formal" /\ f[c] # "keep"
               THEN 0
               ELSE neg[c]]
       /\ idle30' = [c \in Card |->
             IF stamp[c] < goalVersion + 1 /\ status[c] = "formal" /\ f[c] # "keep"
               THEN FALSE
               ELSE idle30[c]]
       /\ sup' = sup

Next ==
  \/ \E c \in Card :
        Extract(c) \/ Admit(c) \/ FeedbackNeg(c) \/ FeedbackPos(c)
        \/ TickIdle(c) \/ Demote(c) \/ Sunset(c) \/ Revive(c)
  \/ \E c, e \in Card : Supersede(c, e)
  \/ BumpAndReEval

Spec == Init /\ [][Next]_vars

(* 不变量（承诺） *)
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
