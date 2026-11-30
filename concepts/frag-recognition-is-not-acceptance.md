---
type: belief
id: frag-recognition-is-not-acceptance
provenance: typed argument interior slice for tracer vertical 003, 2026-11-30
ts: 2026-11-30
tags: [aburo, parser, refusal-class, arguments, evidence, spec-12]
---

Grammatical recognition and language legality are different seams, and a ruled-illegal shape should be *recognized* by the strict grammar precisely so that its refusal is machine-distinct from structural noise. When the argument-interior grammar was flat, `consume(value: other-verb(p))` and `123nonsense` produced byte-identical evidence — both "malformed structure" — and no downstream seam could teach, route, or even perceive the difference between a deliberate language-shaped illegality and random noise. After the slice, the strict grammar recognizes the nested shape as structure (argnest), the parse projection's legality gate suppresses every executable row for it, and the evidence tuples diverge: nested is malformed=0/invocations=0, noise is malformed=1/invocations=0.

The irreducible why is that a refusal nobody can distinguish is a refusal nobody can implement honestly. §12 requires machine-inspectable failure classes; a class that exists only in prose does not exist. Collapsing illegality into malformation feels safer — the line is still refused — but it hides the boundary exactly where teaching and diagnostics need it most. The conservative-seeming move is the dishonest one.

Two open pressures measured in the same slice. First, PEG commitment narrows acceptance for typed-prefix argument text: once `label: word` matches, trailing bytes cannot fall back to the flat alternative, so `use(a: binding.a)` and `echo(text: hello world)` now refuse where the flat placeholder accepted them as opaque text. Field access is a spec-ruled node kind; the honest closure is typing it, never rewidening the fallback. Second, the divergent tuple is only a minimal witness — the class boundary is inferable, not citable. A dedicated refusal-class row in the projection is what the §12 failure-vocabulary ruling should land; the tuple must not be allowed to harden into the vocabulary by accident.

This belief would be wrong if downstream consumers genuinely cannot act on refusal classes — if no teaching, routing, or diagnostic surface ever distinguishes deliberate illegality from noise. The executable home is `capabilities/execution-red/nested_invocation_refusal.k` plus the legality gate in `src/parse_api.k`.
