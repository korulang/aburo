# Bridge seam probe — membrane red lane

Measured base tree before this lane: `/Users/larsde/src/aburo-membrane-red`, branch `membrane-red`, HEAD `9d86c6ebc54f0ccd68361b5905aed42fe7bc36d1`. Koru substrate citations were read in the live `/Users/larsde/src/koru` tree this session; no Koru source was edited.

## Current judgment after the denotation ruling

The first honest vertical-003 membrane oracle is now pinned red in `membrane_envelope_oracle.k`. The oracle measures whether a host/Koru membrane can ingest evaluator decision envelopes for:

```text
produce(): p |> consume(value: p)
```

then dynamically invoke the registered producer and consumer without receiving Aburo source, reparsing invocation text, or using legacy rN/session binding machinery; return tagged receipts; feed the producer receipt back into evaluation; and prove through `consume(value) -> value + 1` that consume received exactly inline integer `777` by returning `778`.

The user ruling applied here is narrower than a value model:

- kind `1` = `plain-int`, carrying the integer inline in tagged envelope/receipt evidence;
- kind `2` = `bridge-ref`, reserved for opaque bridge-owned references;
- bridge references are serializable in principle, and hard-to-guess tokens are at most hardening — provenance, ownership, and custody tracking are authoritative;
- multiple runtimes may share one bridge;
- vertical-003 membrane probes use plain integers only.

The oracle deliberately does not exercise `bridge-ref` and invents no serialized token encoding, text representation, custody transfer, revocation, expiration, persistence, failure vocabulary, or full value model.

## Exact existing-substrate map

### Exists: registration-derived dynamic dispatch through wire interpretation

`membrane_scope_control.k` is green and remains substrate-only. It proves that `std/runtime:register` can register `produce`/`consume`, `std/runtime:get-scope` can recover the generated scope dispatcher, and `std/interpreter:run` can dynamically dispatch wire spellings. It prints:

```text
PASS MEMBRANE-SCOPE-CONTROL registration-derived-dynamic-dispatch consume-received-777 returned-778
```

The substrate path is real:

- `/Users/larsde/src/koru/koru_std/runtime.kz:20` is the compile-time `register` transform.
- `/Users/larsde/src/koru/koru_std/runtime.kz:227-254` emits per-event dispatcher functions taking `*const ast.Invocation` and building typed tor input from `inv.args`.
- `/Users/larsde/src/koru/koru_std/runtime.kz:791-815` emits the public scope dispatcher: it reconstructs the invocation path string from the AST invocation and inline-selects the matching registered event dispatcher.
- `/Users/larsde/src/koru/koru_std/runtime.scopeverbs.kz:441-477` exposes `get-scope`, returning the dispatcher plus contract metadata function pointers.
- `/Users/larsde/src/koru/koru_std/runtime.run.kz:3-18` exposes public `run` with `source: string`; `:40-63` passes that source and the generated dispatcher into `std/interpreter:run`.

So registration → spelling → capability execution has real Koru prior art.

### Does not exist: an envelope-usable lower-level invocation path

The lower-level generated dispatcher boundary is **not** a structured-value invocation boundary. It consumes `*const ast.Invocation`, whose args are the interpreter's source-derived arg records. The only public interpreter entry points are:

- `std/interpreter:run` (`interpreter.run.kz:11-34`): requires `source: string` and parses/executes a flow;
- `std/interpreter:eval` (`interpreter.eval.kz:7-29`): requires a pre-parsed `*const ast.Flow` and still executes interpreter flow composition, validation, environments, arm bindings, and optional legacy session binding;
- host fallback dispatch (`interpreter.mounted.kz:191-220`): still receives `*const ast.Invocation` after the interpreter has evaluated a wire/AST invocation.

`std/bridge` is wire-owned all the way through: `bridge.dispatch-scope.kz:19` normalizes wire text, `:35-48` passes `.source = wire` into runtime run, and `:43-46` installs the legacy session environment, rN bind adapter, and bind counter. That is exactly the machinery this membrane lane forbids.

`eval` is the nearest lower-level path and is still not envelope dispatch: it bypasses the parse step only after some other machinery has manufactured an `ast.Flow`. There is no public substrate that accepts `(capability row or registered capability identity, typed tagged argument rows)` and invokes the registered tor directly. Nor is there a public constructor/lowering surface that turns evaluator decision rows into the compiler-internal `ast.Invocation` without re-entering source/AST machinery. Using either would be a workaround, not an honest envelope membrane.

### Exact missing host substrate classification

