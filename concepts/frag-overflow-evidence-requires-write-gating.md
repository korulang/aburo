---
type: belief
id: frag-overflow-evidence-requires-write-gating
provenance: item-overflow fix, 2026-12-02
ts: 2026-12-02
tags: [aburo, itemizer, parse-api, overflow, fixed-tables, evidence]
---

Counting overflow is not overflow evidence. A fixed parallel table whose writes index through a clamped slot — cap the ordinal at capacity so the index stays in bounds — converts every beyond-capacity write into a silent overwrite of the last in-capacity row, unless the write itself is additionally gated by an in-capacity predicate. The clamp is mechanical indexing safety only; it is never evidence discipline. The gate is the evidence discipline, and the two are separate obligations that a single clamped index masquerades as satisfying.

The irreducible why is that corruption is worse than absence. A dropped overflow row is visible in the overflow count; an overwritten last row is a lie — the table reports exact spans, refusals, partials, and arm ownership that belong to a different item than the row claims, and no scalar in the record reveals the substitution. Measured 2026-12-02 in the Aburo itemizer: with seventeen sibling items, row 15 reported span 64..67 — the seventeenth item's bytes — instead of its own 60..63, while `overflow` correctly counted 1 the whole time. The count was honest and the rows were lying; both conditions held simultaneously, which is what makes counting-only overflow a non-evidence.

The same shape had a second head one indirection away: the uncapped total count, correct as evidence in itself, was reused directly as a read bound over the fixed tables, and the debug print loop indexed row 16 of a 16-row table — the panic was the substrate honestly refusing the lie, not the defect. The defect classification matters: Koru's bounds check was the correct behavior; the Aburo itemizer owned both the ungated writes and the unbounded read. Fixed-capacity rows therefore carry three separate obligations and none may be borrowed from another: total count stays the honest total, row reads bound at min(count, capacity), and row writes gate on the ordinal naming a real row. Consumers reading `count` as a row count reintroduce the same defect downstream, so the record contract must say in writing which one count is.

Evolved 2026-12-02 by the parse-API ownership follow-on: when overflow removes the boundary evidence needed for a join, the honest row value is explicit unknown, not the last in-capacity owner. Unknown is not dropped evidence and not a fallback owner; it is a distinct machine-readable ownership verdict that leaves the invocation's span, ordering, and count evidence intact. This does not invalidate exact evidence that crosses the boundary through another owned join: an arm whose owner ordinal is already itemization evidence may keep that ordinal even when the ordinal has no fixed item row. The ruling is therefore per-join, not a blanket erasure of every overflow ordinal. It would be wrong if downstream consumers could safely treat unknown ownership as item zero, the last row, or a shared anonymous item without reintroducing the same misattribution under a new name.

This belief would be wrong if a fixed table could prove that no consumer ever reads or writes through a clamped index — in practice the clamp exists precisely because such indexing is demanded — or if overflow rows were ruled non-evidence entirely, making silent absorption the intended semantic rather than a defect.

Evolved 2026-12-03 by the Day 3 foggy-forest vertical: the same write-gating
defect appears in arithmetic-expression projection. The first honest bitmap
program projected 91 expression rows into the fixed 64-row expression table,
while lowering still reported `refusalcount=0`; execution then began and the
first evaluator failure surfaced downstream as operand-legibility class 6.
The scalar count truthfully said 91, but no overflow evidence crossed the
lowering seam and the representable rows could not be treated as a complete
expression semantics. This is the exact misattribution pattern this belief
already rules out: mechanical table clamping or overwrite is not semantics,
and a downstream class-6 symptom must not be mistaken for the primary input
truth. Expression overflow therefore needs the same explicit evidence/write
discipline as item, invocation, and argument tables before deep arithmetic
verticals can be measured as language behavior rather than table corruption.

Evolved 2026-12-04 by the expression-width lane: widening a fixed table is
not only a type-level array replacement. The width is distributed knowledge:
row-validity predicates, literal lookup bounds, append fit gates, and the
execution-input refusal all have to name the same capacity. Changing the
array type while leaving a scalar `row >= 64` predicate in the evaluator
recreates the old boundary under correct types. Capacity therefore has one
semantic meaning across representation, lookup, evaluation, and refusal, even
when the integer is repeated mechanically in the current slice.

The same lane sharpens the evidence-ordering rule: overflow is accumulated at
each emission point that also gates the write, then carried across lowering as
its own scalar. Deriving overflow later from a count minus capacity can be
numerically equal under a local invariant, but it is weaker evidence because
it asks a downstream consumer to reconstruct the producer's completeness fact.
A nonzero expression-overflow scalar is representation-integrity evidence, not
an evaluator input to repair: the driver must refuse before evaluation and
before invocation, while parse-overflow evidence still crosses so callers can
inspect the incomplete input honestly.
