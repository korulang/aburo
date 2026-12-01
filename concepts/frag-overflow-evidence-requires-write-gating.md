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

This belief would be wrong if a fixed table could prove that no consumer ever reads or writes through a clamped index — in practice the clamp exists precisely because such indexing is demanded — or if overflow rows were ruled non-evidence entirely, making silent absorption the intended semantic rather than a defect.
