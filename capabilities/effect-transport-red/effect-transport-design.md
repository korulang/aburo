---
artifact: effect-transport-design
status: first-vertical-implemented
tree-at-baseline: fd7e385ca68fe10decb35d505301830b198ce232 (aburo main)
substrate-tree: 11e270149 (koru-membrane-substrate; implementation), 25d0e667c5d52e579a08195ecb4931e88336f005 (red-first measurement)
created: 2026-12-02
oracles:
  - capabilities/effect-transport-red/effect_transport_oracle.k
  - capabilities/effect-transport-red/effect_transport_empty_oracle.k
---

# Membrane effect transport — delivery admission and stream closure design

## Implementation addendum — first vertical landed

The red-first protocol design below is preserved as the design/evidence
record. The first bounded vertical is now implemented against substrate
`11e270149 bump mounted ABI for effect delivery receipts`: the membrane
copies invocation-enclosed delivery rows beside terminal receipt evidence,
and the driver admits them after the producing invocation with loud
seam-defense validation. The six closed-batch delivery inputs are removed
from `aburo/driver:run`; evaluator-level explicit delivery rows remain only
inside evaluator oracles, where they are the closed-batch control surface.

Identity ruling for this slice: the substrate's capability-local dense
effect ordinal is the contract identity carried in hand-fed `armeffects`
rows. This is a narrow vertical ruling, not evidence for a general contract
mapping. The positive vertical has one effect branch and therefore cannot
discriminate a nontrivial mapping; the future contract-validation lane owns
the real join. Only the arbitrary hand-fed abstract identity `42` changed
to capability-local `0`; ordering, transport, payload, correlation, and
terminal assertions are unchanged.

Effect production in the positive oracle is a `.kz` host fixture. Pure-`.k`
emission spelling is neither implemented nor relied on in this lane.

Driver admission failure classes are lane-internal integer encodings:
class 3 malformed ordinal evidence (bad count, non-dense, or non-monotone),
class 4 duplicate ordinal, class 5 uncorrelated envelope evidence, and
class 6 fixed delivery-capacity exhaustion. Existing driver classes 1 and 2
remain duplicate dispatch-instance key evidence and receipt-capacity
exhaustion. Admission refuses before evaluation; it never repairs.

## Verdict

**The protocol shape is synchronous in-invocation emission with bounded
closed-batch admission — the stream half of the callback/stream family.
Pull/step is ruled out, and it is not smaller: it is larger by two whole
substrates that do not exist and that this lane is forbidden from inventing.**

Measured evidence for the ruling, all against substrate HEAD `25d0e667c`:

1. **Pull/step requires producer suspension, and no suspension substrate
   exists.** The ordinal dispatch plane is a plain synchronous function
   pointer — `OrdinalDispatchFn = *const fn(usize, []const TypedInputRow,
   *DispatchResult) anyerror!void` (`interpreter.contracts.kz:28`). A
   producer `~proc` zig body is straight-line host code that calls
   `line(x)` and continues (`fs.kz:32-67`, `800_002`). There is no
   coroutine, no frame capture, no resumable dispatch anywhere in the
   measured substrate. Pausing a producer between deliveries and resuming
   it on the next pull means inventing host-frame suspension — a
   compiler-scale substrate, not a lane increment.
2. **Pull/step requires a custodied stream handle, and custody/bridge
   references are explicitly excluded from this lane.** A pull cursor is
   state that lives across invocations: it must be minted, correlated,
   invalidated on terminal/cancel, and protected against foreign use. That
   is exactly the custody/bridge-reference plane the lane scope forbids.
   Choosing pull/step would force the general value/custody model to land
   before the first integer delivery — the opposite of smallest-honest.
3. **Koru's own effect semantics is synchronous in-order delivery**, with
   each handler completing before production continues (`fs.kz:14-17`:
   "`! line l` fires per line DURING the read — handlers complete before
   the buffer is freed"; the `for` lowering inlines handler links
   per-item, `control.for.kz`). No measured Koru surface iterates a
   producer stepwise from the outside. Pull/step would be a semantics the
   language does not have, invented at the membrane seam.
4. **The evaluator already consumes exactly the batch shape.** The landed
   activation evidence model (`evaluator-effect-activation-design.md`,
   implementation at main `fd7e385`) takes closed-batch delivery rows in
   admission order, mints dense generation keys in matched input order,
   and completes each generation's handler chain before the next.
   Synchronous emission with buffered admission is the smallest transport
   that feeds that surface without touching evaluator semantics.

What "synchronous in-invocation emission with bounded closed-batch
admission" means concretely:

- one membrane invocation of the producer runs the producer to completion;
- every effect emission during that invocation appends ordered delivery
  evidence to a delivery channel carried beside the invocation's
  `DispatchResult` — never a global, never cross-invocation;
