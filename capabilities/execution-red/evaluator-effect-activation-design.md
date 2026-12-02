---
artifact: evaluator-effect-activation-design
status: design-fork-pinned
tree-at-baseline: f878972f10f65a283d87093e23e06aee93ab91db
branch-at-design: activation-evidence
created: 2026-12-02
oracle: capabilities/execution-red/evaluator_effect_activation_oracle.k
---

# Generation-keyed evaluator evidence design

## Verdict

The activation oracle is a real structural fork, not a missing-column patch.
The honest unit of evaluation is no longer a lowering schedule node; it is an
**activation instance** keyed by the pair `(static node, activation generation)`.
`-1` is the explicit activationless generation key for ordinary static work and
terminal outcome work. Non-negative generation keys are evaluator-local evidence
keys minted in matched delivery-row order. They are not producer sequence
ordinals, bridge references, membrane correlation ids, or public observability
keys.

Full implementation is deliberately not smuggled into this lane. A correct
implementation requires an instance scheduler and generation-keyed environment,
plus one ownership ruling this design must not invent: how independent sibling
static work is ordered relative to activation groups once interleaved deliveries
from multiple effect arms/producers exist. Expanding activations at the static
arm body position would violate global delivery-row order across arms; grouping
all activations before or after static sibling work would invent language
ordering not present in the ruled surface. Neither is seam-correct. The oracle
does not pressure that interleaving, so implementing around it would freeze an
unruled accident.

A small preparatory refactor is nevertheless correct and landed beside this
artifact: evaluator dispatch, binding, and failure output rows now carry explicit
activation columns. Every currently possible row is activationless and therefore
writes `-1`; no activation input is synthesized and no repeated activation is
faked. The activation oracle remains red because its input surface is still
absent.

## Exact ownership rows

Rows named here are fixed-width only because the current evaluator slice is
fixed-width. The ownership model does not depend on 8/16/32/64 being final
capacities.

### Runtime/bridge-owned delivery truth

These rows cross into evaluation as execution-context data. Evaluation preserves
and joins them but never manufactures or interprets their payload bytes:

```text
deliverycount: i64
deliverynodes[16]:       static lowering node of the producer invocation
deliveryeffects[16]:     abstract effect identity
deliveryordinals[16]:    producer-local sequence ordinal
deliverydenotations[16]: opaque payload denotation
deliverytags[16]:        abstract payload tag/kind evidence
```

Ownership:

- bridge/membrane owns the actual delivery event, payload value/reference,
  terminal protocol truth, and all external effects;
- driver/runtime owns transport order, batching or incremental admission,
  stream closure, and construction of these rows;
- evaluator treats input row order as delivery order and never reorders by
  `deliveryordinals`; ordinals are evidence, not scheduler keys;
- evaluator must not repair missing, duplicated, or malformed transport rows.

### Contract-validation/driver-owned effect identity rows

```text
armeffects[32]: abstract effect identity indexed by lowering arm row,
                -1 for terminal outcome arms and non-effect rows
```

Lowering owns the static arm row, exact effect spelling provenance, arm kind,
item ownership, and body connectivity. It does not own contract identity. A
contract-aware validation/driver seam must join the lowering arm spelling to the
registered capability contract and produce this abstract identity row. The
evaluator consumes only the integer identity join and never reparses effect
spellings.

### Runtime/driver-owned receipt activation correlation

```text
receiptactivations[8]: activation generation key parallel to receiptnodes/
                       receiptdenotations/receiptoutcomes; -1 when the receipt
                       answers activationless static or terminal work
```

This row is input evidence, but the key namespace is evaluator-defined. In the
later live driver, this is not circular: the driver reads `dispatchactivations`
from the evaluator decision row it is about to invoke, passes the correlated
activation key alongside the invocation/receipt evidence it stores, and feeds
that row back cumulatively. The membrane does not learn this key as a transport
format in the current slice; no membrane transport is designed here.

