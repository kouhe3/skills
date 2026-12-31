---
name: probe-and-ledger
license: MIT
description: "Evidence-first gate and ledger loop for spaghetti codebases (legacy, undocumented, untested code, decompiled output, undocumented SDKs). Use when documentation or source cannot be trusted, when a binary acceptance criterion cannot be written, or when progress depends on trial and error: pass the testability gate, then run claim → probe → record → promote rounds that preregister a hypothesis and a machine criterion in an append-only ledger before touching production code."
---

# Probe and Ledger

When sources are untrusted, **facts come before plans**. This skill is the entry gate and the working loop for a **spaghetti codebase**: decide whether work can start, then settle every **claim** with a **probe** and record it in an append-only **ledger**.

Core rule: every piece of code lands in one of four **destinations** — the **ledger**, the plan, an **instrument** under `tools/`, or the bin. Anything else is debt.

**First 60 seconds**: read this skill before touching production code. Your first action is to append a `pending` **claim** row to the **ledger** (hypothesis + mutually exclusive predictions + machine criterion), not to edit code. Protocol terms are defined in `references/glossary.md`.

## 0. Gate: decide before you write

Classify the task first:

| Task | Action |
|---|---|
| Docs, comments, plan cleanup, research only | Do it directly; no preregistration, no claim row. Add a claim only when a conclusion must be recorded. |
| Bug with a stable reproduction | Reproduce before fixing; put the reproduction command in the ledger. |
| Want to grill or write a spec first | Ask the user only about scope, priority, and trade-offs. Questions about behaviour, format, or coverage become `pending` + probe or prototype. |
| Route not chosen | Comparing options uses a candidate table only (method, existing evidence, failure surface, cost, recommendation). Choose the route, then pass the gate and preregister. |
| Behaviour equivalence or coverage ("all tests pass") | Deliver a **coverage domain** table first (`docs/coverage-domain.md`); without it the gate outcome is reshape. |
| Implementation or reimplementation | Pass the **testability gate** before writing code. |
| Requirement unclear | Build a minimal vertical slice that runs in this session; treat it as a probe, record the result, then write the plan. |
| Parallel lanes or subagents | Freeze the observation surface first: oracle, criterion command, instrument, lane table, and isolated namespace. |
| Freeze, hand off, or change target | Record the gate result in the frozen tree; move the whole tree and verify it runs in place. |

### Three gate outcomes

| Outcome | Condition | Next step |
|---|---|---|
| **Proceed** | Key premises have L2+ evidence, the criterion is binary, coverage work has a coverage domain, implementation work passes the testability gate | Write acceptance criteria and a plan. |
| **Reshape then proceed** | Premises can be proven but are not yet proven, or the criterion is not binary | List reshape items; return to the gate. |
| **Refuse** | No oracle exists and none can be built, or the answer depends on subjective judgment | Write what is missing, who must supply it, the cost, and a re-entry condition. `blocked` is a valid delivery. |

### Testability gate (mandatory before implementation)

Four items must exist before code is written:

1. a **test id**;
2. one **machine criterion** command;
3. a **positive case**;
4. a **negative case** that must FAIL.

If any item is missing, the work is not verifiable: do not implement it. Record `blocked` plus a re-entry condition. The same gate applies to an **instrument**: self-check it (A/A floor, positive control, version check) before it judges the target.

A **negative case** must sit on a difference that stays absent long-term. "The feature is not implemented yet" is a temporary difference: once the implementation is correct, that case turns green. When no long-term negative case exists, use a known defect recorded in the ledger and mark it as a defect. When all known differences are fixed, the negative group should be empty and pipeline self-checks take over. Do not invent a fake negative case.

### Reshape before you proceed

Answer five questions. If an answer is no or has no reason, add a reshape item first:

1. Is there a solution in polynomial time?
2. Is the state space finite?
3. Does feedback arrive in seconds?
4. Is the criterion direct?
5. Can the work be sliced and run in parallel?

Reshape items: build an oracle; parameterize the target; synthesize a contract probe; synthesize an input fixture; add state readback; shrink the state space; change the criterion; change the scale; slice and parallelize; compress feedback.

The **parallel gate** opens only when the observation surface is frozen: oracle, criterion command, instruments, lane table, and isolated namespaces. Claims and instrument bootstrap stay serial.