- the invocation's terminal receipt is the **only** stream closure
  evidence; closure is never inferred from delivery count or ordinals;
- the driver admits the closed batch into evaluator delivery rows after
  the invocation returns, then dispatches activations exactly as the
  landed closed-batch vertical already does;
- delivery capacity is fixed-width in this lane; overflow is loud failure,
  never truncation.

### The honest semantic consequence, stated rather than hidden

Under batch admission, handler chains run **after** the producer has run
to completion, not interleaved between deliveries as Koru's inline
lowering would run them. This is a real semantic choice, not a detail:

- it is **unobservable inside the ruled vertical** because effect branches
  are yield-only (SPEC §8.2): the handler cannot return anything into the
  producer, so the producer's behavior cannot depend on handler execution,
  and in the canonical single-producer vertical no other effectful work
  exists to reorder against;
- it is **not** the honest general shape. Unbounded producers (SPEC §8.2:
  "a producer may be long-running or effectively unbounded") cannot buffer
  forever, and interruption/cancellation of a running producer by handler
  failure or budget is impossible once the producer has already run to
  completion. The general shape is **reentrant incremental admission** —
  delivery evidence admitted and handler instances dispatched while the
  producer is live — which requires either reentrant driver/evaluator
  context or true inline consumer lowering. Neither is pinned here;
  multi-arm and interleaving topologies already loud-fail under ruled
  option 3 (evaluator failure class 5), so nothing silent is admitted by
  the restriction;
- the oracle therefore pins the bounded single-producer vertical only, and
  this design explicitly does not pin concurrency, interleaving,
  unbounded streams, or budgets.

## Oracle definition — the smallest honest oracle

Two files, both red-first, both driving the canonical single-producer
vertical end-to-end through `aburo/driver:run` with **no delivery rows in
the driver input surface**:

- `effect_transport_oracle.k` — the producer emits line(701), line(702)
  in emission order, then terminates `| done 900`. Assertions:
  - **EFT-001** — ordered generation dispatch: invocation nodes
    0,1,2,1,2,3 with generation keys -1,0,0,1,1,-1. This pins producer
    correlation (deliveries attributed to the producing invocation's
    static node), sequence order (generation 0 before generation 1 in
    emission order), and terminal-after-activations ordering.
  - **EFT-002** — exact composite receipt feedback and payload flow:
    generation-keyed receipts 701/701 then 702/702 through the
    consume/count handler chain, producer and terminal receipts keyed -1
    with payload 900. This pins payload tag/denotation transport
    integrity: the integer that crosses the membrane in a delivery is
    the integer the generation-keyed handler invocation receives.
  - **EFT-003** — completion with zero evaluator or driver failures.
- `effect_transport_empty_oracle.k` — zero-delivery done (SPEC C-037
  crossed with real transport): the producer emits nothing and terminates
  `| done 900`. **EFTE-001/002/003** pin invocation nodes 0,3 both keyed
  -1, exact payload flow, completion. Closure is admitted by the terminal
  receipt alone; absence of deliveries is never itself closure evidence.

### What the oracle pins, property by property

| property | pinned semantics | seam |
| --- | --- | --- |
| producer correlation | deliveries are enclosed in the producing invocation's evidence envelope; correlation is by construction, never by id-matching. Evaluator joins `(producer static node, effect identity)` exactly as landed. | membrane produces, driver admits, evaluator matches |
| abstract effect identity | the membrane knows the registered capability's declared effect branches; the identity carried in delivery evidence is the same abstract integer the contract-validation seam produces in `armeffects`. Evaluator never reparses spellings. | contract seam owns identity; membrane copies; evaluator matches |
| sequence ordinal | membrane mints dense producer-local ordinals in emission order (0,1,2… per invocation stream). Ordinals are evidence; the evaluator never reorders by them and never uses them as scheduler keys (already ruled). | membrane mints; driver validates; evaluator preserves |
| payload tag/denotation | kind 1 plain-int only, same tagged denotation plane as terminal receipts; bridge-ref reserved, not exercised. | membrane transports unchanged; evaluator treats as opaque |
| terminal admission | the terminal receipt of the producing invocation is the only stream closure evidence and the only outcome-routing input. A terminal outcome never becomes a delivery row and never mints an activation (already ruled). | membrane carries; driver admits; evaluator routes |
| zero-delivery done | zero matching deliveries produce `activationcount == 0` and the terminal arm routes exactly once (evaluator already correct; oracle pins it through real transport). | evaluator, pinned end-to-end |
| failure inside a handler | generation-keyed failure rows and item-local stopping exactly as already ruled in the evaluator design — unchanged by transport. | evaluator |
| producer terminal `| cancel` | cancel is an ordinary terminal outcome: it is closure evidence exactly like `done`, admitted by the same terminal receipt, routed through existing outcome arms. Nothing about cancellation is transport-special under batch admission. | membrane/driver unchanged; evaluator routing already exists |
| driver-initiated cancellation / budgets | **not pinned.** Under batch admission the producer has already terminated before handlers run, so there is nothing live to cancel in the vertical. Genuine cancellation of a live producer belongs to the reentrant/incremental fork and must not be smuggled into this lane. | future fork |
| out-of-order delivery | **impossible by construction** in honest transport: ordinals are membrane-minted dense in emission order, so transport cannot represent a regression. Driver admission nevertheless validates ordinal density/monotonicity as seam defense and loud-refuses violation (lane-internal driver failure class) rather than repairing — the evaluator trusts rows blindly and must never receive repaired input. | membrane by construction; driver seam defense |
| duplicate delivery | same shape: unrepresentable in honest transport, loud-refused at admission if violated. | membrane by construction; driver seam defense |
| orphan delivery | unrepresentable: delivery evidence is enclosed in the producing invocation's envelope, so a delivery without a live producing invocation cannot be expressed. | membrane by construction |
| foreign effect emission | a producer emitting through an effect identity not declared in its registered contract is a contract violation at the membrane boundary: loud panic, matching the invoke-ordinal discipline — this lane has no failure vocabulary and no fallback representation. | membrane |
| capacity overflow | fixed-row delivery capacity is lane-internal; overflow is loud failure, never silent truncation. | membrane/driver |

