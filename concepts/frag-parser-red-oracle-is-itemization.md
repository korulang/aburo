---
type: belief
id: frag-parser-red-oracle-is-itemization
provenance: parser-red conformance contest, 2026-11-30
ts: 2026-11-30
tags: [aburo, parser, conformance, oracle, koru]
---

A parser conformance green is meaningful only at the oracle grain it measures. A strict recognizer can honestly accept or refuse exact ruled Aburo pressure shapes while still failing the language's real parser contract: sibling itemization records, source spans, arm ownership, partial boundaries, and per-item recovery. Those two truths must remain separate; a narrow recognition pass must never be narrated as parser conformance.

The irreducible why is that Aburo parses partial programs for live sessions. Strict whole-input PEG success is a useful substrate measurement, but the language oracle begins where malformed or incomplete items coexist with later siblings. Upstream strictness is therefore not the enemy and must not be weakened; the missing Aburo layer sits above it, while upstream gaps are commissioned only where the substrate itself cannot express the needed honest evidence.

Measured span-red 2026-11-30: the upstream substrate does not yet expose even successful-parse evidence at the grain Aburo needs. A node graph is constructed internally, but the success arm receives only precomputed `render`/`depth`/`leaf`/`text` projections, not the traversable `tag`/`kids` tree; nodes carry no byte `start`/`end`; terminal leaves are text-only; and the internal parse-error byte `pos` is dropped in favor of line/column plus expected/found. That measurement sharpens the boundary rather than moving it: span-bearing parse evidence is an upstream commission, while itemization, recovery, and partial-session meaning remain Aburo's layer above strict whole-input parsing.

Measured semantic-parse-red 2026-11-30 after the span commission landed: upstream ordered children and byte spans are now sufficient in principle, but sufficiency does not survive a grammar that throws evidence away. The current Aburo line grammar consumes bindings, recursive tails, arm payloads, and handler bodies and then collapses them with `-> c`/`-> h`; its flat terminals also conflate verb, colon/binding-name, and arm-kind/branch-name boundaries. Separately, the itemizer computes sibling spans and refusal counts only to print them, returning void rather than consumable machine records. The durable ruling is sharper than "span trees are enough": semantic projection requires both structure-preserving grammar and a machine-consumable itemization surface; a green span substrate must not be narrated as semantic parse capability.

This belief would be wrong if acceptance/refusal alone were sufficient for agents to inspect boundary ownership and recovery, or if partial-session behavior had to be smuggled into the strict upstream parser rather than layered explicitly.
