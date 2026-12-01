# Bridge seam probe — blocker report

Measured tree: `/Users/larsde/src/aburo-bridge-seam-probe` branch `bridge-seam-probe`, HEAD `0abe296` before this probe.

## Judgment

Pure Aburo `.k` can compose the existing Koru bridge/runtime host substrate only in the weak, already-measured sense: a pure `.k` host can call `std/bridge:run`/`std/runtime:run` with Koru wire source, and the registered Koru scope machinery dynamically dispatches that wire. That is not an honest executable membrane for the green Aburo evaluator decision record.

The honest boundary is the one the evaluator already pins: Aburo/evaluation supplies decision envelopes; a host/Koru bridge membrane performs registered-capability dispatch and returns receipts. The existing Koru bridge cannot be reused as the final envelope membrane by serializing the decision record back into wire, because the Aburo tracer explicitly says the bridge does not receive turn source as a thing to parse, and because doing so would re-parse, re-resolve, and re-import the legacy session-binding machinery (`rN`/implicit result behavior) the seam forbids.

No precise executable red oracle for end-to-end dispatch can be pinned without crossing at least one unruled semantic boundary. The first non-mechanical semantic ruling is:

> **What is the membrane's denotation/value representation — concretely, how does a receipt represent a produced plain value versus an opaque bridge reference, and how does that representation become the typed argument of the next registered capability without evaluator inspection?**

Evidence that this is the first blocker, not an implementation detail:

- `src/evaluator.k:12-17` states that denotations are opaque `i64` tokens only at the evaluator seam and that the value-model ruling is deliberately not pinned.
- `capabilities/execution-red/evaluator-surface-proposal.md:148-150` names D1: denotation representation is SPEC-OPEN.
- `capabilities/tracer-verticals/003-binding-reference-chain.md:276` says the plain-value versus bridge-reference boundary gates dispatch envelopes, contract checking, observability, and cross-runtime semantics.
- `SPEC.md:302-306` rules the plane split (plain immutable values by value/serialization; custodied entities behind opaque references), but `SPEC.md:310` leaves reference representation, serialization, lifetime, revocation, custody transfer, and taxonomy open.
- Existing Koru resource dispatch uses string tokens at the dispatcher boundary (`koru_std/interpreter.resdispatch.kz:52,68`) while `DispatchResult` also carries a runtime numeric `ref_id` (`koru_std/interpreter.contracts.kz:22-27`). Neither is an Aburo value/reference ruling; choosing either would be inventing one.

## Exact substrate evidence

### What the existing Koru substrate proves

- `440_006_bridge_run_turns_in_koru/input.k:23-30` is a pure `.k` entry importing `std/bridge`, creating a bridge, and calling `run(br, source: ...)` across turns.
- `440_006.../session.kz:12-27` registers a `files` scope with `open` and `close-file` through `~std/runtime:register`.
- `koru_std/runtime.kz:791-816` generates a scope dispatcher that compares the invocation path string against registered events and calls the matching event dispatcher.
- `koru_std/runtime.kz:948-990` builds the runtime scope table from generated descriptors and dispatch function pointers.

So the registration → spelling → capability execution problem has real Koru prior art. It is compile-time registration plus generated dispatch tables, then dynamic interpretation of wire invocations.

### Why that substrate is not the Aburo envelope membrane

- `koru_std/runtime.run.kz:3-5` accepts `source: string` and `scope: string`; `koru_std/bridge.run.kz:32` accepts `source: string<*>`; neither accepts evaluator decision rows.
- `koru_std/bridge.dispatch-scope.kz:19,35-36` normalizes wire text and passes `.source = wire` into the interpreter run.
- `koru_std/bridge.dispatch-scope.kz:44-46` installs the legacy session bind adapter and counter, the rN-style durable session behavior the probe was explicitly told not to import.
- `capabilities/tracer-verticals/001-bare-produce.md:141` rules the opposite direction for Aburo: the bridge crosses in capability key, typed arguments, result disposition, correlation, and constraints; it does **not** receive turn source as a thing to parse.
- `SPEC.md:760` says C-079 composition is required but the exact registration API is pending.
- `src/evaluator.k:1-10` has no invocation mechanism by construction; `:87-111` resolves capability/field rows by spelling join; `:231-252` joins receipts into bindings and emits denotation-carrying dispatch rows.

The smallest honest membrane shape is therefore narrow but real:

1. host/runtime owns turn driving and correlation;
2. evaluator emits the next dispatch-decision envelope (capability row, field rows, denotations, result-disposition evidence, provenance token);
3. host/Koru membrane resolves that row against registered capability contracts, invokes the registered capability through bridge-owned dispatch, applies custody/transition truth, and returns a machine receipt;
4. runtime/session feeds that receipt back into evaluation as opaque denotation evidence;
5. no Aburo source is reparsed by the bridge, and no binding spelling crosses as authority.

This is not implementable as a precise oracle yet because step 3/4 depends on the unruled denotation representation above. The later terminal-chain disposition question (`evaluator-surface-proposal.md:158-161`) is also open, but it is not the first blocker: the producer receipt cannot even be represented honestly for handoff into the consumer until D1/§10 is ruled.

## Board run

`capabilities/execution-red`: `/Users/larsde/src/koru/zig-out/bin/koruc suite.k test` measured **16/16 passed** on 2026-12-02 in this session. This confirms the evaluator decision-record baseline remains green; it does not measure end-to-end capability execution.

Note: a Koru regression board was already running in another session (`pgrep` showed `run_regression.sh` and multiple `zig build` processes). No Koru source was edited and no Koru board was launched by this probe.

## Classification

- Missing implementation: an envelope-ingesting host/Koru bridge membrane does not exist.
- Blocking missing user ruling: the membrane denotation/value/reference representation (D1 / SPEC §10 / seam-map open ruling 3), before any honest oracle can distinguish implementation red from invented semantics.
- Also pending but downstream: exact registration API (`SPEC.md:760`), terminal-chain result disposition (`evaluator-surface-proposal.md:158-161`), outcome/effect protocol evidence (D2), public failure vocabulary (D8).

## Next user ruling needed

Rule the minimum receipt/denotation plane for vertical 003 only:

1. Is a produced plain value carried inline in receipts/envelopes, and in what representation?
2. Is a produced custodied/resource value carried as opaque bridge reference, and in what representation?
3. May the vertical-003 probe choose plain integer denotations only, deferring resource references while still honestly exercising dynamic registered-capability dispatch?

The first mechanical step after that ruling is to write a red membrane oracle with one registered dynamically dispatched producer and consumer, using only the ruled representation, plus controls proving (a) the evaluator already emits the exact envelope rows and (b) existing Koru registration can dispatch the same capability spellings through wire — while the oracle itself requires envelope ingestion, not wire reparse.

## Salvaged control measurement

`membrane_scope_control.k` is the narrow substrate control only. After correcting its measured direct-result JSON spelling, `koruc run membrane_scope_control.k` prints `PASS MEMBRANE-SCOPE-CONTROL registration-derived-dynamic-dispatch consume-received-777 returned-778`. This proves registration-derived dynamic dispatch exists in the Koru substrate. It does not satisfy the Aburo membrane because the control remains wire-driven and interpreter-owned.
