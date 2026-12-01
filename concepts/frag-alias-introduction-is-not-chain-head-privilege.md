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
strict grammar slice initially withheld this generality because its `tail`
and `armbody` productions continued only with `pipe call`. The alias-less
arm-body chain already parsed clean, while `: n` on any non-leading step
was malformed both inside and outside arms. That measured boundary was the
production pair, not arm machinery, lowering behavior, or surface schema.

The gap is now closed in implementation: strict tail and arm-body grammar
admit the same bindsep/binding pair after non-leading calls, and parse
evidence carries bindings per invocation row rather than once per line.
The important semantic sharpening is producer-local chain state: a binding
on an earlier invocation never excuses a later producer whose direct result
crosses a pipe unnamed. The consuming step carries the unbound-crossing
evidence because that is where hidden dataflow would occur. Step zero is
outside that refusal class: a root chain head has no same-chain producer,
and an arm-body head is payload evidence rather than hidden chain dataflow.

The irreducible why: if alias introduction remains chain-head-only by
accident of grammar growth rather than by ruling, the slice boundary
hardens into language semantics by default. Composition pressure decides
where bindings are needed; the grammar must not decide it first. Widening
the productions is therefore not a new alias spelling or a convenience
surface; it is the uniform application of explicit disposition to every
producer whose value crosses a pipe.

Measured again in the multi-argument carriage lane: the first chain-tail
probes omitted `: r` on the middle producer while expecting all three nodes
to lower and dispatch. That input could not isolate carriage at all, because
the independent producer-local unbound-crossing rule correctly refused the
chain. Correcting the probe to bind the middle result did not weaken the
carriage assertion; it made the probe measure the mechanism it named. A red
oracle must satisfy the semantic preconditions outside its target mechanism,
or its green implementation pressure becomes pressure to violate an
unrelated ruled boundary.

Open pressure: whether a terminal alias inside an arm body interacts with
arm-payload shadowing or multi-arm scope is deliberately unpinned by the
oracle that measured this; the pin covers ownership, connectivity, ordered
steps, and the two resolution edges only. This belief would be wrong if a
ruling arrives that alias introduction genuinely is position-restricted —
for example if mid-chain binding is decided to be hidden dataflow — in
which case the oracle's expectation changes, not just the grammar.