### Criterion form

Choose the criterion form from the random source in the input, not from the type of object:

| Form | Use when |
|---|---|
| Byte-wise | The input is fully deterministic. |
| Fields | The input has random segments but a fixed structure. |
| Invariant | The algorithm is random; only a property is stable. |
| Structure | Order and bytes vary; the parsed structure is stable. |
| Decoded-equivalent | Encoded bytes vary; decoded output is stable. |
| Decision | Output is accept/reject plus a message; enumerate branches. |
| Alias | Output is whether another object changes ("write one, read two"). |

A wrong form is a wrong criterion: it produces permanent false differences that read as implementation bugs.

## 1. The loop: claim → probe → record → promote

One **probe round** is the smallest unit that can be recorded. Complete all four steps and the ledger has one more row. For repeated rounds on the same observation surface, reuse the previous **lane** package and write only the differences.

### 1.1 Claim — preregister

Write three lines:

1. **Hypothesis**: one sentence that can be true or false; confidence high / medium / low; "if wrong, most likely at ___".
2. **Mutually exclusive predictions**: if true → ___; if false → ___. One command must distinguish the two.
3. **Machine criterion**: `<command>` → `PASS=<condition>` (include floor, tolerance, and window).

Write all three, then append a `pending` claim row to the ledger **before touching production code**. A probe that runs before the row exists is not preregistration. If code is already changed and the row is missing: keep the patch → revert the production change → append the `pending` row → replay the patch → run the criterion.

Update the same row while evidence lands. A changed hypothesis or criterion updates that row; a new derived claim gets a new row. A probe file counts as part of the implementation batch: writing the probe or the implementation before the `pending` row is still a missed preregistration.

Claim shapes:

- **Mechanism claim**: the three lines above.
- **Survey / coverage claim**: scope (set × unit) + oracle version or fingerprint + criterion command. No hypothesis and no two predictions; record status `snapshot`.
- **Performance claim**: hotspot located by profiler or sampling; output fingerprint equal AND wall time lower; measure concurrency and batch size.
- **Instrument claim**: synthetic positive case, a true negative case, and the real host as a second layer of acceptance.

### 1.2 Probe

A **probe** is a disposable, read-only check.

- **Isolation**: own directory or namespace; equivalent build isolation; `probe` in file and commit names.
- **One-off**: read → print. Keep state in memory; skip abstraction, tests, and error handling.
- **Read-only production**: production code, shared configuration, source data, and the oracle are read-only. Vendor copies may be altered only with `altered (Fxxx)` and an oracle comparison.
- **Shared resources**: isolate them (profile, private desktop, virtual audio device) or back up and restore them in `finally`. Write the restore command in the ledger. Never run two instruments on the same shared resource in parallel without a lock.
- **Clean environment**: clear old processes, exclusive devices, leftover state, and auto-drive switches. Initialization arguments in the criterion command are part of the environment.
- **Current instrument version**: verify the current build artifact (fingerprint or md5). Default targets in criterion commands can point at an old build.
- **Output bytes**: capture bytes, then decode loosely. A traceback printed together with a green result means the instrument partly failed; it is not a pass.
- **One variable per round**.
- **Async streams**: drain to silence before the action, otherwise you attribute an earlier event to the current input.
- **State before input**: read process state, logs, or API first; screen anchors are a last resort. A fixed sleep is not a state judgment. Return `unknown` when state cannot be determined.
- **No reachable positive control means `unknown`**, not a conclusion about the environment.
- **Corpus avoids abort paths**: an assertion in the target can kill the whole script. Move abort cases to per-case processes and compare stdout of both sides. Print `valid=` separately so "read" and "valid" stay two facts.
- **Error state is sticky**: after the first parse error, later reads may return zeros from a static buffer. Judge only the first error position.
- **Differential oracle**: when the oracle is observable, capture its I/O first. Compare only the first divergence.
- **Before changing shared artifacts by mutation**: back up, write a marker, restore after the run, and verify sha256. Restore only the run that has a marker.
- **Each new lane runs at least one mutation**: change the implementation, not the criterion; confirm the build succeeded before running the criterion. A red result is valid evidence. A green result is also a conclusion: equivalent branch, expression gap, or two guards that alias each other. Restore the implementation afterward.

