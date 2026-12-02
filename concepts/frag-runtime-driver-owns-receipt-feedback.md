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

The AoC-0 oracle deliberately pins only plain-int inline evidence. That is
sufficient to measure the loop because the membrane already proves tagged
plain-int invocation. The driver pin does not validate file effects, capture
updates, outcome effect delivery, bridge references, custody transfer,
serialization, or AoC puzzle logic; those remain later verticals. The belief
would be wrong if a measured vertical showed receipt feedback cannot be
runtime/session evidence and must instead live inside evaluation or the
membrane, but the existing seam map predicts the opposite: receipts are
execution context, evaluation consumes them as data, and the membrane merely
produces them at the bridge boundary.
