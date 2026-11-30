---
type: belief
id: frag-resource-bridge-is-multi-runtime-capability-membrane
provenance: shared-runtime resource bridge discussion, 2026-11-30
ts: 2026-11-30
tags: [aburo, resource-bridge, capability-security, sandbox, multi-runtime]
---

The resource bridge is not an Aburo-private implementation detail. It is a multi-runtime capability membrane: multiple Aburo runtimes, compiled Koru, Lua, Python, or other embeddings may connect to the same bridge and cooperate through explicit capabilities. This makes the bridge both a composition substrate and a sandbox boundary.

The consequence is architectural: runtime-internal pointers must never cross the bridge boundary. Cross-runtime transfer must use opaque bridge references under explicit custody, serialization, revocation, lifetime, and authority rules. A serialized reference is not mere data; it is delegated capability and must be treated with capability-security discipline.

Open pressure: the exact bridge registration model, reference format, custody transfer protocol, conflict resolution, and embedding APIs are unresolved. This belief would be wrong if the bridge is intentionally single-runtime or if cross-runtime resource sharing is ruled out. Until then, multi-runtime cooperation is a north-star constraint on bridge redesign.

Evolved 2026-11-30: the membrane's contents are not uniform objects. Plain immutable values cross by value/serialization and do not become resources merely because they cross a runtime boundary. Custodied or capability-bearing entities live in the bridge as first-class resource activations with contract state machines, phantom obligations, transition history, provenance, and lifecycle metadata. Idle expiration, memory-pressure eviction, and auto-discharge may exist as explicit bridge/operator policies, but they are never hidden language semantics: they must respect contracts, preserve evidence, and make later use produce machine-inspectable custody failure rather than fabricated success.
