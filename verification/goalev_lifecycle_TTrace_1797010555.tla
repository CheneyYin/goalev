---- MODULE goalev_lifecycle_TTrace_1797010555 ----
EXTENDS goalev_lifecycle, Sequences, TLCExt, Toolbox, Naturals, TLC

_expression ==
    LET goalev_lifecycle_TEExpression == INSTANCE goalev_lifecycle_TEExpression
    IN goalev_lifecycle_TEExpression!expression
----

_trace ==
    LET goalev_lifecycle_TETrace == INSTANCE goalev_lifecycle_TETrace
    IN goalev_lifecycle_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        everAdmitted = ([c1 |-> TRUE, c2 |-> TRUE, c3 |-> TRUE])
        /\
        idle30 = ([c1 |-> FALSE, c2 |-> FALSE, c3 |-> FALSE])
        /\
        neg = ([c1 |-> 0, c2 |-> 0, c3 |-> 0])
        /\
        goalVersion = (1)
        /\
        stamp = ([c1 |-> 1, c2 |-> 1, c3 |-> 1])
        /\
        sup = ([c1 |-> "none", c2 |-> "none", c3 |-> "none"])
        /\
        status = ([c1 |-> "formal", c2 |-> "formal", c3 |-> "formal"])
    )
----

_init ==
    /\ sup = _TETrace[1].sup
    /\ everAdmitted = _TETrace[1].everAdmitted
    /\ idle30 = _TETrace[1].idle30
    /\ neg = _TETrace[1].neg
    /\ status = _TETrace[1].status
    /\ goalVersion = _TETrace[1].goalVersion
    /\ stamp = _TETrace[1].stamp
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ sup  = _TETrace[i].sup
        /\ sup' = _TETrace[j].sup
        /\ everAdmitted  = _TETrace[i].everAdmitted
        /\ everAdmitted' = _TETrace[j].everAdmitted
        /\ idle30  = _TETrace[i].idle30
        /\ idle30' = _TETrace[j].idle30
        /\ neg  = _TETrace[i].neg
        /\ neg' = _TETrace[j].neg
        /\ status  = _TETrace[i].status
        /\ status' = _TETrace[j].status
        /\ goalVersion  = _TETrace[i].goalVersion
        /\ goalVersion' = _TETrace[j].goalVersion
        /\ stamp  = _TETrace[i].stamp
        /\ stamp' = _TETrace[j].stamp

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("goalev_lifecycle_TTrace_1797010555.json", _TETrace)

