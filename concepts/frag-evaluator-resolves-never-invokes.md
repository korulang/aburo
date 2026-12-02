---
type: belief
id: frag-evaluator-resolves-never-invokes
provenance: evaluator oracle encoding for tracer vertical 003, 2026-12-02
ts: 2026-12-02
tags: [aburo, evaluator, dispatch, bridge, no-fallbacks, architecture]
---

The pure-Koru dynamic-dispatch question — how can a generic evaluator invoke
bridge vocabulary without hard-coding verbs — dissolves once the seam map is
read exactly: it cannot, and it must not, because dispatch is bridge-owned.
Evaluation owns decisions (schedule order, resolution, contract-shape
checking, value flow, item-local stopping); the bridge owns dispatch,
contracts, custody, and effects. An evaluator surface honest to that split
has no invocation mechanism at all: capability identity is a vocabulary row
index resolved by spelling join against contract rows that cross in as
execution-context data, denotations are opaque tokens carried unchanged from
receipt into envelope, and what evaluation emits is dispatch-decision
evidence, never effects.

The sharp consequence: hard-coding `produce`/`consume` is not merely
disciplined-against, it is impossible by construction — there is no call site
where a verb could be hard-coded. This is what no-fallbacks demands of the
seam. The genuine pure-Koru dynamic-invocation problem (runtime registration
turning spellings into capability execution) does not vanish; it is confined
to the bridge membrane, where registration-derived dispatch is bridge-owned
design work. Any evaluator design that needs to invoke capabilities directly
is evidence the seam has been inverted, not evidence that the evaluator needs
a dispatch primitive.

Open pressure: denotation tokens are an opaque-passage encoding that must
survive the SPEC §10 value-model ruling; outcome-branch and effect protocol
evidence (arm selection, unhandled-branch stopping, yield-only delivery) is
absent from the vertical-003 schema and will pressure it when the effect-
delivery vertical lands; prior-turn/session binding visibility is runtime/
session evidence this slice does not carry. The belief would be wrong if a
contract-carrying vertical shows evaluation genuinely needs to perform an
effect to make its next decision — but that must be measured against a real
vertical, and the seam map already predicts it will not, because direct/
outcome truth is bridge evidence carried in receipts.

Implementation confirmation, 2026-12-02: `src/evaluator.k` landed exactly on
the proposed surface — no invocation mechanism, no verb spelling anywhere in
the module, resolution as a spelling join over exact provenance spans against
context rows, denotation tokens carried receipt-to-envelope uninspected — and
the vertical-003 oracle went green with zero expectation weakening. Two
measured refinements the belief now carries: the decision-evidence seam
composes in the same capture-fold style as lowering (accumulator arrays plus
scan-order cursor joins), so evaluation added no new Koru surface pressure
beyond the already-measured argument-position composite-literal emitter gap;
and the failure vocabulary's reserved class 3 (contract-field mismatch) is
implementable as honest refusal at the same seam without contract content,
because field shape is spelling evidence. The open pressures above are
unchanged: outcome/effect protocol evidence and the value-model ruling still
press the schema from downstream verticals, and nothing measured here weakens
the prediction that direct/outcome truth will keep arriving as receipt data
rather than evaluator-performed effects.


Outcome-routing pressure measured 2026-12-02: the C-009 two-arm vertical now
has a red oracle against the same seam discipline. Receipt outcome identity can
remain bridge/runtime evidence carried as data; evaluation's role is still only
decision evidence — compare abstract identity rows, select the matching lowered
arm body, suppress nonmatching sibling bodies, flow the opaque payload token,
and preserve item-local failure stopping. The red localizes to evaluator schema
absence (`receiptoutcomes`/`armoutcomes` inputs and outcome decision columns),
not to a need for evaluator invocation. Who produces the abstract arm-outcome
rows is deliberately outside the pin: spelling joins, coverage algebra,
resource validation, custody, receipt representation, and public
unhandled-branch vocabulary remain separate contract-validation/runtime
pressures. This sharpens rather than weakens the belief: outcome truth arriving
in receipts is sufficient for routing decisions without giving evaluation an
effect mechanism.

Outcome-routing implementation confirmation, 2026-12-02: the minimal abstract
rows landed without adding invocation, outcome spelling/pattern machinery,
contract coverage, resource validation, custody, receipt/value semantics, or
denotation inspection. `receiptoutcomes` and `armoutcomes` cross as opaque
execution-context data; evaluation joins the fired identity to the structural
arm row, emits outcome decision rows, routes exactly the matching lowered arm
body, suppresses nonmatching sibling bodies and their latent failures, and
passes the receipt payload token only through the selected arm's lowering
resolution edge. The oracle's reversed-arm probe greening is the discriminating
evidence that identity joins are structural rather than positional. The belief
is thereby strengthened, not displaced: even outcome-conditioned execution
needed no evaluator effect mechanism. Remaining open pressure is narrower —
effect/yield delivery, real receipt representation, value-model meaning,
contract typing/coverage, resource custody, and public unhandled-branch
vocabulary — all still outside evaluation's decision evidence seam.

Effect-activation pressure measured 2026-12-02: the repeated `! line` oracle
sharpens the same ruling rather than breaking it. Evaluation still must not
invoke effects, but its decision evidence cannot remain a static-node-only
record when one lowered handler node activates once per delivery. The measured
structural fork is generation-keyed evaluation evidence: activation rows keyed
separately from producer sequence ordinals, receipt and binding lookups keyed
by activation generation, ordered per-delivery handler-chain dispatch rows,
and failure rows carrying the activation key. That is evaluator-owned semantic
evidence even though delivery truth, dispatch, transport, cancellation, and
external effects remain bridge/runtime-owned. The belief is strengthened in
ownership and narrowed in shape: no invocation enters evaluation, yet static
node identity is no longer sufficient as the sole correlation key for effect
activations.

Activation-design sharpening, 2026-12-02: the generation-keyed fork now has an
explicit ownership boundary. Evaluation owns activation-instance identity — the
pair of static lowering node plus evaluator-local generation — and therefore
generation-keyed matching, binding, dispatch, and failure evidence. It still
owns neither delivery truth nor invocation. The driver can correlate receipts
without circularity because it copies the generation key from the evaluator
dispatch row it is invoking into the receipt context it feeds back. The newly
exposed blocker is ordering ownership, not invocation: static-node expansion at
an arm body cannot represent global delivery order across multiple effect arms,
while batch regrouping would invent ordering for independent sibling work. That
ordering must either become an explicit evaluator-owned language ruling, arrive
as driver-owned causal ordering evidence, or bound the evaluator to loud-fail
unsupported effect topologies. Until one of those is chosen, a general activation
implementation would be invented semantics even if the narrow oracle could be
made green.
