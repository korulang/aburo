---
type: belief
id: frag-terminal-chain-results-auto-mint
provenance: terminal chain disposition ruling, 2026-12-01
ts: 2026-12-01
tags: [aburo, bindings, chains, durable-memory, partial-programs]
---

An unbound terminal chain step that produces a non-void direct result receives automatic binding minting like a bare item result. The terminal result does not cross a pipe, so automatic minting does not violate the rule that dataflow through composition must be explicitly named. Treating terminal chain results differently from bare results would make invocation memory depend on incidental syntactic position and would weaken partial, incremental program composition.

The minted name should be deterministic, invocation-derived, and semantic rather than random or opaque. Exact spelling, collision behavior, and visibility mechanics remain open. Automatic minting still does not erase the distinction between plain values and resource activations: plain values cross by value, while custodied resources remain behind bridge references. Invocation memory may record both without turning plain values into resources.

Open pressure: discard spelling, same-chain visibility, collision handling, and the exact plain-value memory representation remain unresolved. This belief would be wrong if terminal automatic minting creates enough noise or false authority to outweigh the incremental-composition benefit, but that must be measured against real session behavior.
