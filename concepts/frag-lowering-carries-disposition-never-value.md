---
type: belief
id: frag-lowering-carries-disposition-never-value
provenance: lowering oracle encoding for tracer vertical 003, 2026-12-01
ts: 2026-12-01
tags: [aburo, lowering, execution-input, bindings, architecture]
---

Execution input carries structural policy and structural edges, never facts
lowering cannot own. A lowered schedule node's result disposition — automatic
mint versus explicit-alias suppression — is syntactic policy decided at
lowering and refined by contract at dispatch: whether a result is void is
capability-contract knowledge, and lowering must never know it. Likewise the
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

Open pressure: whether terminal void results need a distinct disposition
encoding once contracts exist, and whether unresolved external references
(prior-turn or sibling bindings) belong in the same edge table or a different
one — the vertical-003 oracle pins only the chain-local edge. The belief
would be wrong if dispatch-time refinement turns out to need information the
structural policy cannot express, but that must be measured against a real
contract-carrying vertical.