**Completion criterion**: at least one prediction is disproven (if both are killed, the hypothesis is wrong: open a new `pending` row); the output can be pasted into the `source` column of the ledger.

### 1.3 Record

The preregistered row exists. After the probe, update that row: set `status` to `proven (behaviour)`, `proven (mechanism)`, `proven (phenomenon)`, `disproven`, or `stale`, and add a replayable `source` (path:line / command / observation steps / A/A floor). Repeated probes of the same claim do not open a new row.

If a numeric prediction was wrong, record the measured value and name the wrong item in the closing note. Do not rewrite the preregistered text; the ledger is append-only and must show the path from assumption to measurement.

**Completion criterion**: another person can replay the `source` and reach the same conclusion.

### 1.4 Promote

| Result | Action |
|---|---|
| True | Fold the change into production code; add a plan task with `basis: F01`. |
| False | Strike through the row and roll back the prototype. |
| Still uncertain | Keep `pending`; state the two hypotheses the next round will distinguish. |

- A plan task needs `basis: <fact ids>`. Missing basis or a non-existent id → refuse to start; the ledger has drifted.
- Store prototypes on `probe/<project>` or in a gitignored `work/` directory.
- Promote a probe to an **instrument** under `tools/` when it is reused. The docstring must contain command, criterion, coverage boundary, and expiry condition. Run its positive case before commit and record the output.
- **Completion criterion**: all four destinations have a home — ledger row updated, plan has a basis task, script promoted to an instrument or deleted, prototype located.

## 2. Ledger

Default path: `docs/facts.md` (override with `FACTS_FILE`). The ledger is **append-only** and permanent. Never merge it into a plan file.

| id | claim | level | source | status | impact |
|---|---|---|---|---|---|
| F01 | Chart timestamps are integer milliseconds, not seconds | L3 | `chart_parser.py` read + one runtime log | proven (behaviour) | T8 |

- **One claim per row**: mechanism ("why / can") and coverage ("how many / which") are separate rows.
- **Level** is `L1`–`L4` only; suffixes (`L2-A`) or compounds (`L2/L4`) are allowed with an inline explanation; unrated is `TBD`.
- **Status** is one of: `pending` / `proven` / `disproven` / `proven (phenomenon)` / `stale` / `snapshot`. Write full qualifiers: `proven (behaviour)`, `proven (mechanism)`, `proven (phenomenon)`; never bare `proven`.
  - `proven (behaviour)` = output or call order matches the oracle.
  - `proven (mechanism)` = also explains why (source, disassembly, or a reproducible mechanism demonstration).
  - `proven (phenomenon)` = an L4 observed difference; authorizes recording and acceptance of that phenomenon only.
  - `snapshot` = build-dependent coverage or pass count; it carries a build fingerprint and four self-check hooks: corpus + instrument version; each unit produces output; baseline before action; unit + window.
  - `stale` = the conclusion expired after an upstream change; mark affected L3/L4 rows `stale` in bulk.
- **Source** must be replayable; cite the narrowest layer (probe comment, function doc, fixture header) so the next agent can find it.
- **Ids only grow**: the `fact id` set never shrinks. Inline status changes and strikethroughs are allowed; deleting rows is not.
- **Preregistration errors**: do not edit the old row. Name the wrong item in the closing note and give the correct value.
- **Concurrent writes**: take id = current max + 1 and append immediately. Subagents use placeholder ids (`F2xx`); the orchestrator assigns final ids.
- **Appending**: write with binary or explicit newline. `git diff --numstat` shows `N 0` for additions; an inline status change is the same-count `-+` form. Run `scripts/append-only-check.sh` (if the target repo lacks it, run `git diff --numstat -- <facts> <plans>` and compare the fact-id sets).
- Cell pipes are escaped as `\|`.
- The **coverage domain** table is a separate document (`docs/coverage-domain.md`), not part of the ledger.

## 3. Evidence levels

