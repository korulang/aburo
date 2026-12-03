---
artifact: admission-projection-design
status: design-probe-ruled-recommendation
tree-at-baseline: f337ac15ec0598290b13ff1b599ca999115bdf86 (aburo lane based on main)
branch-at-design: admission-projection-design
substrate-tree: 3919b6608f58561b9f42972195a727e17a58f3ee (koru-membrane-substrate, branch membrane-substrate)
created: 2026-12-03
implementation: none
---

# Admission-context projection design — ST03 driver-owned streaming sink

## Verdict

**Rule a compiler-owned admission-context projection as the ST03 entry-point mechanism.** A pure-Koru driver tor registers itself as an admission tor through a compile-time-visible annotation, the compiler validates a structural state/delivery contract, and the compiler emits the native bridge: an invocation-local mutable context cell, a `DeliveryAdmissionFn` callback, the `DeliveryAdmissionSink` construction, and a generated streaming-invocation wrapper whose pure-Koru inputs and outputs are ordinary data. The substrate still sees only the existing synchronous fn-ptr ABI; user Koru never sees a first-class tor pointer and never constructs `*anyopaque` or `DeliveryAdmissionSink` directly.

This is the steelman form of the required name registration: the admission tor's canonical tor path is the registration key, and the compiler—not a runtime string lookup—resolves that path to the generated `*_event.handler` symbol. The generated wrapper is the only public face. It takes streaming invocation rows plus the admission state as input, invokes `std/runtime:invoke-ordinal-stream` internally, and returns the terminal receipt projection plus the final admission state. The admission tor itself is invoked synchronously by the substrate once per delivery while the producer frame is live.

The recommended surface uses the existing tor annotation grammar; no new lexer or pipeline syntax is required. The exact annotation spelling is a Lars-owned surface ruling, but the semantic requirement is fixed: one opt-in compiler annotation on the admission tor declaration. For implementation discussion this document uses `~[admission]` as the concrete candidate spelling because event declarations already carry annotations (`src/ast.zig` `EventDecl.annotations`) and unknown annotations are already representable. Nothing here proposes reviving the retired first-class event/deref mechanism.

## Measured evidence in this lane

- The host trampoline probe compiled and ran green with substrate `3919b6608f...`: `PASS ST03T-001 host-sink-forty-deliveries exact-activation-order` and `PASS ST03T-002 host-sink-payload-flow terminal-after-generation39` from `stream_trampoline_40_probe.k`. The fixture is `capabilities/effect-fixtures/stream_trampoline_40.kz`. It constructs `rt.DeliveryAdmissionSink`, owns a mutable `TrampolineContext`, validates dense ordinals/payloads, synchronously reenters ordinal dispatch for `consume-line` then `count-line`, and only then lets production continue. This proves the native same-stack mechanics, not the pure-driver architecture.
- Substrate oracle `430_077_runtime_stream_sink_reentrant_invoke` additionally proves nested ordinal dispatch context save/restore: nested consumer delivery context does not overwrite the producer context, and the producer can continue dense emission after the nested invocation.
- The pure `.k` construction probe `stream_sink_construction_gap.k` reaches generated-Zig type checking and fails exactly at the first sink field: `output_emitted.zig:... error: expected type '*anyopaque', found 'comptime_int'` for `.ctx = 0`. The `admit` half remains unmeasured behind that first refusal. The failure is evidence that pure `.k` has no spelling that mints either half of `DeliveryAdmissionSink`; it is not evidence that host Zig cannot do so.
- Koru has deliberately retired first-class event pointers: regression pin `210_145_reject_deferred_branch_decl` says the deferred/deref mechanism is retired and an event cannot travel as a runtime pointer; `src/parser.zig` rejects `| &<branch>` with that diagnostic. The admission projection must not reintroduce tor values as userland pointers.
- The registered-capability plane already contains the relevant precedent. `koru_std/runtime.kz` `~[comptime|transform]pub tor register` resolves tor names at compile time, emits per-event dispatch wrappers that call `<tor>_event.handler`, emits ordinal dispatchers, and exposes function pointers only as substrate-facing ABI values. Generated output in the host trampoline shows `main_module.consume_line_event.handler` lifted into `typed_dispatch_st03_trampoline_probe_consume_line` and then into `dispatch_ordinal_stream_st03_trampoline_probe`. That is compiler-owned native adaptation of pure-Koru tors; it is not userland first-class function evaluation.
- Current Aburo driver state is recursive and value-shaped: `src/driver.k:290-331` threads immutable `[32]` delivery rows and `[64]` invocation/receipt rows through `driver-loop`; delivery admission happens only after `aburo/membrane:invoke` returns, at `src/driver.k:309-325`. `src/evaluator.k:946-967` already provides stream-cursor evaluation: per-window continuity, keybase from max prior key + 1, and returned `streamwatermark`/`nextgeneration`.

