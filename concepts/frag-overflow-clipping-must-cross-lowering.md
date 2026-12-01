---
type: belief
id: frag-overflow-clipping-must-cross-lowering
provenance: lowering overflow oracle encoding, 2026-12-01
ts: 2026-12-01
tags: [aburo, lowering, execution-input, overflow, observability]
---

Fixed parse and lowering tables are conformance-slice representations, never
silent language limits. When parse evidence says invocation or typed argument
rows exist beyond a fixed table, lowering must carry machine-readable
completeness evidence across the execution-input seam. A clipped prefix must
never be indistinguishable from a complete schedule.

The minimum honest currency is explicit counts: `nodeoverflow` for invocation
evidence rows that cannot be represented as schedule nodes and `argoverflow`
for typed argument evidence rows that cannot be represented as argument edges.
These counts are representation-integrity facts. They do not invent a public
error class, decide sibling-item execution, or make lowering own validation
semantics. Their absence is the defect because downstream seams cannot even
know that the input is incomplete.

Open pressure: overflow probes must not borrow resolution semantics to reach
table capacity. A reference that occurs at or before its own introduction
contaminates the overflow measurement with introduction-order questions; the
probe shape itself must make every reference downstream of a producer. The
current typed argument grammar also affects what can be isolated: while one
invocation cannot carry multiple typed arguments, argument overflow necessarily
travels with invocation overflow in a resolution-clean chain probe. That is a
measurement-shape limitation, not permission to use a contaminated probe.

Open pressure: the row/refusal disposition of overflowed input remains
unruled. Lowering might empty the schedule, preserve representable rows under
a downstream typed gate, or gain a separate machine-readable lowering refusal
class; choosing among those is a user-visible semantic ruling about partial
execution and isolation, not an implementation detail. This belief rules only
that overflow evidence must cross explicitly and that silence is never a valid
implementation of any of those choices.