| Level | Source | Authorizes | Does not authorize |
|---|---|---|---|
| L1 | Decompiled source, guesses, user recollection about behaviour | Probe direction | Implementation, acceptance, facts in a spec |
| L2 | Bytecode/instructions, symbols, type dumps, own parser dump, real call sequence | Implementation inside the observed scope | Cross-module inference; unobserved inputs |
| L3 | Logs, breakpoints, profiler, unit-test assertions | Implementation + technical acceptance | Player/user-visible behaviour |
| L4 | Real-machine observation, second independent implementation, replay of the same real sequence | Acceptance, `AGENTS.md`, regression baseline | — |

Use the **lowest** credible source, not the highest. A fact that mixes two sources is split into two rows. If L1 and L4 conflict, L4 wins and the L1 row gets an erratum.

**User statements**: intent, scope, trade-offs, and acceptance wording are user authority. Statements about target behaviour, format, or calling convention are L1 clues; `proven` requires L2+ or a probe criterion.

## 4. Reporting a conclusion

Only "difference / no difference" conclusions need the **four parts**; implementation notes, coverage snapshots, and status changes go to the ledger.

- **Floor**: difference between two independent collections = ___.
- **Boundary**: what the instrument cannot see = ___.
- **Criterion form**: count / magnitude / bitwise / geometry.
- **Scale**: crash / call order / state value / output; every number carries its observation unit.

A floor needs two independent collections; replaying the same log twice only proves deterministic parsing.

Coverage conclusions ("all green", "N/N passed") first check the **coverage domain**: only `measured` rows are conclusions; `unmeasured` and `unknown` are gaps. "All tests pass" is not a coverage claim.

### Attribution tools

- **Differential oracle**: capture the oracle's I/O first; compare only the first divergence.
- **Per-file bisection**: build both trees; align relocations first; swap half the files per round.
- **Revision narrowing**: compare revision-independent per-function similarity; find the jump point, not monotonic drift.

### Coverage domain

Declare completeness before measuring. Enumerate from code and data, not from existing tests: exports, fields, call sites, branch states, message × gate × entry cells, schemas, constants, option values (including the program default lane), input channels, and timing.

| Subsystem | Behaviour-determining quantities | Source | State | Criterion / instrument | Gap and re-entry |
|---|---|---|---|---|---|
| Example: force field | force law, application point, damping, dt, iterations | `F0xx`, `src/...:line` | `measured` | `step_ab` 787 steps | — |

States, never blank:

- `measured`: criterion + positive case + mandatory-FAIL negative case + floor; cites fact id and command.
- `unmeasured`: quantity enumerated and located, but no criterion. Default for uncovered items.
- `unknown`: quantity not even located; name the missing observation.

Before closing, run the completeness checks: every row cites code/data; every code/data item appears in a row; no blank or vague rows; existing instruments map to rows; plan acceptance items cite rows; every option value has a lane.

## 5. Stop conditions

Stop when any of these is true:

1. The next step is irreversible (delete a source asset, change a save or cache format, overwrite a shared resource, change production data) → ask for approval.
2. The only basis is L1 → get L2+ first.
3. The basis of an authorized task is disproven → re-evaluate that task and all downstream tasks.

## 6. Departures and re-entry

Changing the plan while working is normal. Append a change note to the plan: date, basis fact id, affected tasks, and the new decision. Approved items stay unchanged. If the basis is disproven, follow stop condition 3.

When a new request arrives mid-task, publish it to the tracker or the plan backlog and write "why deferred + re-entry condition". Insert it only when it conflicts with the current task's interface or data. Deferral is not cancellation.

## 7. Workspace defaults

- Ledger: `docs/facts.md` (`FACTS_FILE` overrides).
- Plan / todo: repository convention; default `docs/plans/`.
- Disposable probes: gitignored `work/`.
- Instruments: tracked `tools/`.
- Oracle: read-only.
- Coverage domain: `docs/coverage-domain.md`.
- Project overrides: `docs/agents/probe-and-ledger.md` if present (ledger path, plan globs, gate commands, shared-resource restore commands). Without it, use the defaults above.

**Exit artifact**: an as-built SPEC at `docs/SPEC-<base-hash>-<area>.md` contains only `proven` facts: criterion, command, measured numbers, and unjudgeable items with re-entry conditions. Keep targets and unimplemented work in a separate to-build SPEC. A missing fourth section (unjudgeable items + re-entry) makes the SPEC claim completeness it does not have.