## Why the ruled shape is compiler-owned projection

### 1. Reentrant pure Koru is meaningful, but only under a narrower contract

A pure `.k` tor body lowers to ordinary generated Zig functions with explicit input records and return values. The handler itself does not need a captured continuation object. Therefore “reentrant pure Koru” can mean something real: the admission tor is authored in pure Koru, carries all admission state explicitly, and is safe for repeated same-stack invocation because it has no hidden mutable global state and no userland pointer capture.

That alone is insufficient. The substrate ABI requires a callback that mutates a context cell through `ctx: *anyopaque` and returns only structural error. Pure Koru's correct state discipline is the opposite: state goes in as a value and the next state comes out as a value. The honest bridge is therefore a compiler-generated adapter:

1. copy substrate `EffectDelivery` fields into the admission tor's delivery input;
2. copy the projection context fields into the admission tor's state input;
3. call the pure-Koru admission handler synchronously;
4. write the returned state fields back into the projection context;
5. return transport success, or a structural error before/after the call if the projection contract is violated.

The mutable cell is not driver semantics. It is the compiler-owned projection of an invocation-scoped value stream. The pure tor remains the owner of admission decisions.

Reentrancy safety must be explicit, not assumed from the word “pure”:

- the projection context is invocation-local and single-owner;
- the generated context carries an `active` boolean; a nested callback against the same context raises `error.AdmissionProjectionReentered`;
- nested handler invocations use ordinary non-streaming ordinal dispatch, which already clears the outer sink in generated `dispatch_ordinal_<scope>` and restores the prior delivery context;
- threads remain outside the architecture. If Koru later admits threaded execution, projection context ownership must become a compiler-checked thread-local/custody property rather than a comment.

### 2. The registered-capability plane is precedent, not the sufficient mechanism

The precedent is important: Koru already lifts declaratively named pure tors across native ABI boundaries. `runtime:register` resolves tor spellings in a source block, emits typed/untyped dispatch adapters, and exposes those adapters as function pointers in scope descriptors. That is exactly the class of compiler job needed here.

The existing registered-capability plane is not sufficient as-is:

- it exposes capabilities for external invocation, while the admission tor is driver-internal orchestration and must not become a public capability merely to obtain a function pointer;
- typed input adaptation currently supports the narrow ordinal row plane, not the driver's complete evidence/state record;
- typed result packing is narrow terminal/outcome evidence, not a full next-state record;
- registered dispatch is stateless across calls, while admission projection is explicitly a value-state fold across one producer invocation.

Therefore the answer is not “put `admit-stream` in a scope and call it through ordinal dispatch.” The answer is to reuse the compile-time lifting discipline in a narrower internal projection.

### 3. Control inversion is the wrong ownership inversion

Synchronous admission already means the admission logic runs as part of the producer emission call stack. That is necessary. The rejected inversion is different: making the streaming invocation substrate or host trampoline responsible for deciding the driver's next continuation. That moves evaluator ordering, generation keys, handler selection, and receipt feedback into the transport host. It is the shadow driver/evaluator shape already rejected by `streaming-transport-design.md` and `signals/host-trampoline-boundary.signal`.

The correct control boundary is narrow: the producer and substrate control only when a delivery exists; the driver-owned admission tor controls what that delivery means and which handler invocations must complete before the emission returns.

## Rejection evidence

### Rejected: host-held bounded queue drained later

This is closed batch under another name. If the sink merely appends to a queue and the driver drains it after `invoke-ordinal-stream` returns, no handler runs while the producer is live, memory still grows with stream length, cancellation remains impossible, and unbounded production still never yields. It violates the per-emission invariant ruled in `streaming-transport-design.md`. A queue is not an admission context; it is deferred batch evidence.

### Rejected: host trampoline as final ST03 architecture