Missing implementation plus missing host substrate, not merely missing Aburo glue:

1. **Missing structured invocation primitive.** A bridge/host substrate entry point is needed that resolves a registered capability by bridge/registration identity and invokes it with already-typed argument evidence, without `source: string`, `ast.Flow`, or `ast.Invocation`.
2. **Missing receipt adapter at the same boundary.** That primitive must return machine receipt evidence correlated to the evaluator schedule node and tagged according to the ruled denotation plane (`plain-int` here; `bridge-ref` reserved).
3. **Missing registration-row correspondence.** Evaluator capability rows are execution-context row indexes. Existing Koru scopes expose spellings and generated metadata, but no ruled bridge-owned correspondence from evaluator capability row to registered capability activation/function. The probe fixture uses row order only as oracle context; SPEC §17/C-079 registration API remains open.
4. **Not missing for vertical 003:** custody transfer, revocation, reference serialization, resource activation semantics, outcome routing, failure vocabulary, multi-runtime attachment policy, or a general value model. These are downstream and deliberately unpinned.

## Oracle and controls

- `membrane_envelope_oracle.k` — red oracle. Current first failure measured by direct `koruc run`: `error[KORU002]: module not found: 'aburo/membrane'` at line 58. Classification: missing membrane implementation, blocked by the missing structured host invocation substrate above. The file pins five assertions: initial evaluator producer-only envelope; tagged producer receipt; receipt feedback causing the exact consumer envelope; consume exact-integer witness `778`; and the structural no-source/no-rN invocation surface.
- `membrane_envelope_schema_control.k` — green substrate/schema control. It proves tagged fixed-width envelope/receipt evidence with kind `plain-int` and inline integer payloads is expressible in pure Koru. `bridge-ref` is reserved but not exercised.
- `membrane_scope_control.k` — green substrate control. It proves existing registration-derived dynamic dispatch exists, but remains wire/interpreter/session-bound and is not the membrane.
- `capabilities/execution-red/evaluator_chain_oracle.k` — already-green evaluator control oracle. It proves evaluation emits the exact decision rows this lane consumes: producer/consumer dispatch order, capability rows 0/1, binding provenance `p@11..12`, consumer field row 0, denotation `777`, zero failures in the legal tracer. The membrane oracle additionally measures the pre-receipt state: producer dispatches while consumer fails evaluation class 2 until the receipt arrives.

## Harness validation

No discriminating membrane stub was committed or used as validation evidence. A canned `aburo/membrane` module returning golden receipts would fabricate exactly the capability dispatch this oracle exists to measure. Because the substrate map above shows no real structured invocation path, harness validation of the dispatch assertions is impossible without pretending dispatch exists. The schema control and evaluator/scope controls are the honest validations available in this lane.

One harness plumbing limit was measured while building the schema control: an array literal containing a tor input parameter can be mis-emitted with the call argument label embedded (`[8]i64{ n: 777, ... }`, backend zig error). The committed oracle avoids that emitter trap by using capture-array mutation (`set0`) rather than weakening the oracle. This is an upstream Koru emitter limitation, not a membrane semantic input.

## Board measurements this lane

Measured 2026-12-02 in this session:

- `capabilities/bridge-seam-red`: **2/3 passed** — `membrane_scope_control.k` green, `membrane_envelope_schema_control.k` green, `membrane_envelope_oracle.k` red with `error[KORU002]: module not found: 'aburo/membrane'` at line 58. This is the intended precise red board.
- `capabilities/execution-red`: **39/39 passed** — the evaluator decision-record baseline, including outcome and multi-argument coverage, remains green.
- repository root suite: **1/1 passed** — structural itemizer conformance remains green.

## Remaining limits

- The oracle pins the happy path only. Dispatch refusal/error outcome representation is not invented.
- No machine check can yet prove an implementation did not secretly synthesize wire internally; the oracle makes reparse/session machinery structurally unnecessary and absent from the public membrane surface. Once substrate exists, a lower-level instrumentation/control should discriminate actual direct invocation from wire synthesis.
- The evaluator still uses opaque `i64` denotation tokens. For this plain-int-only vertical, inline payload `777` is also the token carried opaquely by evaluation; tagging is reapplied at the membrane boundary. A general tagged evaluator denotation schema is explicitly not implemented here.
- Dynamic registration means registration-derived dispatch of the probe capabilities, not a ruled final runtime registration API. SPEC §17 still places host-dispatch seam and durable bridge memory in the nucleus; exact registration API remains downstream.
