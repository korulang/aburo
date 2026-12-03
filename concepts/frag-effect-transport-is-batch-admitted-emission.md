---
type: belief
id: frag-effect-transport-is-batch-admitted-emission
provenance: effect-transport red lane, 2026-12-02
ts: 2026-12-02
tags: [aburo, membrane, driver, effects, transport, architecture]
---

Membrane effect transport for the bounded single-producer vertical is
synchronous in-invocation emission with bounded closed-batch admission —
never pull/step. Pull/step is not the smaller protocol: it requires
producer frame suspension (no such substrate exists in the synchronous
ordinal dispatch plane) and a custodied stream handle living across
invocations (the custody/bridge-reference plane), two substrates that must
not be invented to serve the first integer delivery. Koru's own effect
semantics is synchronous in-order delivery with handlers completing before
production continues; nothing in the measured language iterates a producer
stepwise from outside.

Because emissions are enclosed in the producing invocation's evidence
envelope and ordinals are membrane-minted dense in emission order, the
load-bearing malformed-transport cases are impossible by construction:
orphan deliveries cannot be expressed without a producing invocation, and
out-of-order or duplicate ordinals cannot be represented by honest
minting. The driver still validates at admission as seam defense —
loud-refusing rather than repairing — because the evaluator trusts
delivery rows blindly and must never receive repaired input. This is the
same discipline as invoke-ordinal's panics: no failure vocabulary invented,
no fallback representation.

The open consequence, to be faced rather than hidden: batch admission runs
handler chains after the producer terminates, not interleaved between
deliveries. Yield-only effect branches make that unobservable inside the
ruled vertical, but unbounded producers, live cancellation, and
interleaving require a reentrant/incremental admission fork that is
deliberately unpinned. Any lane needing those must surface the fork
explicitly instead of stretching the batch shape until it lies.

The first vertical makes one narrow identity ruling rather than pretending
the contract seam exists: the substrate's capability-local dense effect
ordinal is the contract identity carried in evaluator `armeffects` rows.
That is not evidence for a general abstract-effect mapping. A single-effect
vertical cannot discriminate identity remapping, so the ruling is a scoped
contract simplification only; when the contract-validation lane lands, it
owns any real mapping and this simplification must be re-measured rather
than silently preserved.

Admission validation is seam defense, not normalization. The driver refuses
malformed ordinal evidence, duplicate ordinals, uncorrelated envelope
evidence, and delivery-capacity exhaustion into lane-internal driver failure
classes before evaluation. It never repairs, reorders, synthesizes, or drops
rows to make a batch admissible.

Measured extension from the file-lines host spike, same day: a resource-backed
producer does not change the protocol shape. A target-native host capability
can read a cwd-relative file line by line and emit plain-int deliveries through
the same invocation-local batch, but those deliveries still become visible to
handlers only after the producer terminates. A malformed line after a valid
line therefore leaves the valid prefix in the batch beside a terminal failure
outcome; failure does not retroactively erase deliveries. Capacity overflow is
a substrate invariant panic inside emission recording before admission, never
truncation. The producer's spelling carries no capacity parameter: scaling or
windowing batch, receipt, and schedule evidence belongs to transport, not to
every resource producer.
Sample scale is a width ruling, not a streaming ruling. The first public
21-line AoC sample requires 21 delivery rows and 44 invocation/receipt rows
in the canonical two-handler vertical. The honest fixed-width tracer therefore
uses 32 delivery rows and 64 invocation/receipt rows: 32 is the narrow
fixed transport width covering the sample, and 64 matches the existing
evaluator instance schedule so receipts are not a second artificial
bottleneck. Crossing a width is failure evidence — substrate panic, driver
admission class 6, driver receipt class 2, or evaluator schedule-capacity
failure according to the seam that owns the row — never clamping, dropping,
or silent truncation. The evaluator's 64-row instance table is not widened by
that arithmetic; the sample fits it at 44 rows. A conceptual scan over
activation×node pairs must not be confused with a row-store index: clamping
the pair scan at 63 measured as exactly 16 generations completing and five
silently absent, which was a tracer defect rather than ordering evidence.
Unbounded producers, paging, and incremental admission still require the
separate reentrant/streaming design fork.

Evolved 2026-12-03 by the permanent boundary-oracle lane: fixed-width overflow has seam-specific shapes that must not be collapsed into one vocabulary. A single invocation batch beyond 32 deliveries is substrate emission panic before admission; cumulative delivery evidence beyond 32 across admitted batches is driver admission class 6; the canonical two-handler topology fed 32 deliveries would need 66 rows and is evaluator schedule-capacity failure before positive handler dispatch. Driver receipt class 2 is real seam defense but is not reachable in that ruled topology without corrupt evaluator schedule evidence, because receipt rows are one per schedule instance under the same 64-row width. An oracle that labels the substrate panic shape as driver class 6 — or expects class 2 merely because 66 logical receipts were described — is measuring the wrong seam.