The measured host trampoline is valuable evidence and must remain a fixture, but it cannot be the architecture. It hard-codes the canonical consume/count chain in Zig, owns dataflow and activation ordering in Zig, and does not evaluate Aburo source, evaluator windows, generation keys, receipt feedback, or failure evidence. Moving those into `.kz` would reimplement the evaluator/driver at the membrane seam. Keeping them out means the fixture is not the driver. Both forms fail the ST03 ownership contract.

### Rejected: direct pure-`.k` sink construction

Measured compile red: `stream_sink_construction_gap.k` cannot even mint `ctx: *anyopaque`; emitted Zig rejects `.ctx = 0` with `expected type '*anyopaque', found 'comptime_int'`. Even if a null/opaque integer spelling existed, the `admit` field requires a native function pointer and Koru has deliberately retired runtime event pointers. Direct construction would either require reviving that repudiated mechanism or adding raw pointer construction to user pure Koru. Neither is minimal or honest.

### Rejected: runtime lookup of admission tor by string alone

A runtime string registry would make admission resolution dynamic, hide the compile-time type contract, and invite spelling/name drift. Worse, generic runtime registration cannot type arbitrary per-driver state shapes through the existing narrow typed-row ABI. The registration key may be a tor path, but resolution and wrapper generation must happen during compilation.

### Rejected: generic first-class tor references

The substrate problem does not require userland function values. It requires exactly one compiler-known entry point per admission projection. First-class tor references would contradict the 2026-07-15 deferred/deref repudiation and would be a much larger semantic commission than ST03 needs.

### Rejected: substrate-owned evaluator/driver continuation

The substrate must not know generation keys, evaluator windows, Aburo schedule nodes, or receipt correlation. Its contract ends at validated delivery identity/order and synchronous callback/error propagation. Anything more is not membrane thinness.

## Ruled projection contract

### Admission tor shape

An admission projection tor is an ordinary pure `.k` tor declaration carrying the compiler opt-in annotation (candidate spelling `~[admission]`). Its input shape must contain exactly these delivery fields, each with the substrate-fixed type:

```text
effect: i64
ordinal: i64
kind: i64
plainint: i64
```

Every other input field is admission state. The output shape must contain exactly the same state field names with identical types; it must not contain the four delivery fields. Field order is irrelevant. The compiler refuses the annotation if this structural contract is not met.

This flat-field contract is deliberate: it uses the row/parallel-array style Aburo already compiles today and does not depend on unmeasured nested-record input syntax. Immutable inputs such as `source`, `scope`, `captext`, capability vocabulary tables, producer node, and contract rows are state fields even though the admission tor is expected to return them unchanged. Mutable stream state—watermark, next generation, prior activation rows, receipt context, invocation/receipt evidence, and failure rows—travels by the same mechanism. Later optimization may classify unchanged fields, but correctness does not depend on proving that.

The admission tor returns no terminal union and no substrate error vocabulary. Domain refusal is explicit evidence inside state, exactly as the driver already represents driver/evaluator failure classes. Structural projection failures are compiler/substrate errors, not Aburo domain outcomes.

### Generated native projection

For every valid admission tor, the compiler emits a per-tor projection namespace mechanically derived from the canonical tor path. Conceptually, for `admit-stream`:

```zig
const AdmitStreamAdmissionProjection = struct {
    const Context = struct {
        active: bool = false,
        // one field per admission state input, exactly typed as the tor Input fields
    };

    fn admit(ctx_ptr: *anyopaque, delivery: rt.EffectDelivery) anyerror!void {
        const ctx = @as(*Context, @ptrCast(@alignCast(ctx_ptr)));
        if (ctx.active) return error.AdmissionProjectionReentered;
        ctx.active = true;
        defer ctx.active = false;

        const next = main_module.admit_stream_event.handler(.{
            // state fields copied from ctx
            .effect = delivery.effect,
            .ordinal = delivery.ordinal,
            .kind = delivery.kind,
            .plainint = delivery.plainint,
        });
        // state fields copied back from next
    }
};
```

The generated context is local to the generated streaming wrapper invocation. It is never global, never thread-shared, and never retained after the wrapper returns.

### Generated streaming wrapper shape

The compiler also emits a callable wrapper tor in the admission tor's module, with a mechanically derived collision-checked name. For implementation mechanics this document uses `<admission-tor>-stream` as the candidate derived spelling; Lars owns the final spelling. Its input shape is:

