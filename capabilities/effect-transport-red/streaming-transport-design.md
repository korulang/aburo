---
artifact: streaming-transport-design
status: design-probe-ruled-recommendation
tree-at-baseline: a48c29ce74594389d82a8a6caa2bfda9d6525885 (aburo main)
branch-at-design: streaming-transport-design
substrate-tree: 3a1df3b300582d4323813a38ae9c7787bbd02a62 (koru-membrane-substrate)
created: 2026-12-03
implementation: none
---

# Streaming effect transport design — unbounded/incremental admission

## Verdict

**Rule the post-sample architecture as synchronous in-invocation incremental
admission through an invocation-scoped delivery sink.** The minimally required
substrate primitive is not producer suspension and not a custodied pull cursor:
it is a validated delivery-admission callback, carried in the same
invocation-local delivery context that today owns the fixed batch, invoked
synchronously before the producer's effect-emission call returns.

This preserves the existing synchronous fn-ptr dispatch world. No thread,
scheduler, coroutine, continuation frame, or concurrent ownership semantics is
invented. The producer is "suspended" only in the ordinary synchronous-call
sense: its native frame is already on the stack while the emission callback
runs. That is enough for the canonical yield-only Aburo effect protocol,
because the handler does not resume the producer with a value; it only must
finish before production continues.

The smallest honest primitive shape is an ABI-level sink pair beside ordinal
dispatch, conceptually:

```zig
pub const DeliveryAdmissionFn = *const fn(
    ctx: *anyopaque,
    delivery: EffectDelivery,
) anyerror!void;

pub const DeliveryAdmissionSink = struct {
    ctx: *anyopaque,
    admit: DeliveryAdmissionFn,
};
```

The generated effect collector validates the effect identity and payload shape,
mints the dense invocation-local ordinal, then calls the sink before returning
to the producer. In streaming mode there is no fixed `[32]EffectDelivery`
batch to fill. The closed-batch API remains useful as an explicit evaluator
control surface, but it is not the streaming path and must not be treated as a
fallback streaming surface.

This is a substrate change plus an Aburo evaluator/driver migration, not a
one-line widening. The substrate sink removes the hard emission width. It does
not by itself make Aburo a streaming runtime: the evaluator and driver must
also stop requiring cumulative per-generation evidence rows for generations
whose handler chains have already completed. Lane decomposition below is
therefore part of the ruling, not implementation detail.

## Measured baseline

The baseline is the closed-batch vertical described in
`capabilities/effect-transport-red/effect-transport-design.md` and the L00
measurements in `capabilities/aoc-day1-native/README.md`:

- substrate ordinal dispatch is synchronous:
  `OrdinalDispatchFn = *const fn(usize, []const TypedInputRow, *DispatchResult) anyerror!void`
  (`koru_std/interpreter.contracts.kz:25-26` in the measured substrate);
- the substrate batch is fixed at 32 rows
  (`interpreter.contracts.kz:32-66`), is invocation-local, and is copied beside
  the terminal `DispatchResult` once (`runtime.kz:285-315`);
- emission overflow is a substrate panic before driver admission; measured at
  33 deliveries in one invocation with exit 134 (`aoc-day1-native/README.md`
  boundary measurements);
- `invoke-ordinal` projects exactly the fixed `[32]i64` delivery arrays and
  panics over 32 (`runtime.scopeverbs.kz:49-64`, `:88-103`);
- the Aburo driver admits a closed batch only after `membrane:invoke` returns
  (`src/driver.k`, especially the `invoke`/`admit-batch` chain in
  `driver-loop`), and cumulative admission over 32 is driver failure class 6;
- the evaluator scans delivery rows in input order, mints dense generation keys,
  expands the canonical single-producer arm in-place, and loud-fails
  unsupported ordering topologies (`src/evaluator.k:613-690`); and
- the canonical two-handler sample needs 44 invocation/receipt rows for only 21
  deliveries, so delivery width is not the only scale wall.

The baseline design was right for the sample tracer and wrong as a permanent
architecture. Its own open consequence is the subject of this document: batch
admission runs handler chains only after producer termination, so an unbounded
producer can never become visible incrementally.

