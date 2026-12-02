---
type: belief
id: frag-runtime-driver-owns-receipt-feedback
provenance: AoC-0 execution-driver red lane, 2026-12-02
ts: 2026-12-02
tags: [aburo, runtime, evaluator, membrane, receipts, architecture]
---

Evaluation emits dispatch-decision evidence; the membrane invokes registered
capabilities and returns receipts. Neither owns the execution loop. The
runtime/session driver is the seam that must carry receipt state across
iterations, ask evaluation for current decision evidence, discriminate newly
emitted dispatch rows from rows already answered, invoke the membrane only for
new rows, append correlated receipts, and decide continue versus stop.

This separation is not a convenience layering. If evaluation invokes, the
bridge loses ownership of effects. If the membrane loops over source or
schedule state, it stops being a thin capability envelope boundary and becomes
a second evaluator/runtime. The driver's authority is narrow: orchestration,
correlation, completion ordering, and machine-readable surfacing of evidence
produced by other seams. It must not invent verb meaning, value semantics,
custody behavior, or failure vocabulary.

Receipt feedback includes terminal outcome identity as well as payload
evidence. Outcome identity is bridge-produced, capability-local ordinal
evidence: the membrane copies it out of typed invocation unchanged, and the
driver feeds it back unchanged as execution context. Neither seam mints outcome
spellings, performs coverage validation, interprets payload shape, or treats
position as identity. The driver pin still does not validate file effects,
capture updates, repeated-effect delivery, bridge references, custody transfer,
serialization, or AoC puzzle logic; those remain later verticals. The belief
would be wrong if a measured vertical showed receipt feedback cannot be
runtime/session evidence and must instead live inside evaluation or the
membrane, but the existing seam map predicts the opposite: receipts are
execution context, evaluation consumes them as data, and the membrane merely
produces them at the bridge boundary.

Implementation confirmation, 2026-12-02: the narrow complete-program driver
landed without moving invocation into evaluation or schedule/source knowledge
into the membrane. The vertical witness crossed the seams in the predicted
order — parse acceptance, lowering evidence, evaluation decision rows,
membrane invocation, tagged plain-int receipt feedback, continued evaluation,
and terminal machine-readable evidence — with the oracle expectations
unchanged. This strengthens the ownership ruling rather than widening it:
the driver owns correlation and loop state, while verb meaning, value
semantics, custody, repeated-effect delivery, outcome spelling/coverage
validation, source acquisition, and failure vocabulary remain outside it.

The confirmation also sharpens one implementation boundary. The first loop
was narrow because evaluator receipt context is fixed-width and because its
new-row coverage relied on evaluation re-emitting dispatch rows cumulatively
in stable lowering schedule order. Activation instance rows invalidated that
prefix-count coverage: one static node can recur under distinct generation
keys, and dependency-driven rows can appear inside the previous static prefix.

Implementation confirmation, activation-aware driver lane: row position is
scan evidence only, never instance identity. The driver re-evaluates after
each receipt, scans the evaluator-owned ordered dispatch schedule, selects the
first row unanswered under the composite `(static node, generation)` key, and
copies that dispatch row's generation into `receiptactivations` when appending
the membrane receipt. Repeated rows for one static node therefore remain
distinct invocation instances without moving invocation into evaluation or
schedule knowledge into the membrane. Duplicate composite dispatch keys are
unruly schedule evidence and fixed receipt-capacity exhaustion is explicit
fixed-width driver evidence; neither is silently reordered or guessed around.
Membrane effect transport, delivery admission, stream closure, cancellation,
and durable/public activation key format remain outside the driver and outside
this confirmation.
