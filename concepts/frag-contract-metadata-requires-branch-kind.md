---
type: belief
id: frag-contract-metadata-requires-branch-kind
provenance: contract-metadata red lane, 2026-12-02
ts: 2026-12-02
tags: [aburo, koru-substrate, scope-manifest, outcomes, effects, contract-metadata]
---

Contract-routing metadata must be derived from registered contract evidence,
never reconstructed from a flattened branch array. A direct bare return and a
terminal outcome both occupy the same `branches` projection in today's Koru
scope manifest, and effect branches are extracted into that same projection
with their Koru `Branch.kind` dropped. Array position is therefore not a
terminal outcome ordinal in general: it is only a position in a mixed flat
vocabulary. Using it as an ordinal would manufacture a parallel contract table
inside the consumer, the exact fallback the seam exists to remove.

The minimum honest substrate evidence is branch kind plus the identity planes
the runtime already uses operationally: capability-local terminal outcome
ordinals for terminal rows and contract-owned effect identities for effect
rows. Resume shape and payload typing may matter later, but they do not
substitute for those identities. A consumer may impose a narrower integer-only
slice after reading that evidence; it may not widen the evidence by inference.

Evolved 2026-12-02: ordinal-registry compilation of effectful registered tors
was an additional blocker only at the first pin. The substrate then learned to
carry effect deliveries through typed ordinal dispatch; a host-probe effect
scope now compiles, runs, and serves a manifest. That advance sharpens rather
than removes the contract-metadata gap: the runnable manifest still renders
`tick` and `done` as adjacent flat rows with no kind or identity. The public
spellings of the missing fields remain unruled, and they are substrate facts to
expose, not names for Aburo to infer.
