---
type: belief
id: frag-lowering-carries-disposition-never-value
provenance: lowering oracle encoding for tracer vertical 003, 2026-12-01
ts: 2026-12-01
tags: [aburo, lowering, execution-input, bindings, architecture]
---

Execution input carries structural facts and structural edges, never facts
lowering cannot own. A lowered schedule node's binding kind — explicit alias
versus no explicit runtime binding — is source structure. Complete-program
mode has no automatic language-visible semantic minting, and bridge result
memory/opaque references are downstream evidence. Whether a result is void or
whether an unbound non-void terminal result is admitted is capability-contract
or validation knowledge, and lowering must never know it. Likewise the
reference-resolution edge in execution input joins a reference occurrence to
its introducing invocation row and introduction span — a structural fact about
composition — and never a value, a bridge reference, a minted name, or a
custody fact, none of which exist at that seam.

This is what keeps the record honest: the absence of value, reference, minted
name, and dispatch fields from the execution-input schema is not a missing
feature, it is the boundary. An evaluator that needs void-ness reads the
contract at dispatch time; an evaluator that needs the value resolves the edge
against the runtime environment. Putting either fact into lowering output
would make lowering depend on bridge vocabulary — the exact inversion the
seam map forbids.

Open pressure: whether explicit discard needs a third binding-kind encoding
once `: _` is ruled, whether unbound non-void terminal results are admitted or
refused, and whether unresolved external references
(prior-turn or sibling bindings) belong in the same edge table or a different
one — the vertical-003 oracle pins only the chain-local edge. The belief
would be wrong if dispatch-time refinement turns out to need information the
structural policy cannot express, but that must be measured against a real
contract-carrying vertical.

Evolved 2026-12-01 after Lars corrected the minting regime: bridge reference names are always opaque, complete-program runtime bindings are explicit source facts, and semantic minting is deferred interactive/session work layered over opaque references. The structural-boundary belief survives; the earlier automatic-mint disposition example does not.
