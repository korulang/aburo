---
type: belief
id: frag-mutable-state-is-generation-independent
provenance: evaluator state/arithmetic evidence design, 2026-12-03
ts: 2026-12-03
tags: [aburo, evaluator, capture, store, mutable-state, activation]
---

Capture cells and stores are evaluator-owned mutable evidence keyed by the
static state-root introduction node alone — never by the `(node,
generation)` activation instance key. Bindings and receipts are
generation-keyed because each activation's invocation is a distinct causal
event; a mutable container is the opposite shape, one cell whose purpose is
to accumulate across causal events. Generation-keying the cells would
require a cross-generation merge rule no ruled surface contains.

Visibility is derived from the sequential instance scan, not ruled
separately: a write is visible to every later instance in dispatch-decision
order, including later generations and the terminal outcome body. One update
block is one atomic simultaneous assignment — right-hand sides **and**
write-target computations both read the pre-update snapshot, then all
stores apply; a read-phase failure applies zero writes. Mutation is
permanent once applied: there is no rollback, because cancellation operates
on future instances and the block is already the atomic unit.

Open pressure: nested-control instance expansion ordering is deliberately
unpinned (L07 pressures it); cancellation semantics per C-046 may evolve
the permanence reading, but only as a ruled semantic fork, never an
implementation detail. The belief would be wrong if a future concurrent or
interleaved activation model makes scan-order visibility underdetermined —
at that point ordering needs its own ruling before state semantics can be
derived.

Evolved 2026-12-09 by the driver-stream insertion oracle (L08S-001): insertion
across streaming admissions is exactly the generation-independence shape —
each delivery generation inserts into the same static-rooted store, and the
terminal body reads `.count` metadata accumulated across every generation,
never a per-generation cell. The oracle's live count 2 after two admissions
is the measured evidence. The same measurement sharpens block atomicity for
insertions: one insertion block is one atomic ROW, not one atomic write. All
field writes of one insertion share a single target row — the live count at
the pre-update snapshot — and the count advances exactly once per block, at
application. An implementation that lets write-target computation consume
per-write staging order scatters one row's fields across consecutive rows
(measured: count 4 where 2 was true), which is the same class of error as
reading post-update RHS values would be for capture writes — the block is
the unit, and nothing inside it may observe its own partial application.

Evolved 2026-12-04 by the AoC 2015 day17 native oracle: insertion field
ownership is nominal in the target store declaration, never positional in the
insertion block. The written order of fields inside `insert(store)` is program
order only; each field name resolves to the declared store slot before unified
write evidence is carried. Treating the written ordinal as the slot is correct
only by coincidence when insertion order matches declaration order, and it
misleads every later indexed-row read of the same generation-independent
store.

Evolved 2026-12-10 by the multi-field capture seeding lane: boot seeding is
per-field, all-or-nothing per root. A capture seed is not one value per
capture — it is one evidence row per declared field (owner, written-order
ordinal, expression tree), and boot writes each field's value at
base+ordinal exactly once, before the first scan instance, generationless
like every other state cell. The first-field-only projection was a slice
boundary mistaken for semantics: reads of non-first seeds then observed
zero, which is indistinguishable from a legitimately seeded zero — the worst
failure shape for generation-independent state, because the lie persists
across every generation. The all-or-nothing discipline is the same atomicity
reading as the update block: a half-seeded capture must never be observable,
so any failed seed expression leaves the root unseeded and dependent reads
fail loudly rather than accumulating on a partial plane.
