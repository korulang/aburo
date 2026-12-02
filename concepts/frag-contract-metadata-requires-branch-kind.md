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
scope now compiles, runs, and serves a manifest. Koru commit `1a383b5ef`
closes the metadata absence by serving branch `kind`, `outcome_ordinal`, and
`effect_ordinal` in scope manifests. Terminal ordinals count terminal branches
only, effect ordinals count effect declarations only, and `-1` is the existing
non-identity/anonymous sentinel. Those are now the served public spellings;
the remaining Aburo work is derivation over this evidence and loud refusal of
unsupported shapes, never positional inference.
Implementation confirmation, contract-derivation lane: Aburo now consumes
the served manifest inside the driver before evaluation. Derivation joins
lowering arm ownership/producer spelling and exact arm spelling to manifest
branch `kind` plus the capability-local ordinal planes; branch-array position
remains iteration order only. The measured reversed-arm vertical routes
payloadless ordinal 0 and integer ordinal 1 by identity, while effect
transport derives effect ordinal 0 and terminal ordinal 0 through the same
mechanism. Armed anonymous/direct `-1` outcome rows refuse before membrane
invocation, and non-integer or composite branch payloads refuse in the narrow
integer lane; neither is repaired by positional inference. Capability/field
vocabulary tables remain host execution-context input, and evaluator-level
seam controls still feed evaluator rows directly because derivation belongs
to the driver seam, not evaluation itself.