## 1. Can admission become incremental inside one live invocation?

Yes — but only through reentrant synchronous admission, not through pulling
from outside.

The apparent contradiction in the earlier design is resolved by separating two
meanings of suspension:

1. **Producer-frame suspension/resumption as a substrate object** — a coroutine
   or continuation that can be stopped, stored, and resumed later. This does
   not exist in the ordinal dispatch plane and remains a compiler-scale
   substrate.
2. **Ordinary synchronous reentrancy** — the producer calls `line(value)`, the
   generated emission callback calls admission/handler dispatch, and control
   returns through the same stack. The producer frame never needs to be
   captured as data because it never leaves the native stack.

The second shape is already the semantic shape Koru documents for direct
effects: handlers complete before production continues. It is also compatible
with a synchronous fn-ptr dispatcher. The missing substrate is narrower than a
coroutine: an invocation-scoped admission sink and a way for the runtime driver
to be that sink.

### Minimal substrate requirements

The streaming substrate lane owns exactly these additions:

- an admission-sink type and invocation-local sink slot beside the existing
  delivery context;
- save/restore nesting discipline identical in kind to the current batch
  context, because handler invocation can itself enter the membrane while the
  producer invocation is live;
- validation before admission: foreign effect identities and unsupported
  payload shapes remain loud contract violations before the sink is called;
- dense invocation-local ordinal minting before admission; ordinal order is
  emission order by construction;
- an explicit streaming projection of ordinal invocation that requires a sink
  rather than silently truncating deliveries into the old batch; and
- a trampoline path by which the sink can enter the driver/membrane admission
  code. The trampoline is part of the primitive, not a detail: if pure `.k`
  cannot pass or export the needed function entry, the substrate lane must
  measure that refusal and provide the smallest honest entry-point mechanism
  rather than inventing a shadow evaluator in Zig.

The first streaming slice keeps the yield-only restriction. The sink carries no
user value back into the producer. Its error/result channel is only transport
structural failure until cancellation/backpressure semantics are separately
ruled.

### The hard part is driver context, not producer suspension

A raw function pointer is not sufficient by itself. The current driver is a
recursive pure-Koru orchestration function whose state is passed as immutable
evidence values; there is no addressable driver continuation object for a sink
to mutate while the outer invocation is paused on the native stack. The sink's
`ctx` must therefore denote an explicit reentrant admission context owned by
the driver/runtime, not a captured local of one `driver-loop` activation. That
context carries the stream watermark, receipt/evidence state, and stop/failure
evidence across nested admissions.

This is the real substrate-facing fork to measure. If pure `.k` can represent
and pass that context to the streaming invocation surface, the driver remains
pure Koru. If it cannot, the smallest honest substrate/compiler work is the
entry-point/context projection that makes it representable. Building a shadow
driver or evaluator in the `.kz` oracle fixture would be a fallback and is
rejected.

### What must change on the Aburo side

The current evaluator is a whole-evidence-record function: it scans all
delivery rows, mints keys dense from zero in that input record, expands all
instances, and the driver re-evaluates after every receipt. That shape cannot
be fed one delivery at a time unchanged, or every new one-row window would
remint generation zero and reactivate old work.

Incremental admission therefore requires an evaluator/driver-owned stream
cursor:

- the next generation key for a logical producer stream is stable across
  admissions;
- each delivery is admitted exactly once;
- activation rows for completed generations need not be re-presented as input
  in order to preserve their keys;
- terminal outcome work still keys `(producer node, -1)`; and
- activationless static receipts remain available where later work depends on
  them.

This is not a concurrency semantic. It is compaction of already-completed
sequential evidence. The ordering model remains the ruled canonical
single-producer vertical: one generation's handler chain completes before the
next generation begins. Multi-arm/interleaving topologies remain loud failures
until separately ruled.

## 2. Does incremental admission weaken closed-batch terminal closure?

No. Done honestly, it strengthens the ordering evidence while preserving the
same closure authority.