Cancellation and negative-probe oracle coverage are deliberately not in
the two committed oracle files: exercising admission rejection requires a
malformed-envelope injection seam that does not exist yet, and a `| cancel`
arm layout changes the lowering rows the oracle must hand-pin. Both are
implementation-lane work itemized below; the semantics are ruled here so
implementation cannot invent them differently.

## Exact ownership classification

### Membrane owns (new in this lane)

- the delivery-evidence channel beside `DispatchResult`: ordered rows of
  (abstract effect identity, payload tag, payload denotation) emitted
  synchronously during one invocation, plus the dense ordinal minting;
- correlation enclosure: delivery evidence is structurally part of the
  producing invocation's return evidence;
- contract enforcement at emission: foreign effect identity is a loud
  contract violation;
- honest capacity: full delivery count or loud failure, never truncation;
- nothing about generations, scheduling, arms, items, or evaluation.

### Driver owns (extension of the landed seam)

- admission: translating the membrane envelope into evaluator delivery
  rows — producer static node join from the invocation it just made,
  effect identity/ordinal/denotation/tag copied unchanged;
- admission validation as seam defense: ordinal density/monotonicity,
  batch correlation — loud lane-internal failure classes (extending the
  existing class 1/2 encoding), never repair;
- terminal admission: feeding the producer's terminal receipt as
  activationless `(node, -1)` receipt context exactly as today;
- ordering: batch fully admitted before the first activation dispatch;
  activation dispatch order unchanged (evaluator-owned);
- removal of the six closed-batch delivery inputs from `run` — delivery
  rows stop being execution-context input and become transport output;
- budgets/cancellation policy when ruled — not in this lane.

### Evaluator owns (unchanged — nothing in this lane)

Matching, generation minting, instance expansion, generation-keyed
resolution, terminal routing, failure propagation. The landed design
already states it: the evaluator treats input row order as delivery
order, never reorders, never repairs. Transport does not touch it.

### Contract-validation seam owns (unchanged, still hand-fed in probes)

The `armeffects` join from lowering effect spelling provenance to
registered capability contract identity. The oracle hand-feeds
`armeffects` exactly as the activation-driver oracle does; making that
join real is its own lane.

## Measured substrate facts this session

Compiler: `/Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc`,
substrate HEAD `25d0e667c5d52e579a08195ecb4931e88336f005`.

1. `DispatchResult` is terminal-only: `{ branch, fields, outcome_ordinal }`
   (`interpreter.contracts.kz:32-39`). No delivery channel exists anywhere
   in the ordinal plane.
2. `invoke-ordinal` is a synchronous terminal-only projection that panics
   outside kind-1 plain-int (`runtime.scopeverbs.kz:57-110`) — the panic
   discipline the membrane transport extension must match.