Evolved 2026-12-03 by the streaming-transport design probe: the previously unpinned reentrant/incremental fork now has a ruled recommendation, not an implementation. Post-sample transport should be synchronous in-invocation incremental admission through an invocation-scoped delivery sink, not pull/step, transparent paging, a larger closed batch, threads, or producer-frame suspension. The earlier rejection of pull/step stands; the sharpening is that no coroutine substrate is needed for yield-only interleaving because the producer frame remains on the ordinary synchronous call stack while the emission callback admits and dispatches. Terminal closure authority is unchanged — only the terminal receipt closes the stream — but synchronous admission strengthens ordering because every pre-terminal activation completes before that receipt can exist. The width removal is not substrate-only: evaluator/driver stream cursors, stable generation keys, and retirement of completed generation-local evidence are required, or the hard wall merely moves from delivery rows to activation/receipt history. Cancellation and budgets remain a separate control-plane obligation and are not discharged by the width architecture.

Evolved 2026-12-03 by the ST02/ST03 red-first probe: the pure-.k driver
trampoline boundary is a measured substrate surface gap before any streaming
driver integration can be honestly green. `std/runtime:DeliveryAdmissionSink`
is nameable as a pure-.k type, but no pure-.k construction of the sink is
currently available: the minimal probe reaches emitted-Zig type checking and
fails at the first field with `expected type '*anyopaque', found
'comptime_int'` for `ctx`. The native function-pointer `admit` half is still
unmeasured behind that first refusal and must not be guessed. Faking either
half in Aburo-side Zig would violate the architecture: the smallest honest
fix is a substrate/runtime entry-point or callback projection that lets pure
`.k` register driver-owned admission state and logic explicitly.

Evolved 2026-12-03 (ST02 lane): the evaluator is no longer batch-only.
`evaluate-stream` admits one delivery window against a stream cursor:
ordinal continuity is validated per window (row i must carry exactly
ordinal watermark + i — dense, monotonic, continuous across windows),
generation keys mint from one more than the maximum prior key rather than
dense from each new window, and a duplicate/reordered ordinal refuses whole
(lane-internal class 5, keyed -1, cursor not advanced, no reactivation).
Window admission is atomic per window, an unpressured lane choice. Terminal
receipt remains the sole closure evidence; watermark advancement is
transport-order evidence only. The closed-batch `evaluate` remains as a
control surface over the same shared evaluation core. Belief unchanged for
the driver/membrane: transport there is still closed-batch — ST03 owns the
sink trampoline, ST04 the evidence compaction the key base anticipates.

Evolved 2026-12-03 (ST03 host-seam probe): a registered `.kz` host
capability can mechanically construct and own the streaming admission sink,
run `input-lines-40` through `invoke-ordinal-stream`, and reenter ordinal
dispatch synchronously for consume/count handlers — measured 40 dense
deliveries, 80 generation activations in exact consume/count order, and the
terminal finish activation after generation 39. This does not rescind the
pure-`.k` sink-construction wall and does not make wholesale host delegation
the honest ST03 driver architecture. The probe closes only because host Zig
owns a static canonical chain and its dataflow; the real driver's admission
context is evaluator-owned pure evidence state (stream cursor, receipt
context, generation keys, failure evidence). Moving that orchestration into
the host seam would be the rejected shadow driver/evaluator shape. ST03
still needs a substrate/compiler entry-point projection that represents
driver-owned admission state and reentrant logic explicitly, or an explicit
architecture ruling that delegates a narrowed, non-evaluative mechanical
slice without interpreting evaluator topology in Zig.

Evolved 2026-12-03 (ST03 admission-projection design): the entry-point ruling
is compiler-owned projection, not userland first-class functions and not host
orchestration. A pure-Koru admission tor should carry all driver state
explicitly as input and next-state output; the compiler validates that shape,
emits the invocation-local mutable context cell required by the native sink
ABI, emits the callback adapter and strongly typed streaming wrapper, and
keeps raw `*anyopaque`/function-pointer construction outside user Koru. The
registered-capability plane is precedent for compile-time lifting of named
tors into native dispatchers, not a sufficient mechanism because its narrow
typed-row ABI and public capability registration do not represent driver
state. The retired deferred/deref mechanism remains repudiated: the substrate
needs exactly one compiler-resolved admission entry point, not runtime tor
values. Reentrant safety is a projection contract — invocation-local context,
single-active-callback guard, and ordinary non-stream nested handler dispatch
— not a claim that the word "pure" alone proves ABI reentrancy.

Evolved 2026-12-03 (ST03 driver integration): the ruled projection is no
longer only a design. The real Aburo driver now routes effect-armed programs
through the compiler-generated streaming admission wrapper, drains each
generation synchronously through ordinary membrane invocation, retires
completed generation-local state, and only then allows production to continue.
Closed-batch admission remains a control surface for programs without effect
arms, not the streaming architecture and not a fallback. The capacity intent
is unchanged but its boundary moved: cumulative invocation count is rolling
evidence rather than a schedule, while the fixed refusal boundary is the
evaluator's live instance table. Because the current key-base evidence retains
the newest completed generation while admitting the next, peak occupancy is
static rows plus at most two generation copies. Overflow there must remain a
loud evaluator schedule refusal before a partial crossing generation; physical
evidence-array width is tracer width, not license to reintroduce cumulative
scheduling.
