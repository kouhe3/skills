# Probe and Ledger — Glossary

Protocol terms for the **probe-and-ledger** skill. Use these terms in the skill, plans, ledgers, and specs. One concept has one term; do not rotate synonyms.

## Core loop

**claim**:
One row in the **ledger**: a **hypothesis**, two mutually exclusive **predictions**, and a **machine criterion**. One claim answers one question.
_Avoid_: assertion, statement, assumption

**hypothesis**:
The falsifiable sentence inside a **claim**. It states what is believed before the **probe**.
_Avoid_: guess, theory

**prediction**:
One of two mutually exclusive outcomes of a **hypothesis**, written so that one command can distinguish them.
_Avoid_: expectation

**probe**:
A disposable, read-only check that decides one **claim**. A probe is not a test and not an experiment.
_Avoid_: experiment, test, trial, investigation

**probe round**:
One complete loop: **claim** → **probe** → **record** → **promote**. A round adds one row to the **ledger**.
_Avoid_: iteration, experiment cycle

**ledger**:
The append-only file `docs/facts.md` that stores every **claim** and its **status**.
_Avoid_: log, record, journal, register, facts table

**record** (verb):
Write the **probe** result and the new **status** back to the preregistered **claim** row.
_Avoid_: log, save

**promote**:
Move a confirmed result into one of four **destinations**: **ledger**, plan, **instrument**, or bin.
_Avoid_: commit, upgrade

**destination**:
One of the four places every piece of code must land: **ledger**, plan, **instrument**, or bin.
_Avoid_: home, bucket, sink

**preregister**:
Append a **pending** claim row (a **hypothesis**, **predictions**, and a **machine criterion**) to the **ledger** before touching production code.
_Avoid_: log first, pre-record, register later

**fact id**:
The stable identifier `F##` of a **claim** row. Ids only grow.
_Avoid_: claim id, row number

## Gate and criteria

**gate**:
The pre-work decision: proceed, reshape then proceed, or refuse. The gate outcome is written at the top of the plan.
_Avoid_: checkpoint, approval

**testability gate**:
The mandatory check before implementation: a test id, one **machine criterion** command, a **positive case**, and a mandatory-FAIL **negative case**. All four must exist.
_Avoid_: readiness check

**blocked**:
A valid delivery state: work cannot start because a required item is missing. The record names the missing item, its owner, and the re-entry condition.
_Avoid_: failed, postponed

**criterion** (plural **criteria**):
A machine-checkable PASS/FAIL condition written as `<command> → PASS=<condition>`, with floor, tolerance, and window.
_Avoid_: check, condition, assertion, metric, rule

**machine criterion**:
A **criterion** that one command evaluates without human judgment.
_Avoid_: check

**positive case**:
An input that must pass, proving the instrument can observe the target behaviour.
_Avoid_: happy path

**negative case**:
An input that must FAIL on the **criterion**. It must sit on a difference that stays absent long-term.
_Avoid_: bad case, failure case

**oracle**:
The source of expected behaviour: a reference implementation, original binary, specification, or authoritative dataset. Treat it as read-only.
_Avoid_: gold standard, truth source

**criterion form**:
The comparison shape chosen from the input's random source: byte-wise, fields, invariant, structure, decoded-equivalent, decision, or alias.
_Avoid_: comparison type

## Ledger and evidence

**status**:
One of the ledger states: `pending`, `proven (behaviour)`, `proven (mechanism)`, `proven (phenomenon)`, `disproven`, `stale`, or `snapshot`.
_Avoid_: confirmed, verified, valid, expired, archived

**pending**:
The preregistered **claim** has a **hypothesis**, **predictions**, and a **machine criterion**, but no result yet.

**proven (behaviour)**:
Output or call order matches the **oracle**. The mechanism is not attributed.

**proven (mechanism)**:
The output matches the **oracle** and the evidence explains why: source, disassembly, or a reproducible mechanism demonstration.

**proven (phenomenon)**:
An L4 observed difference. It authorizes recording and acceptance of that phenomenon only.

**disproven**:
A **probe** or a new observation contradicts the **claim**; the row is struck through and an erratum row states the correction.

**stale**:
The conclusion expired after an upstream change. Affected L3/L4 rows are marked `stale` in bulk.

**snapshot**:
A build-dependent coverage or pass count. It carries a build fingerprint and four self-check hooks: corpus + instrument version; each unit produces output; baseline before action; unit + window.

**source**:
The replayable location of evidence: `path:line`, a command, or observation steps. Cite the narrowest layer.
_Avoid_: reference, citation, origin

**evidence level**:
One of L1–L4, assigned by the lowest credible source: L1 decompiled source or guess; L2 bytecode/symbols/type dump/real call sequence; L3 logs/breakpoints/profiler/assertions; L4 real-machine observation or second independent implementation.
_Avoid_: tier, grade

**append-only**:
The ledger invariant: fact ids only grow and rows are never deleted. An inline status change or strikethrough is allowed.
_Avoid_: immutable, write-once

**floor**:
The difference between two independent A/A collections. It is the quantization lower bound of a measurement.
_Avoid_: noise baseline

**boundary**:
What the instrument cannot see.

**scale**:
Crash, call order, state value, or output; every number carries an observation unit.
_Avoid_: scope

## Workspace and coverage

**instrument**:
A reusable, tracked tool under `tools/` that measures or verifies behaviour, has a criterion, and passes its own self-check.
_Avoid_: tool, helper

**lane**:
An isolated observation surface with its own namespace and ledger cell. A lane is not one function.
_Avoid_: slice, shard, thread

**coverage domain**:
The table that enumerates every quantity that determines behaviour, with state `measured`, `unmeasured`, or `unknown`.
_Avoid_: coverage table, test matrix

**measured**:
The coverage domain row has a criterion, a positive case, a mandatory-FAIL negative case, and a floor; it cites a fact id and a command.

**unmeasured**:
The quantity is enumerated and located, but no criterion exists. This is the default for uncovered items.

**unknown**:
The quantity is not even located; name the missing observation or code section.

**spaghetti codebase**:
A codebase whose behaviour cannot be read reliably from its documentation: legacy, undocumented or untested code, decompiled output, or an undocumented SDK.
_Avoid_: legacy mess, dirty code