The closure rule does not change:

```text
the producer invocation's terminal outcome receipt is the only stream-closure evidence
```

In particular, none of these is closure evidence:

- delivery count;
- a dense ordinal prefix;
- sink completion for the latest delivery;
- elapsed time;
- handler completion count; or
- a page/window boundary.

Incremental admission gives a per-emission ordering invariant:

```text
for every emission ordinal n:
  admission and the complete activation chain for delivery n finish
  before the producer emission call for n returns
```

Because the producer cannot reach its terminal return until every prior
emission call has returned, induction over emission order gives:

```text
every pre-terminal delivery activation completes before the terminal receipt exists
```

That is stronger than closed-batch admission, which only proves the weaker
statement after the fact: the batch was ordered before the terminal in one
envelope, then handlers were run after termination. The terminal-after-
activations oracle shape survives unchanged, but the evidence becomes
causally exact rather than reconstruction from a closed batch.

Per-window closure can also be stated without weakening: within one live
invocation, window `W` is closed exactly when the final emission callback in
`W` returns; the stream itself remains open until the terminal receipt. Window
completion is scheduling evidence only. It never routes `done`.

Partial-failure semantics become more visible, not less honest. If line 1 is
valid, line 1's activation completes, line 2 is malformed, and the host then
terminates `failed`, line 1 is not rolled back. That matches the file-lines
spike's warning that terminal failure does not erase already admitted
deliveries. Under incremental admission those deliveries are not merely
present in a batch; their effects have already run. Any future cancellation or
compensation semantics must be ruled explicitly rather than pretending failure
retroactively retracts them.

Live cancellation is the real open semantic. Since initial effect branches are
yield-only, the first streaming lane does not need a user-value resume channel.
But SPEC §8.2 also says long-running/effectively unbounded producers require
interruption, cancellation, and budgets. A void/structural-only sink removes
the width wall; it does **not** discharge that budget obligation. Before Aburo
claims general unbounded-stream compliance rather than scalable ordered
streaming, a separate control-plane lane must rule how driver/evaluator failure
or budget expiry is communicated back into a live producer. That is transport
control metadata, not a bidirectional effect payload, and must not be smuggled
into the yield-only payload shape.

## 3. Windowed/paged admission as the conservative alternative

Windowed admission is coherent only if it is admitted as a different producer
contract, not if it is hidden underneath the existing single producer
invocation.

The honest paged shape is:

```text
first-or-continuation-invocation(cursor?) ->
  zero or more deliveries bounded by page width
  | more nextcursor      -- invocation complete, stream explicitly not closed
  | done total-or-result -- stream closure
  | failed failure       -- stream closure through failure
```

with these contract obligations:

- the continuation cursor is opaque to Aburo user code;
- logical delivery ordinals are continuous across pages, or the runtime carries
  an equivalent global ordinal base;
- the driver invokes the continuation only after every activation for the
  preceding page has completed;
- exactly one final `done` or `failed` closes the stream;
- `more` never routes the terminal outcome arm;
- cursors are single-use and invalidated after use or terminal closure; and
- delivery evidence from completed pages can be compacted only after generation
  keys and activation completion are stably represented.

This preserves terminal-after-activations per page: a page terminal receipt is
admitted only after that page's batch exists, and the continuation is not
invoked until the page's activations finish. But it requires new logical-stream
machinery because one static Aburo producer node now corresponds to many
runtime invocations. The current evaluator models the producer as at most one
activationless `(node, -1)` instance; repeated chunk invocations need chunk
instance identity or the driver will collide/drop correlation. That is already
a semantic migration almost as large as incremental admission.

It also requires cross-invocation producer state. There are only two honest
homes for the cursor:

1. **Plain serializable cursor** — for example a byte/line offset into an
   immutable, re-openable file. This avoids custody only for seekable,
   immutable, replayable sources and makes re-read/change/race semantics part
   of the contract. It is not general for sockets, live events, processes, or
   non-replayable resources.
2. **Custodied resource cursor** — an open file, socket, iterator, or stream
   handle owned across invocations. This is exactly the custody/bridge-reference
   plane the first transport lane deliberately excluded.

