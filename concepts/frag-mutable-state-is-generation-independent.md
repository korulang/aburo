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