```text
scope: string
capability: i64
argcount: i64
fieldrows: [8]i64
kinds: [8]i64
plainints: [8]i64
<all admission state fields, with a shared `scope` field represented once>
```

Its output shape is:

```text
kind: i64
plainint: i64
outcome: i64
<all admission state fields>
```

The fixed wrapper names are reserved projection surface. A state field named `scope` is permitted only when it has type `string` and denotes the same registered scope; the wrapper passes that one value both to scope resolution and to the admission tor. Any other state-field collision with `capability`, `argcount`, `fieldrows`, `kinds`, `plainints`, `kind`, `plainint`, or `outcome` is a compile error. This is the cost of the deliberately flat first-lane contract; it avoids depending on unmeasured nested-record input syntax.

The generated host implementation:

1. resolves `scope` through `std/runtime:get-scope` and refuses `not-found`/missing streaming dispatcher loudly;
2. initializes a local projection `Context` from the state inputs;
3. constructs `DeliveryAdmissionSink{ .ctx = &ctx, .admit = projection.admit }` inside compiler-emitted Zig;
4. calls `std/runtime:invoke-ordinal-stream` with the fixed rows and the sink;
5. returns terminal `kind/plainint/outcome` plus final state fields.

This means pure `.k` never names or stores the sink. It also means the driver can remain data-shaped: initial state goes in, final state comes out, and only the compiler-owned bridge observes the native mutation needed by the synchronous ABI.

## Aburo ownership contract after the projection lands

### Compiler/substrate owns

- validating the admission tor's structural contract at compile time;
- resolving the canonical admission tor path to exactly one generated handler symbol;
- emitting the context cell, callback adapter, sink construction, reentrancy guard, and streaming wrapper;
- retaining the admission tor and wrapper through dead strip;
- surfacing compile errors for unsupported field types, shape mismatch, duplicate wrapper name, or missing streaming dispatcher support;
- substrate delivery validation, dense ordinal minting, sink save/restore, and synchronous error propagation, all already owned by the substrate streaming lanes.

The substrate does not own evaluator logic, generation minting, stream topology, scheduling, cancellation semantics, or Aburo failure classes.

### Driver owns

- the admission tor body in pure `.k`;
- validating producer-node correlation and delivery ordinal continuity as seam defense;
- calling `aburo/evaluator:evaluate-stream` with one-delivery windows and the current receipt/prior-activation context;
- executing all due handler invocations in evaluator order through `aburo/membrane:invoke` before returning from the admission tor;
- recording invocation and receipt evidence under `(static node, generation)`;
- advancing the stream watermark and generation base exactly once per admitted delivery;
- encoding driver/evaluator failure in explicit state fields rather than relying on panic;
- refusing nested-effect/multi-arm/interleaving topology loudly until ruled.

### Evaluator owns

- decision-only resolution, unchanged;
- stream-window ordinal continuity and stable keybase;
- no invocation, no sink, no substrate type, and no mutation.

### Membrane owns

- thin translation for ordinary handler invocation, unchanged;
- no admission policy and no evaluator knowledge;
- the generated projection may use `invoke-ordinal-stream` internally, but the Aburo membrane does not reinterpret or reorder deliveries.

## ST03 admission tor algorithm shape

The implementation lane should factor the driver so the admission tor is small enough to inspect. For one delivery:

1. validate `kind == 1` and supported effect identity as transport seam defense;
2. validate `ordinal == streamwatermark` before calling evaluation;
3. construct a one-row delivery window whose node is the producer static node held in state;
4. call `evaluate-stream` with current receipts, prior activations, watermark, and generation-key evidence;
5. if evaluation reports failure, write failure state and return unchanged watermark/cursor;
6. select and invoke every due row in evaluator order through the existing membrane until the generation's handler chain is complete;
7. after each handler receipt, append invocation/receipt evidence, update receipt context, and re-evaluate exactly as the closed-batch loop does;
8. retire generation-local activation rows when the generation is complete according to the ST02/ST04 evidence contract;
9. write back advanced watermark, next generation, updated receipt context/evidence, and failure rows.

The producer terminal receipt is not admitted by this tor. When the generated streaming wrapper returns, the outer driver records the producer invocation receipt and reenters the ordinary driver loop. That preserves the sole-closure rule: terminal outcome evidence routes only after the terminal receipt exists.

