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

Open questions: the public spellings of those manifest fields are unruled, and
effectful registered tors currently fail ordinal-registry compilation before a
manifest can even be served from a runnable probe. Those are substrate gaps to
fix or pin in Koru, not reasons for Aburo to invent ordinals.