3. Pure-Koru `.k` files cannot host zig procs at all: `~` is refused with
   `PARSE003` ("the host->Koru switch has no meaning in a pure-Koru '.k'
   file"). The measured Koru producer shape (`~proc read-lines|zig`
   calling `line(x)`, fs.kz; `800_002`'s `run`) is therefore unavailable
   to `.k` probe fixtures.
4. A pure-Koru producer body spelling — the declared effect branch name
   invoked as a chain step, `line(701) |> line(702)` — parses and
   typechecks through the frontend into backend emission this session.
   Full end-to-end emission is not established: an inline-consumer probe
   reached emitted-zig codegen and failed on an unrelated-looking hole
   (`use of undeclared identifier 'result_1'` in `output_emitted.zig`),
   and nothing about emission through registered ordinal dispatch exists
   at all. **The emission spelling is unruled surface and is Lars's
   call**; the positive oracle fixture uses the pure-Koru candidate and
   its header documents that the body migrates mechanically if a
   different spelling is ruled. The pinned assertions are
   spelling-independent.
5. No suspension/coroutine substrate exists in registered dispatch (see
   verdict evidence 1) — measured by reading the dispatch contract, not
   by absence-of-evidence alone: the dispatch type is a synchronous
   anyerror fn-ptr with no continuation, context, or resume parameter.

## Exact red evidence

Measured 2026-12-02 in this lane worktree, compiler first in PATH as
above, aburo baseline `fd7e385`:

```
error[KORU092]: nothing in 'run' accepts a [32]i64 — its unfilled parameters are
'deliverycount' (i64), 'deliverynodes' ([16]i64), 'deliveryeffects' ([16]i64),
'deliveryordinals' ([16]i64), 'deliverydenotations' ([16]i64), 'deliverytags' ([16]i64)
  --> effect_transport_oracle.k:102:1
```

Identical first error in `effect_transport_empty_oracle.k:76`. Both red at
compile time at the `aburo/driver:run` call: the driver surface still
requires the six closed-batch delivery inputs, so no transport-fed
surface exists. This is the intended precise red — classification:
**missing implementation**, driver admission plus membrane transport plus
substrate delivery channel, in that dependency order. Notably the
frontend accepts the pure-Koru producer emission spelling far enough that
the driver-surface error is what surfaces first.

## Implementation breakdown, dependency order

1. **Substrate delivery channel (koru repo, membrane-substrate tree).**
   Extend the ordinal dispatch plane with ordered delivery evidence:
   either a parallel output structure beside `DispatchResult` or delivery
   rows inside it, fixed-row and plain-int-only in this slice, with the
   emission path for registered effect-ful tors. Includes answering how a
   registered producer implementation emits at all through dynamic
   dispatch — the deepest substrate hole, surfaced for ruling with the
   emission-spelling evidence above.
2. **Membrane projection (`src/membrane.k`).** `invoke` returns delivery
   evidence rows beside `{node, kind, plainint, outcome}`; foreign-effect
   and capacity violations panic loud, matching invoke-ordinal style.
3. **Driver admission (`src/driver.k`).** Drop the six delivery inputs
   from `run`; after invoking a producer row, admit its enclosed delivery
   batch into evaluator delivery rows with seam-defense validation
   (lane-internal classes 3/4/5: ordinal non-dense/non-monotone,
   duplicate, uncorrelated) before the next evaluation scan; terminal
   admission unchanged.
4. **Oracle flip.** Both oracles green without weakening expectations;
   activation-driver oracle either migrates to transport or stays as the
   explicit closed-batch control — decide in the implementation lane,
   document which seam each file pins.
5. **Negative probes.** A membrane-test injection seam that can construct
   malformed envelopes proves classes 3/4/5 refuse rather than repair;
   a `| cancel` arm vertical pins cancel-terminal routing through real
   transport.
6. **Controls.** aoc-driver-red, execution-red 45/45, bridge-seam-red,
   parse-api-red, root — all green with no expectation weakening.

## Integration readiness

- **Evaluator: ready.** Generation-keyed activation, composite matching,
  zero-delivery routing, loud unsupported-topology classes all landed at
  `fd7e385` and board-green.
- **Driver row selection: ready.** Dynamic composite-instance selection
  landed at `fd7e385`; admission is an additive seam before the scan.
- **Membrane: one-inch deep.** Current `invoke` is a terminal-only
  projection; the delivery channel is purely additive to its return
  record.
- **Substrate: absent.** No delivery channel in the ordinal plane, no
  emission path for registered effect-ful tors, no ruled pure-Koru
  emission spelling. This is where the implementation lane's first red
  will actually live, and part of it is a syntax/semantics ruling that
  must go to Lars with the evidence in this document.
- **Contract seam: absent but orthogonal.** `armeffects` remains hand-fed
  probe context in this lane, exactly as in the activation-driver lane.

## Explicitly not in this lane

Text payloads, file input, custody, bridge references, the general value
model, concurrency, interleaving, unbounded streams, budgets, cancellation
of a live producer, AoC puzzle logic, multi-producer/multi-arm topologies
(already loud-failed evaluator-side), and any wire-level or durable
membrane key format — the generation key never crosses the membrane as
transport, per the landed evaluator design.
