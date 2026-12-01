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

Evolved 2026-11-30: bridge references are not durable reincarnation tickets for resources. The bridge does not generically persist or reconstitute intrinsic activation state: a file handle, socket, process, or connection remains a live host capability. Serialization is opaque authority within the issuing bridge's lifetime, scope, and policy; bridge/process death invalidates or tombstones the reference. Durable audit logs and provenance may survive as evidence, but evidence is not resource restoration. Domain-specific checkpointing or reacquisition must be explicit capability behavior rather than a hidden generic persistence promise.

Evolved 2026-11-30: the bridge/grammar relationship is one-to-many. One bridge may serve multiple runtime attachments, each with its own active grammar/vocabulary profile, but grammar shapes expression rather than rooting enforcement. Dispatch authority belongs to bridge policy and reference custody: guessed, copied, scraped, serialized, or crafted verb names and references must not create authority outside the attachment's rights. The same evolution narrows the implementation substrate lesson: `std/store` is evidence for drain discipline — canonical dischargers, explicit drain behavior, deterministic ordering, refusals, and teardown evidence — not the literal heterogeneous activation registry of the bridge.

Evolved 2026-12-01 by the bridge-seam probe over the green evaluator decision record: registration-derived dynamic dispatch already exists in the Koru substrate, but wire-driven dispatch is not the Aburo membrane. The membrane must ingest evaluator decision envelopes and return receipts; it must not receive turn source as authority, reparse invocations, or inherit the legacy interpreter's session-binding machinery. This sharpens the membrane boundary rather than widening evaluation: capability execution remains bridge-owned, while evaluation remains decision-only. The first blocking representation question is the receipt/denotation plane — plain values versus opaque bridge references — because an envelope membrane cannot honestly hand a producer result into the next capability until that representation is ruled.
