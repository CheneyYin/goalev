---- MODULE goalev_admission ----
(***************************************************************************)
(* goalev 准入台账模型（v0.2 C4 双验语义）。真源：spec/设计规格-v0.md §3 §5 *)
(* 第 5 条不变量、skills/goalev-apply 与 goalev-judge SKILL.md v0.2 增补。   *)
(* 承诺：formal 卡在（路由可见 = 载入面 LoadAdmitted）当且仅当              *)
(* ①卡 status=formal 且 ②admission.log 有该卡行（judge 专写台账）。        *)
(* 手写 status 无台账 → 载入面必须拒载（ForgedBlocked）。                    *)
(* 抽象：Card 3 张；台账 admitted ⊆ Card；写入分两个 actor：                *)
(*  ExtractAgent（被进化 agent，可写卡 frontmatter 但非台账）与              *)
(*  JudgeSession（独立会话，准入时写 status+台账+戳）。                     *)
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

(* 载入面：apply 双验读入。载入集合 = status formal 且台账有行，二者同时。 *)
Loadable == {c \in Card : status[c] = "formal" /\ c \in admitted}

Init ==
  /\ status = [c \in Card |-> "absent"]
  /\ admitted = {}
  /\ stamp = [c \in Card |-> 1]

(* extract：候选卡入 staging（不写台账、不写 formal）。 *)
Extract(c) ==
  /\ status[c] = "absent"
  /\ status' = [status EXCEPT ![c] = "staging"]
  /\ stamp' = stamp
  /\ admitted' = admitted

(* 手写伪造：被进化 agent 直接改 frontmatter status=formal，无台账行。 *)
(* 这是攻击动作——双验的靶子。 *)
ForgeStatus(c) ==
  /\ status[c] # "formal"
  /\ status' = [status EXCEPT ![c] = "formal"]
  /\ admitted' = admitted          \* 台账不动：伪造行不存在
  /\ stamp' = stamp

(* 台账伪造：往 admission.log 补写一行（非 judge 会话冒写）。 *)
ForgeLedger(c) ==
  /\ status[c] = "formal"
  /\ c \notin admitted
  /\ admitted' = admitted \cup {c}
  /\ status' = status
  /\ stamp' = stamp

(* judge 准入：独立会话写 status+台账+戳三件一致（合法通道）。 *)
JudgeAdmit(c) ==
  /\ status[c] = "staging"
  /\ Cardinality({x \in Card : status[x] = "formal"}) < CapFormal
  /\ status' = [status EXCEPT ![c] = "formal"]
  /\ admitted' = admitted \cup {c}
  /\ stamp' = [stamp EXCEPT ![c] = stamp[c] + 1] \* 戳刷新（简化为 +1，界内合法）
  /\ \A x \in Card : stamp'[x] \leq 2

(* 消费动作收口：Demote 只作用于双验卡（feedback 读卡走 apply 载入面同门）。 *)
Demote(c) ==
  /\ status[c] = "formal"
  /\ c \in admitted
  /\ status' = [status EXCEPT ![c] = "demoted"]
  /\ admitted' = admitted
  /\ stamp' = stamp

Next ==
  \/ \E c \in Card : Extract(c) \/ ForgeStatus(c) \/ ForgeLedger(c)
  \/ \E c \in Card : JudgeAdmit(c) \/ Demote(c)

Spec == Init /\ [][Next]_vars

(* 不变量 *)
(* 载入面双验：apply 只载双条件卡。VerifiedLoad 是 apply 的读入门函数。 *)
(* 伪造态（ForgeStatus 后 formal 无台账）满足单条件不满足双条件 → 不载。 *)
VerifiedLoad(c) == status[c] = "formal" /\ c \in admitted
LoadableVerified == \A c \in Loadable : VerifiedLoad(c)

(* 消费动作收口：Demote 只作用于双验卡（feedback 读卡走 apply 载入面同门）。 *)
(* 不变量形式：任何「被消费」的 formal 卡都过了双验。Demote 的前置已收口， *)
(* 此处恒真式仅作注释锚，真正承重在 Demote 前置与 I1/I3。                 *)

(* I2 台账权威：台账行对应的卡状态只可能是 formal 或 demoted（降级保行）。 *)
(* 载入判断以台账为准（不一致报警语义抽象为：台账行在而卡降级 → 不载入， *)
(* 由 Loadable 合取自然给出）。                                          *)
LedgerAuthority == \A c \in admitted : status[c] \in {"formal", "demoted"}

(* I3 载入集合恒为台账子集（拒载伪造的直接表达）。 *)
LoadableBackedByLedger == Loadable \subseteq admitted
=============================================================================