## Evaluator-owned activation evidence

Evaluation mints generation keys and emits one activation row for each matched
delivery:

```text
activationcount: i64
activationnodes[64]:       producer static node copied from the delivery row
activationeffects[64]:     abstract effect identity copied from the delivery row
activationordinals[64]:    producer sequence ordinal preserved unchanged
activationkeys[64]:        evaluator-local generation key, dense in matched
                           delivery input order for this evaluation record
activationarms[64]:        lowering arm row matched by this activation
activationdenotations[64]: opaque payload denotation preserved unchanged
activationtags[64]:        abstract payload tag preserved unchanged
```

A delivery matches an effect arm only on the composite structural key:

```text
(delivery producer node, delivery effect identity)
  =
(static producer node feeding the lowering effect arm, armeffects[arm])
```

Effect identity alone is insufficient: two sibling producer items may use the
same abstract effect name/identity. The producer half is already implicit in
lowering because the first body node of an arm has `nodeedgefrom` pointing at
its armless producer node. The implementation must derive that producer mapping
from lowering rows, not from source text.

The current oracle's keys 0/1 are dense because they are the first and second
matched delivery rows. Key denseness is evaluator-local evidence canonicalization
for one evaluation record, not a public correlation schema.

Unmatched or structurally impossible deliveries must not disappear. The exact
public diagnostic vocabulary remains open, but the evaluator needs an internal
activation-correlation failure class reserved for cases such as a delivery whose
`(producer node, effect identity)` has no effect arm, or whose producer node is
not a static lowering node. That failure is keyed `-1` because no activation was
legitimately minted. It is evidence of input/protocol mismatch, not a fake
activation.

## Static node versus activation instance

Lowering rows remain static and singular:

```text
static node = lowering schedule row
static arm  = lowering arm row
```

Evaluation instances are pairs:

```text
activation instance = (static node, activation generation)
activationless instance = (static node, -1)
```

The instance expansion rule is:

- every activationless static lowering node yields at most one `(node, -1)`
  instance;
- every node in a matched effect arm body yields one `(node, generation)`
  instance per matched delivery generation;
- every node in a terminal outcome arm body yields at most one `(node, -1)`
  instance, gated by outcome routing;
- nonmatching effect arms yield no instances and therefore neither dispatch nor
  expose latent failures.

The internal implementation needs an instance schedule table at least as exact
as:

```text
instancecount: i64
instancenodes[64]:       static lowering node
instanceactivations[64]: generation key or -1
```

The instance row order is evaluator-owned dispatch-decision order. It must never
be encoded by overloading the static node column.

## Repeated dispatch rows

Existing dispatch rows remain static-node evidence:

```text
dispatchcount
dispatchnodes[64]
dispatchcaps[64]
```

The new parallel generation column is required:

```text
dispatchactivations[64]: generation key for this dispatch instance, or -1
```

Repeated activation of one static node therefore appears as repeated rows with
the same `dispatchnodes` value and different `dispatchactivations` values. The
canonical oracle order is generation order: generation 0's handler chain completes
before generation 1's handler chain begins. That is the sequential batch-evidence
rule pressured by the oracle; it is not yet a general concurrent/interleaving
rule.

The unresolved ordering fork is independent static sibling work. The current
closed input rows do not contain enough causality to interleave sibling items
with deliveries honestly. A later ruling must choose one of:

1. evaluator-owned canonical batch ordering, explicitly pinning how static
   sibling items, activation groups, and terminal bodies are ordered;
2. driver-owned ordering evidence rich enough to interleave invocation instances
   and deliveries causally; or
3. a deliberately restricted evaluator that loud-fails effect topologies where
   the ordering cannot be derived, while supporting only the canonical single-
   producer vertical.

Until one is ruled, a full general implementation would be invented semantics.

## Binding environments

Bindings and receipts are keyed by activation instance, not static node alone:

