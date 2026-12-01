---
type: belief
id: frag-field-access-is-structure-never-selection
provenance: field-access execution-input measurement and oracle, 2026-12-02
ts: 2026-12-02
tags: [aburo, lowering, execution-input, field-access, evaluator, architecture]
---

Field access through a binding (`consume(value: p.floor)`, SPEC §10.1) is
structural composition evidence at the execution-input seam, and nothing
more. Measured against the landed lowering: the typed kind (3), the
whole-path provenance span, and the base reference resolution edge already
cross because the resolution join consumes the parse-projected base reference
span inside the access — the join never sees the path. What execution input
must additionally carry is exactly the access structure itself: first field
segment provenance and the access depth count. Selecting the field VALUE out
of the base denotation is never lowering's or the structural evaluator's
fact: it is value-model/bridge semantics, and no honest pin may invent it.

The depth count is the honesty gate, not decoration. Parse evidence projects
only the first field segment span plus the total count; per-segment spans
for depth-2+ tails are unprojected parse-surface pressure. An execution
input carrying count>1 tells its consumer that the carried per-segment
evidence is incomplete, so the consumer can refuse or defer rather than
silently evaluate a prefix. A count column that exists is what makes partial
evidence honest; without it partial and complete evidence are
indistinguishable.

The measured anti-pin is the silent pass-through. Before the schema lands,
the evaluator dispatches a field-access argument with denotation -1 and zero
failures — evidence indistinguishable from an unpinned non-reference value,
dropping structure lowering already carries (the resolved base) and the
entire access. Honest consumption without a value-model ruling has a precise
ceiling: resolve the base denotation and carry the access as opaque
structural composition (base token plus exact field spans plus depth). That
ceiling is structural and pinnable; anything above it is selection and waits
on the SPEC §10 value-model ruling.

The belief would be wrong if a contract-carrying vertical measures that
field selection is bridge-dispatch behavior rather than value-model
semantics, or if punctuation recoverability arguments fail for depth-1 dot
positions (currently structurally determined by the carried reference and
field spans, so dots are deliberately not execution input).
