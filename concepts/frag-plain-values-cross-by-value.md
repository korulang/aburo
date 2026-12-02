---
type: belief
id: frag-plain-values-cross-by-value
provenance: resource bridge value-plane ruling, 2026-11-30
ts: 2026-11-30
tags: [aburo, resource-bridge, values, serialization, capability-security]
---

Plain immutable values are not bridge resources. Integers, booleans, characters, immutable text, and immutable data structures cross runtime boundaries by value or ordinary serialization. They may be interned, shared, or otherwise optimized internally, but semantically they are copied data rather than custodied authority.

This separation is necessary for a capability membrane. If every number or string becomes a bridge reference, the bridge degenerates into a universal object heap and every trivial value carries artificial custody, lifetime, revocation, and authority questions. References should mean non-copyable or capability-bearing world entities: files, sockets, transactions, connections, stateful host objects, and similar resources.

Open pressure: the exact immutable data model and serialization boundaries are unresolved, especially large text and future structured values. This belief would be wrong if uniform reference representation proves simpler without harming capability discipline, but that must be measured rather than assumed.

Evolved 2026-12-02: the first ruled source-literal slice is plain non-negative integer terminals in invocation arguments. Their parse evidence is a distinct literal kind with exact source span and no binding-reference span; lowering carries that structure only, and evaluation interprets the exact digit span into an inline plain-int denotation tagged membrane kind 1. This narrow literal carriage does not create negative literals, expression grammar, text, floats, overflow policy, or a general value model, and it does not make lowering own values. Receipt-backed references remain opaque at evaluation until receipt kind evidence crosses that seam; literal kind knowledge must not be extrapolated backward into reference custody or typing.


Driver-integrated confirmation, 2026-12-02: integer literals are not merely evaluator-local denotations. Through the real complete-program driver loop, `consume(value: 777)` reaches a registered capability as an ordered dense plain-int input row and returns `778`; `combine(a: 1, b: 2)` preserves argument ordering and returns `12`. This widens the evidence from parse/evaluator carriage to runtime execution while keeping the same narrow boundary: unsigned decimal terminals only, with no negative literals, text, overflow ruling, expression grammar, or general value model.