Therefore windowing is not the smallest general answer. It is a reasonable
future resource-specific API for seekable inputs, and it may be the only honest
shape where a capability is naturally pull-based. As a transparent transport
for the existing push/effect protocol it either hides state in the driver,
invents multi-invocation producer semantics, or depends on custody that is not
ruled.

## Rejection reasoning

### Rejected: larger or dynamically allocated closed batch

This removes the numeral 32 but not the architectural wall. Memory still grows
with stream length, handlers still run only after termination, live cancellation
is still impossible, and an effectively unbounded producer still never yields
control. It is a bigger sample tracer, not streaming transport.

### Rejected: pull cursor drained after invocation return

A cursor pulled only after the producer returns cannot relieve memory or admit
handlers while the producer is live. If all deliveries are buffered until
return, the hard width merely moves into memory growth. If emission blocks when
the cursor is full, someone must concurrently drain it; under the synchronous
single-threaded substrate that someone does not exist. Making the producer
resumable so the driver can pull and resume is precisely the suspension
substrate already ruled out as non-minimal.

A pull cursor is not useless in general; it is just an answer to a different
question — pull-based resource APIs — and normally carries custody/lifetime
obligations.

### Rejected: transparent chunked multi-invocation production beneath the same source spelling

This either hides repeated producer invocations from evaluation or changes the
meaning of one static producer node without a language ruling. It also needs
continuation state across invocations. It is not smaller than reentrant
admission once stream identity, ordinal continuity, terminal classification,
cursor invalidation, and generation-key stability are counted.

### Rejected: true inline consumer lowering as the membrane transport

Inline lowering is Koru's direct compile-time effect shape and explains why the
synchronous ordering is semantically right. It is not a dynamic bridge transport:
the registered host producer does not know the Aburo handler chain, and the
membrane must remain a thin capability boundary rather than compiling or
interpreting Aburo execution itself. The correct lesson to import is ordering,
not implementation shape.

### Rejected: concurrency as an accidental side effect

A worker thread, queue, or async runtime could drain a buffer while the producer
continues, but it would invent the exact concurrency/interleaving semantics the
evaluator has deliberately not ruled. It would also make capture/store mutation
ordering under generations underdetermined. Nothing in this recommendation
requires or permits that.

## Exact ownership shape of the recommended architecture

### Substrate owns

- effect identity validation and dense invocation-local ordinal minting;
- payload-shape validation for the narrow plain-int plane until the value model
  widens;
- invocation-scoped sink installation, nesting save/restore, and structural
  error propagation;
- a streaming invocation projection that requires the sink; and
- no scheduling, generation keys, item semantics, or Aburo contract knowledge.

### Membrane owns

- translating substrate delivery records into the driver's admission envelope;
- preserving producer invocation correlation by construction;
- no reordering, repair, synthesis, dropping, or interpretation; and
- no knowledge of evaluator generations beyond the correlation evidence the
  driver explicitly owns.

### Driver owns

- the admission sink trampoline and reentrant orchestration;
- stream admission watermarks and stable generation-key bases;
- invoking the membrane for handler instances while the producer invocation is
  live;
- receipt correlation under composite `(static node, generation)` keys;
- retirement/compaction of generation-local evidence after the generation's
  handler chain completes, subject to evaluator dependency evidence;
- rolling/fingerprinted scale evidence where full invocation history is no
  longer retained; and
- loud refusal of reentrant/topology shapes outside the ruled canonical
  vertical.

### Evaluator owns

- matching `(producer static node, effect identity)` exactly as today;
- generation minting under a stable logical-stream cursor rather than dense
  from every newly presented window;
- single-generation instance expansion in delivery order;
- generation-keyed binding/receipt lookup while the generation is live;
- terminal routing only on terminal receipt evidence;
- failure evidence keyed by generation; and
- continued loud refusal of multi-arm/interleaving topologies whose ordering is
  not ruled.

### Contract-validation seam owns

- abstract effect identity mapping;
- whether a capability's protocol is push-effect, paged-pull, or something
  else; and