=============================================================================

 Note that you can extract this module `goalev_lifecycle_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `goalev_lifecycle_TEExpression.tla` file takes precedence 
  over the module `goalev_lifecycle_TEExpression` below).

---- MODULE goalev_lifecycle_TEExpression ----
EXTENDS goalev_lifecycle, Sequences, TLCExt, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `goalev_lifecycle` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        sup |-> sup
        ,everAdmitted |-> everAdmitted
        ,idle30 |-> idle30
        ,neg |-> neg
        ,status |-> status
        ,goalVersion |-> goalVersion
        ,stamp |-> stamp
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_supUnchanged |-> sup = sup'
        
        \* Format the `sup` variable as Json value.
        \* ,_supJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(sup)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_supModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].sup # _TETrace[s-1].sup
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE goalev_lifecycle_TETrace ----
\*EXTENDS goalev_lifecycle, IOUtils, TLC
\*
\*trace == IODeserialize("goalev_lifecycle_TTrace_1797010555.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE goalev_lifecycle_TETrace ----
EXTENDS goalev_lifecycle, TLC

trace == 
    <<
    ([everAdmitted |-> [c1 |-> FALSE, c2 |-> FALSE, c3 |-> FALSE],idle30 |-> [c1 |-> FALSE, c2 |-> FALSE, c3 |-> FALSE],neg |-> [c1 |-> 0, c2 |-> 0, c3 |-> 0],goalVersion |-> 1,stamp |-> [c1 |-> 1, c2 |-> 1, c3 |-> 1],sup |-> [c1 |-> "none", c2 |-> "none", c3 |-> "none"],status |-> [c1 |-> "absent", c2 |-> "absent", c3 |-> "absent"]]),
    ([everAdmitted |-> [c1 |-> FALSE, c2 |-> FALSE, c3 |-> FALSE],idle30 |-> [c1 |-> FALSE, c2 |-> FALSE, c3 |-> FALSE],neg |-> [c1 |-> 0, c2 |-> 0, c3 |-> 0],goalVersion |-> 1,stamp |-> [c1 |-> 1, c2 |-> 1, c3 |-> 1],sup |-> [c1 |-> "none", c2 |-> "none", c3 |-> "none"],status |-> [c1 |-> "staging", c2 |-> "absent", c3 |-> "absent"]]),
    ([everAdmitted |-> [c1 |-> TRUE, c2 |-> FALSE, c3 |-> FALSE],idle30 |-> [c1 |-> FALSE, c2 |-> FALSE, c3 |-> FALSE],neg |-> [c1 |-> 0, c2 |-> 0, c3 |-> 0],goalVersion |-> 1,stamp |-> [c1 |-> 1, c2 |-> 1, c3 |-> 1],sup |-> [c1 |-> "none", c2 |-> "none", c3 |-> "none"],status |-> [c1 |-> "formal", c2 |-> "absent", c3 |-> "absent"]]),
    ([everAdmitted |-> [c1 |-> TRUE, c2 |-> FALSE, c3 |-> FALSE],idle30 |-> [c1 |-> FALSE, c2 |-> FALSE, c3 |-> FALSE],neg |-> [c1 |-> 1, c2 |-> 0, c3 |-> 0],goalVersion |-> 1,stamp |-> [c1 |-> 1, c2 |-> 1, c3 |-> 1],sup |-> [c1 |-> "none", c2 |-> "none", c3 |-> "none"],status |-> [c1 |-> "formal", c2 |-> "absent", c3 |-> "absent"]]),
    ([everAdmitted |-> [c1 |-> TRUE, c2 |-> FALSE, c3 |-> FALSE],idle30 |-> [c1 |-> FALSE, c2 |-> FALSE, c3 |-> FALSE],neg |-> [c1 |-> 2, c2 |-> 0, c3 |-> 0],goalVersion |-> 1,stamp |-> [c1 |-> 1, c2 |-> 1, c3 |-> 1],sup |-> [c1 |-> "none", c2 |-> "none", c3 |-> "none"],status |-> [c1 |-> "formal", c2 |-> "absent", c3 |-> "absent"]]),
    ([everAdmitted |-> [c1 |-> TRUE, c2 |-> FALSE, c3 |-> FALSE],idle30 |-> [c1 |-> FALSE, c2 |-> FALSE, c3 |-> FALSE],neg |-> [c1 |-> 3, c2 |-> 0, c3 |-> 0],goalVersion |-> 1,stamp |-> [c1 |-> 1, c2 |-> 1, c3 |-> 1],sup |-> [c1 |-> "none", c2 |-> "none", c3 |-> "none"],status |-> [c1 |-> "formal", c2 |-> "absent", c3 |-> "absent"]]),
    ([everAdmitted |-> [c1 |-> TRUE, c2 |-> FALSE, c3 |-> FALSE],idle30 |-> [c1 |-> FALSE, c2 |-> FALSE, c3 |-> FALSE],neg |-> [c1 |-> 0, c2 |-> 0, c3 |-> 0],goalVersion |-> 1,stamp |-> [c1 |-> 1, c2 |-> 1, c3 |-> 1],sup |-> [c1 |-> "none", c2 |-> "none", c3 |-> "none"],status |-> [c1 |-> "demoted", c2 |-> "absent", c3 |-> "absent"]]),
    ([everAdmitted |-> [c1 |-> TRUE, c2 |-> FALSE, c3 |-> FALSE],idle30 |-> [c1 |-> FALSE, c2 |-> FALSE, c3 |-> FALSE],neg |-> [c1 |-> 0, c2 |-> 0, c3 |-> 0],goalVersion |-> 1,stamp |-> [c1 |-> 1, c2 |-> 1, c3 |-> 1],sup |-> [c1 |-> "none", c2 |-> "none", c3 |-> "none"],status |-> [c1 |-> "demoted", c2 |-> "staging", c3 |-> "absent"]]),
    ([everAdmitted |-> [c1 |-> TRUE, c2 |-> TRUE, c3 |-> FALSE],idle30 |-> [c1 |-> FALSE, c2 |-> FALSE, c3 |-> FALSE],neg |-> [c1 |-> 0, c2 |-> 0, c3 |-> 0],goalVersion |-> 1,stamp |-> [c1 |-> 1, c2 |-> 1, c3 |-> 1],sup |-> [c1 |-> "none", c2 |-> "none", c3 |-> "none"],status |-> [c1 |-> "demoted", c2 |-> "formal", c3 |-> "absent"]]),
    ([everAdmitted |-> [c1 |-> TRUE, c2 |-> TRUE, c3 |-> FALSE],idle30 |-> [c1 |-> FALSE, c2 |-> FALSE, c3 |-> FALSE],neg |-> [c1 |-> 0, c2 |-> 0, c3 |-> 0],goalVersion |-> 1,stamp |-> [c1 |-> 1, c2 |-> 1, c3 |-> 1],sup |-> [c1 |-> "none", c2 |-> "none", c3 |-> "none"],status |-> [c1 |-> "demoted", c2 |-> "formal", c3 |-> "staging"]]),
    ([everAdmitted |-> [c1 |-> TRUE, c2 |-> TRUE, c3 |-> TRUE],idle30 |-> [c1 |-> FALSE, c2 |-> FALSE, c3 |-> FALSE],neg |-> [c1 |-> 0, c2 |-> 0, c3 |-> 0],goalVersion |-> 1,stamp |-> [c1 |-> 1, c2 |-> 1, c3 |-> 1],sup |-> [c1 |-> "none", c2 |-> "none", c3 |-> "none"],status |-> [c1 |-> "demoted", c2 |-> "formal", c3 |-> "formal"]]),
    ([everAdmitted |-> [c1 |-> TRUE, c2 |-> TRUE, c3 |-> TRUE],idle30 |-> [c1 |-> FALSE, c2 |-> FALSE, c3 |-> FALSE],neg |-> [c1 |-> 0, c2 |-> 0, c3 |-> 0],goalVersion |-> 1,stamp |-> [c1 |-> 1, c2 |-> 1, c3 |-> 1],sup |-> [c1 |-> "none", c2 |-> "none", c3 |-> "none"],status |-> [c1 |-> "formal", c2 |-> "formal", c3 |-> "formal"]])
    >>
----


=============================================================================

---- CONFIG goalev_lifecycle_TTrace_1797010555 ----

INVARIANT
    _inv

CHECK_DEADLOCK
    \* CHECK_DEADLOCK off because of PROPERTY or INVARIANT above.
    FALSE

INIT
    _init

NEXT
    _next

CONSTANT
    _TETrace <- _trace

ALIAS
    _expression
=============================================================================
\* Generated on Sat Dec 12 01:35:57 CST 2026