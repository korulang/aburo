---
type: belief
id: frag-alias-introduction-is-not-chain-head-privilege
provenance: arm-body chain lowering oracle measurement, 2026-12-02
ts: 2026-12-02
tags: [aburo, parser, strict-grammar, binding, chains, arms]
---

Explicit alias introduction is general chain structure, not a chain-head
privilege. SPEC §6.1 scopes bindings along the continuation chain according
to composition structure — nothing in the language contract restricts
`: name` to the first invocation of a chain or excludes it from outcome arm
bodies. A mid-chain step that produces a value the next step references is
the same composition fact whether it sits at the head, in the tail, or
inside an arm body.

Measured 2026-12-02 against the arm-body chain vertical (`fetch-user()` /
`| found user |> normalize(value: user): n |> inspect(value: n)`): the
strict grammar slice in src/itemizer.k does not yet carry this generality.
Its `tail` and `armbody` productions continue only with `pipe call` — never
`pipe call bindsep binding` — so a `: n` on any non-leading step is
malformed structure. The boundary is exactly the production pair, not arm
machinery: the alias-less arm-body chain `| found user |> normalize(value:
user) |> inspect(value: user)` parses clean with correct ordered step rows
(0,0,1 in-arm), while the same chain with `: n` is malformed=1, and even
the armless `produce(): p |> consume(value: p): c |> inspect(value: c)` is
malformed=1. The gap is missing parse evidence in the strict grammar slice
— not lowering behavior (whose ownership/edge/resolution schema already
expresses the vertical) and not surface schema.

The irreducible why: if alias introduction remains chain-head-only by
accident of grammar growth rather than by ruling, the slice boundary
hardens into language semantics by default. Composition pressure decides
where bindings are needed; the grammar must not decide it first. When the
slice widens, both `tail` and `armbody` carry the same bindsep/binding pair
the head already carries — widening the productions, never inventing a
second alias spelling.

Open pressure: whether a terminal alias inside an arm body interacts with
arm-payload shadowing or multi-arm scope is deliberately unpinned by the
oracle that measured this; the pin covers ownership, connectivity, ordered
steps, and the two resolution edges only. This belief would be wrong if a
ruling arrives that alias introduction genuinely is position-restricted —
for example if mid-chain binding is decided to be hidden dataflow — in
which case the oracle's expectation changes, not just the grammar.