- eventually the control-plane vocabulary for cancellation/budgets.

## Exact lane decomposition

No implementation is included here. This is the dependency order for later
red-first lanes.

### ST00 — substrate sink mechanics lane

Objective: prove that a registered `.kz` producer can emit more than 32 plain-int
deliveries in one synchronous invocation when a sink is installed, with dense
ordinals and no batch capacity panic.

Owns: substrate ABI/type addition, collector admission path, narrow streaming
projection, ABI versioning for mounted scopes, and substrate regression pins.

Does not own: Aburo evaluator shape, handler dispatch, cancellation, payload
families beyond plain-int.

### ST01 — substrate reentrant invocation lane

Objective: prove that the admission sink can synchronously invoke an ordinary
registered consumer capability through ordinal dispatch before returning to the
producer, and that nested invocation contexts restore correctly.

This lane is the mechanical fulcrum. If same-stack reentry into ordinal
dispatch is impossible or corrupts delivery context, the architecture stops
here and the failure is measured. Existing save/restore structure predicts it
is possible, but that is not a substitute for the oracle.

### ST02 — evaluator incremental-activation lane

Objective: replace whole-batch rederivation with a stream-cursor admission
model for the canonical single-producer vertical.

Owns: stable generation-key base/watermark, exactly-once delivery admission,
single-generation activation expansion, generation-keyed environment lifetime,
terminal-after-completed-activations routing, and explicit evidence for
unsupported reentrant or multi-arm topology.

Controls: all existing closed-batch evaluator oracles remain green as controls
or migrate explicitly; the closed-batch shape may remain a test control but is
not the streaming transport.

### ST03 — driver/membrane streaming integration lane

Objective: wire the substrate sink into the real driver so a host producer's
emission activates the canonical consume/count chain before the producer's
next emission.

Owns: sink trampoline, membrane translation, reentrant driver loop state,
receipt correlation, generation-local evidence retirement, and rolling scale
evidence.

This lane must solve the pure-`.k`/host-trampoline boundary honestly. If the
driver cannot be a sink from pure `.k`, the oracle stays red until the minimal
entry-point mechanism exists; the answer is not to reimplement evaluation in
the host fixture.

### ST04 — streaming scale/evidence compaction lane

Objective: prove hundreds/thousands of deliveries in constant per-generation
working evidence, with invocation/receipt evidence represented as counts,
first/last witnesses, and order fingerprints rather than fixed full-history
arrays.

Owns: evidence compaction policy and oracle-visible rolling evidence. This is
required because removing `[32]` delivery rows while retaining `[64]`
invocation/receipt rows only moves the hard wall.

### ST05 — closure/failure negative lane

Objective: pin zero-delivery done, partial-prefix-then-failed, terminal-after-
final-activation, malformed/foreign emission refusal, duplicate/reentrant
topology refusal, and no reactivation after stream-cursor advancement.

### ST06 — cancellation/budget control-plane lane

Objective: rule and implement how handler failure, budget expiry, or explicit
interruption reaches a live producer without becoming a bidirectional effect
payload.

This lane is not required to remove numeric width, but it is required before
claiming the SPEC's full long-running/unbounded producer obligation is
satisfied. It may run in parallel after ST00 once transport control metadata
is ruled; it must not be hidden inside ST03.

### ST07 — AoC full-input integration lane

Objective: after the Day-1 native lanes land, run real-size integer-line input
through the streaming transport without sample-width assumptions. This should
be pure integration evidence if ST00-ST05 and the language lanes are green.

## Red-first oracle sequence

The oracle sequence is ordered so each red names one missing seam. Expected
first-red classifications are written before implementation and must not be
weakened into positives.

1. **`stream_sink_surface_oracle.kz` — compile-time red: no streaming ordinal
   invocation surface.** A registered producer emits 40 integers in one
   invocation. Assertions require 40 sink admissions, dense ordinals 0..39,
   payload equality, terminal outcome after admission 39, and no batch-capacity
   panic. Today this is red before runtime because no sink-carrying projection
   exists.