```text
receipt key = (receipt static node, receiptactivations[row])
binding key = (introducing static node, bindactivations[row])
```

The existing output rows remain, with one required parallel column:

```text
bindcount
bindnodes[64]
bindnamestarts[64]
bindnameends[64]
binddenotations[64]
bindactivations[64]
```

Resolution rules:

- an explicit invocation alias introduced inside an effect handler resolves only
  against the same generation: `(introducing node, current generation)`;
- an activationless static binding resolves as `(introducing node, -1)`;
- the same static introducing node may therefore appear in multiple binding rows
  with different generation keys;
- a reference must never fall back to the first static-node receipt when its
  generation-keyed row is absent; absence is unresolved evidence.

Payload resolution splits by arm kind:

- in an effect arm, lowering's arm-payload resolution edge reads the current
  activation row's delivery payload denotation/tag;
- in a terminal outcome arm, the arm-payload resolution edge reads the producer
  terminal receipt payload keyed `(producer node, -1)`;
- explicit invocation aliases continue through generation-keyed binding rows.

This is the central correction to the current `receipt-for`/`bind-for` design:
static node identity is only half of the lookup key.

## Terminal outcome after deliveries

Terminal outcome rows remain activationless. No `outcomeactivations` column is
required by this design because outcome instances are always `(node, -1)` in the
yield-only model. If a future protocol needs per-outcome generations, that is a
separate semantic fork.

The causal protocol rule is:

```text
zero or more effect deliveries precede the terminal outcome for the same producer
```

Consequences:

- zero matching deliveries produce `activationcount == 0` and still allow the
  terminal outcome body to route exactly once;
- when a terminal outcome receipt is present, terminal outcome body instances are
  ordered after all activation instances for that producer in the closed batch
  evidence record;
- the evaluator does not infer stream closure from delivery count or ordinals;
  the driver/runtime owns admission of the terminal receipt as closure evidence;
- a terminal outcome does not become a delivery row and does not mint an
  activation key.

## Failure keys and item locality

Failure rows keep their existing static-node and class columns and gain:

```text
failureactivations[64]: generation key for activation-local failure, or -1
```

Required interpretation:

- a failure inside generation `g` is emitted with `failureactivations = g`;
- the remainder of that activation's handler chain is suppressed;
- under the evaluator's existing item-local stopping rule, the owning item's
  terminal/continuation work is also suppressed once that failure is reached in
  schedule order;
- sibling items are not poisoned;
- activationless failures use `-1`.

Whether a failure in generation `g` suppresses later generations of the same
item is a semantic consequence of item-local stopping, not a transport fact.
The conservative reading consistent with the current evaluator is yes: once the
item has failed, later work in that item does not dispatch. If streaming handler
failure is later ruled to be generation-local rather than item-fatal, that is a
language semantics change and must be pinned separately rather than smuggled
into implementation.

## What the driver must later own

The driver/membrane lane after this design owns:

- membrane transport for effect deliveries: callback, pull/step, or whatever
  protocol is ruled;
- construction and admission order of delivery rows;
- stream closure and terminal receipt admission;
- invocation cursor/row selection for a dynamic instance schedule, replacing the
  current static-prefix cursor honestly rather than extending it;
- storing `receiptactivations` by copying the generation key from the evaluator
  dispatch row being invoked;
- contract-aware production of `armeffects` from lowering effect spelling
  provenance plus registered capability contracts;
- capacity/backpressure/cancellation/budget policy;
- membrane envelope representation of payload denotations/tags.

The evaluator owns none of those. It owns matching, generation minting, instance
expansion/order under the ruled ordering model, generation-keyed resolution,
dispatch/binding/failure evidence, and terminal-outcome routing.

## Concrete implementation breakdown

These are the smallest honest implementation chunks after the ordering ruling:

1. **Schema migration.** Add the delivery/effect/receipt-activation inputs and
   activation outputs to `evaluate`; thread empty activationless contexts through
   every existing caller, including driver and membrane tests. This is broad but
   mechanical.