For the first ST03 vertical, nested handler `deliverycount != 0` is unsupported topology evidence. The handler invocation uses ordinary `membrane:invoke`; generated non-streaming ordinal dispatch already clears the outer sink, so nested emissions do not accidentally enter the producer's admission context.

## Exact substrate/compiler changes needed

No further ABI widening is required for the first projection: `DeliveryAdmissionSink`, `StreamingOrdinalDispatchFn`, and `invoke-ordinal-stream` already exist in substrate `3919b6608f...`. The missing work is compiler projection plus stdlib/compiler wiring.

### Compiler source changes

1. **`src/ast.zig`** — no new grammar node is strictly required if the existing annotation mechanism is used. Add only helper metadata if useful: for example `EventDecl.isAdmissionProjection()` delegating to `hasAnnotation("admission")`. Do not add first-class event reference AST.
2. **`src/parser.zig` / `src/annotation_parser.zig`** — no spelling change for the candidate annotation. Add tests proving `~[admission]` is preserved on event declarations. If Lars chooses a parameterized spelling instead, parser work becomes explicit and must be separately ruled; do not silently implement it here.
3. **new `src/admission_projection.zig`** — compiler pass owning validation and generation planning:
   - scan all modules for event declarations carrying the admission annotation;
   - require exactly one implementation and require it be pure `.k`/runtime-emittable, not a host-only `.kz` proc;
   - validate the four delivery fields and exact state-input/output correspondence;
   - validate supported projected field types for the first lane: `string`, integer scalars, fixed integer arrays, and nested flat records only if already representable in emitted Input/Output today;
   - derive collision-checked projection/wrapper names;
   - record an `AdmissionProjectionPlan` consumed by emission.
4. **`src/compiler_coordinator.zig` / `src/compiler_passes/` wiring** — run the admission projection pass after canonicalization/type information is available and before dead strip/emission. Errors must be compiler diagnostics naming the tor and offending field, not emitted-Zig failures.
5. **`src/dead_strip.zig`** — treat annotated admission tors and generated wrapper dependencies as retained, analogous to registered tors in `runtime:register`.
6. **`src/visitor_emitter.zig`** — emit the projection context/callback and synthetic wrapper event struct/host implementation beside the module that owns the admission tor. Reuse the existing module-path/mangling rules used for registered dispatch. The emitted callback must call the pure handler directly (`<module>.<admission>_event.handler`) rather than looking it up by string at runtime.
7. **`src/type_registry.zig` / `src/type_inference.zig`** — only as needed for exact structural type equality of state input/output fields. Do not widen the type system to first-class functions. If current type metadata is insufficient for fixed array equality, implement that narrow comparison rather than weakening validation.
8. **`src/purity_checker.zig`** — do not misuse the existing purity bit as proof of ABI reentrancy. Either add a narrow reentrancy validation in `admission_projection.zig` or a clearly named analysis there: admission tor may invoke membrane/evaluator tors, but must not capture mutable global state, perform direct host pointer operations, or invoke streaming admission recursively. Reuse purity call-graph walking where useful; do not claim mathematical purity that membrane invocation does not have.
9. **`src/main.zig`** — wire the pass into the compile pipeline and diagnostics. No command-line surface is needed.

### Stdlib/runtime changes

10. **`koru_std/runtime.scopeverbs.kz`** — no change to `invoke-ordinal-stream` semantics. Optionally extract its row validation/terminal projection into a host helper only if generated wrappers cannot reuse the existing tor cleanly; do not create a second receipt encoding.
11. **`koru_std/runtime.kz`** — if implementation chooses the existing compile-time transform pattern rather than native compiler pass emission, place the code generation helper here beside `register`. The ownership requirement is unchanged: it must resolve tor declarations at compile time and emit per-tor strongly typed projection code. Do not implement a runtime string dynamic registry.
12. **`koru_std/interpreter.contracts.kz`** — no ABI change. The comments already state that sink context is caller/driver-owned. If desired, clarify that compiler-generated projections are valid owners; do not alter `DeliveryAdmissionFn` or `DeliveryAdmissionSink`.

### Aburo changes after substrate support exists