2. **`stream_sink_ordering_oracle.kz` — runtime/compile red depending on the
   landed surface.** The fixture records a host-side trace around emission
   calls and inside the sink. Required order is `emit0-enter`,
   `admit0-complete`, `emit1-enter`, `admit1-complete`, terminal. This pins
   that admission is synchronous before production continues, not merely
   eventually drained.
3. **`stream_sink_reentrant_invoke_oracle.kz` — red until nested ordinal
   invocation is proven.** Inside the sink for a delivery, invoke a registered
   plain-int consumer capability through the membrane path. Assert the consumer
   receipt for generation 0 is recorded before emission 1 begins, outer producer
   correlation is restored after the nested invocation, and no nested empty
   delivery is misattributed to the producer.
4. **`evaluator_stream_cursor_oracle.k` — compile-time red: no generation base
   or stream-admission cursor.** Feed two logical admissions separately. Assert
   keys 0 and 1 exactly once, no reactivation of generation 0 when generation 1
   is admitted, payload flow into each generation, and terminal routing after
   both activations. Reordering deliveries must fail rather than reordering by
   ordinal.
5. **`streaming_transport_40_oracle.k` — end-to-end red: driver still closed-
   batch/fixed-width.** A host producer emits 40 lines through the canonical
   consume/count topology. Assert rolling invocation count 82 (producer plus 80
   generation invocations plus terminal witness), ordered generation fingerprint,
   first/last payload witnesses, completion, terminal after generation 39, and
   no driver class 6 or evaluator schedule class 5. Forty is the minimum that
   proves the 32-row wall is gone.
6. **`streaming_transport_1000_oracle.k` — scale red: evidence history still
   fixed-width even if delivery width is gone.** Same topology at 1000 lines:
   2002 logical invocations for the canonical shape. Assert count/fingerprint
   evidence rather than full arrays, no capacity class, and bounded generation-
   local working evidence. This pin prevents a false "streaming" claim that
   merely enlarged arrays.
7. **`streaming_empty_done_oracle.k` — zero-delivery control.** Done routes
   exactly once, no activation exists, and closure still comes only from the
   terminal receipt.
8. **`streaming_partial_failed_oracle.k` — partial-prefix control.** Valid line
   1 activates completely; malformed line 2 leads to host terminal failure;
   failure routing observes line 1 as already complete and performs no rollback.
9. **`streaming_unsupported_topology_oracle.k` — loud-boundary control.** A
   nested effect emission or matched multi-arm/interleaving topology attempted
   inside a handler produces the ruled explicit topology failure, never a
   guessed ordering. Until multi-arm semantics are ruled, positive dispatch in
   this shape is wrong.
10. **Cancellation/budget oracle — deliberately unnumbered until ruled.** The
    control-plane lane must first rule the producer-visible stop/budget
    contract. Writing this oracle before that ruling would invent semantics.

## Required non-goals for the first streaming implementation

- no concurrency, worker threads, async runtime, or queue draining;
- no bidirectional effect payload/resume values;
- no multi-producer or multi-arm interleaving semantics;
- no general custody/bridge-reference model;
- no text payload widening;
- no dynamic closed-batch buffer described as streaming;
- no hidden producer-specific continuation logic in the generic driver; and
- no claim of full budgeted unbounded-stream compliance before ST06.

## Final ruling

Build **synchronous incremental admission** as the post-sample transport. It is
the only candidate that removes the hard width without either inventing
concurrency or requiring producer-frame suspension/custody first. The substrate
part is small but exact: a validated invocation-scoped delivery sink with
reentrant save/restore discipline and a driver entry trampoline. The larger
honest work is Aburo-side stream-cursor evaluation and generation-local evidence
compaction; without those, the width merely moves from delivery rows to
activation/receipt history.

Windowed production remains available as a future explicitly paged resource
contract, especially for seekable inputs, but it is not the smallest generic
transport and must not be disguised as the existing single effect producer.
Pull cursors and closed-batch enlargement are rejected for this problem because
neither admits work while the producer is live.
