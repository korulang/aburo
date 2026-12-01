---
type: belief
id: frag-terminal-chain-results-auto-mint
provenance: terminal chain disposition ruling corrected after unhandled-branch pressure, 2026-12-01
ts: 2026-12-01
tags: [aburo, bindings, chains, durable-memory, partial-programs, correction]
---

CORRECTED: the blanket claim that an unbound terminal chain result should receive automatic language-visible semantic minting was wrong for the complete-program nucleus. It centered the lazy direct-result case and missed the stronger unpredicted-outcome case: when `verb() | success |> ...` actually yields `failure Resource`, the resource exists whether or not the program predicted that branch. Treating naming as automatic runtime behavior would force the initial evaluator to solve dynamic outcome-dependent semantic naming before basic execution.

The corrected belief is a three-way separation. First, bridge reference names are always opaque custody/implementation identities. Second, complete-program runtime bindings are explicit source facts: if a result matters to the program, the program names it. Third, semantic minting is a future interactive/session layer over already-existing opaque references, not part of the AoC nucleus. Partial-program composition remains a north-star constraint, but it must not force premature semantic naming machinery into complete-program execution.

Unhandled outcome payloads are never optional memory. A resource produced by an unpredicted branch must still be captured behind an opaque bridge reference with custody, provenance, and unhandled-branch evidence, even though no language-visible binding is introduced. This belief would be wrong only if opaque references cannot support inspection, draining, and later semantic naming; that is a bridge-design failure to measure, not a reason to reintroduce implicit runtime binding names now.
