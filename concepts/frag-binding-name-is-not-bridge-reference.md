---
type: belief
id: frag-binding-name-is-not-bridge-reference
provenance: direct-binding tracer ruling, 2026-11-30
ts: 2026-11-30
tags: [aburo, bindings, bridge-references, durable-memory, runtime]
---

A binding name and a bridge reference are different kinds of thing. A binding is language-visible ergonomic access in one runtime's environment. A bridge reference is opaque bridge-owned identity or custody memory for a result or resource. Confusing them makes the bridge dependent on surface naming and makes durable memory conditional on syntax.

An explicit `: name` binding suppresses the automatic minted binding name for that invocation result. It does not suppress the bridge-owned result record, custody state, provenance, or reference/handle. Bare unnamed invocations still need automatic binding minting so their results remain reachable; explicitly named invocations do not need a second ergonomic name for the same result.

Open pressure: the exact reference representation, serialization behavior, lifetime, revocation, and relationship to plain values are unresolved. This belief would be wrong if bridge memory truly requires canonical names rather than references, or if cross-runtime sharing can be honest without a bridge-owned identity layer.