2. **Static arm producer map.** Derive producer static node and first/chain body
   membership for each lowering arm from `nodearms` and `nodeedgefrom`; do not
   reparse source or infer from effect spelling.
3. **Delivery matcher.** Scan delivery rows in input order, match the composite
   `(producer node, effect identity)` key, mint dense generation keys, emit
   activation rows, and emit loud correlation mismatch evidence for impossible
   rows.
4. **Instance schedule builder.** Expand static lowering rows into `(node,
   generation)` instances under the ruled ordering model, including capacity
   overflow evidence and terminal-after-delivery constraints.
5. **Composite-key lookup.** Replace static-only `receipt-for`,
   `receipt-outcome-for`, and `bind-for` with `(node, generation)` lookups using
   `receiptactivations` and `bindactivations`.
6. **Payload environment split.** Resolve effect-arm payload references from the
   current activation delivery row and terminal-arm payload references from the
   activationless producer receipt; keep explicit aliases generation-local.
7. **Evaluation scan migration.** Scan instance rows instead of lowering rows;
   map static lowering argument rows to their instance owner; maintain route and
   selection evidence per instance rather than per static node.
8. **Failure propagation.** Write generation-keyed failure rows and apply the
   ruled activation/item stopping policy without poisoning sibling items.
9. **Driver migration.** Replace the static-prefix cursor with explicit dynamic
   row selection and receipt correlation. This belongs after evaluator evidence
   exists and is part of the membrane-transport lane, not this oracle lane.
10. **Controls.** Keep all pre-activation execution-red controls green with
    activationless `-1` columns, then run the unweakened activation oracle.

Estimated shape: several hundred lines of evaluator restructuring plus a broad
but mechanical call-site migration. The blocker is not line count alone; it is
that step 4 cannot be honestly completed until ordering ownership is ruled.

## Next membrane-transport implication

The membrane lane must not start by inventing a wire-level activation key format.
The first membrane requirement is delivery admission/correlation evidence: the
driver must know which evaluator dispatch instance caused each receipt and must
feed that generation key back as receipt context. Delivery payload transport,
terminal closure, cancellation, and pull/step behavior remain downstream design
work. The evaluator-local generation key may cross inside one runtime as evidence
correlation, but this design does not make it a durable or public membrane key.

## Implementation evidence addendum (effect-activation-impl lane, ruled option 3)

Lars ruled fork option 3: the evaluator supports the canonical
single-producer vertical and loud-fails effect topologies whose ordering
cannot be derived. Implemented exactly as steps 1-8 and 10 above; step 9
(driver cursor replacement) remains membrane-transport lane work and the
driver instead threads the explicit empty activationless context.

The derivable ordering is in-place instance expansion in static schedule
order. Activationless static and terminal nodes yield one `(node, -1)`
instance in position; a matched effect arm head expands at its static
position into generation groups in matched delivery input order, each
generation's handler chain completing before the next begins; terminal
outcome bodies route after all activation instances of their producer.

Loud-fail boundary, lane-internal integer failure classes documented as
vertical evidence, not final SPEC vocabulary:

- class 4 — activation-correlation mismatch: a delivery whose composite
  `(producer node, effect identity)` key matches no effect arm. Keyed -1
  because no activation was legitimately minted. It is input/protocol
  mismatch evidence only and never poisons an item; matched work still
  evaluates.
- class 5 — unsupported-ordering topology: matched activations spanning
  more than one distinct lowering arm (one producer or many), or a terminal
  arm body statically preceding its producer's matched effect arm body.
  One failure row keyed -1 at the first matched producer node, and the
  instance schedule is empty: no positive dispatch evidence is produced for
  an unruled topology. This is the deliberate restriction of ruled option
  3, not invented evaluator-wide batch ordering, driver causal ordering,
  concurrency, or interleaving semantics.
