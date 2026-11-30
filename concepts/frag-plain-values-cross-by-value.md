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