13. **`src/driver.k`** — factor admission out of `driver-loop`: add the annotated admission tor and replace the producer's closed-batch invocation path with the generated streaming wrapper for effect-producing producers. Keep closed-batch `membrane:invoke` as a control surface for non-streaming invocations and regression controls.
14. **`src/membrane.k`** — likely no change. If a helper is needed, it may only expose scope/dispatcher resolution or terminal receipt packing unchanged; it must not own admission logic.
15. **probe fixtures** — keep `stream_trampoline_40.kz` as a substrate seam control. Do not migrate evaluator logic into it.

## Red-first oracle sequence for implementation lanes

The sequence is ordered so the first red names exactly one missing seam. Existing probes stay as evidence and controls.

1. **`admission_annotation_contract_oracle.k` — compile red: annotation inert.** Declare a candidate annotated admission tor with valid flat state/delivery shape and invoke the derived wrapper. Today red because no wrapper exists. Negative cases must reject missing delivery fields, extra output fields, type mismatch, and duplicate generated wrapper names at compile time.
2. **`admission_projection_shape_oracle.k` — compile/emission red: no generated context/callback.** Inspect behavior through execution, not generated text: one emission must produce exactly one admission invocation with state threaded in/out. This proves the compiler resolved a pure tor into a native callback without userland sink construction.
3. **`admission_projection_reentrancy_oracle.k` — negative structural oracle.** Force a nested callback against the same projection context (or simulate the only expressible nested streaming shape) and require loud `AdmissionProjectionReentered`/compile refusal, never silent state corruption.
4. **`admission_stream_two_delivery_oracle.k` — driver-state red.** A minimal pure-driver admission tor receives two deliveries in one streaming invocation. Assert first state cannot be re-read as initial state on delivery two, ordinals advance 0→1, and terminal state returns exactly once. This isolates projection state folding from Aburo evaluator complexity.
5. **`streaming_transport_40_oracle.k` — end-to-end ST03 red.** Use the real driver/evaluator and 40 deliveries. Assert every generation's consume/count activations complete before the next producer emission, terminal finish occurs after generation 39, no class 6 capacity failure, no batch fallback, and producer terminal closure happens exactly once. The existing host trampoline oracle remains a control; it must not be the evidence that this oracle is green.
6. **`streaming_transport_receipt_correlation_oracle.k` — receipt feedback red.** Make generation `n` depend on a receipt produced in generation `n-1`. Assert evaluator-order invocation, correct `(node, generation)` receipt keys, and no cross-generation key reminting. This pins that the callback executes driver logic rather than a static host chain.
7. **`streaming_unsupported_topology_oracle.k` — loud boundary.** Handler emission or multi-arm/interleaving topology inside streaming admission produces explicit failure evidence and does not recursively enter the same projection.
8. **`streaming_empty_done_oracle.k` — zero-delivery control.** Wrapper returns terminal state unchanged except producer invocation evidence, done routes once, and no admission callback fires.
9. **`streaming_partial_failed_oracle.k` — partial prefix control.** A valid admitted prefix remains complete when the producer terminal is failure; no rollback or retroactive erasure.
10. **ST04 scale oracle — only after ST03 correctness.** Hundreds/thousands of deliveries must use rolling/count/fingerprint evidence rather than fixed full-history arrays. This oracle must not be used to justify enlarging `[64]` as a streaming claim.

## Implementation order

1. Implement the compiler projection pass and narrow shape validation, with compile-negative tests first.
2. Implement emission of context/callback/wrapper for one minimal fixture and prove two-delivery state folding.
3. Only then migrate Aburo `src/driver.k` to an annotated admission tor, starting with the canonical single-producer vertical.
4. Keep the host trampoline as a substrate control and compile it in the same oracle run to prevent regressing the underlying ABI while changing compiler projection.
5. Do not start ST04 compaction by widening arrays. ST03 may retain current fixed evidence widths only as explicitly bounded tracer evidence; the streaming claim remains red until compaction lands.

## Final ruling

Build the compiler-owned admission projection. It is the smallest architecture that preserves three facts simultaneously: the substrate remains a synchronous fn-ptr membrane, pure Koru remains the owner of driver admission decisions, and user Koru does not revive first-class event pointers or raw opaque construction. The host trampoline proves the native mechanism; the pure `.k` sink-construction failure proves the missing surface; the retired deref mechanism rules out the easy wrong answer. ST03 should stay red until the generated projection can fold real driver-owned state through the sink and the real evaluator/driver passes the 40-delivery oracle without moving evaluation into host Zig.
