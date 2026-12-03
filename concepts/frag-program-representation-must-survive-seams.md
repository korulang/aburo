---
type: belief
id: frag-program-representation-must-survive-seams
provenance: tracer architecture discussion and SPEC §15.0 ruling, 2026-11-30
ts: 2026-11-30
tags: [aburo, metaprogramming, program-representation, provenance, architecture]
---

Aburo must not build its runtime as a one-way shredder. Parse evidence, lowering, execution input, and any later first-class program values form a chain of representations, and each seam must consciously preserve, transform, or account for source structure, token/trivia evidence, and provenance. Information required for introspection, surgical transformation, or byte-identical rendering cannot be discarded merely because the first evaluator does not need it.

The ruling is architectural rather than an admission of unconstrained self-modifying execution. Lisp-like power requires programs manipulable as first-class data, while Koru's byte-identical round-trip pressure requires lossless source evidence. The safe long-term shape is explicit and capability-controlled transformation machinery, not ambient mutation of a live execution structure. The near-term consequence is narrower and harder: lowering must not destroy what future program manipulation will need.

Open pressure: exact representation boundaries are unresolved. Parse evidence is not execution input, execution input is not a first-class program value, and neither is automatically a lossless syntax tree. The belief would be wrong if byte-identical reconstruction proves unnecessary, or if a separate lossless representation can be reconstructed cheaply without constraining these seams. Until measured otherwise, the conservative architectural ruling stands.


Effect-arm carriage measured 2026-12-02: canonical mixed effect/outcome protocols expose exactly why representation cannot stop at node ownership. Parse evidence already carries effect kind versus terminal outcome kind, exact arm name/payload/body provenance, ownership, and body-chain input rows, while lowering carried only node arm indices and resolution arm halves. That is sufficient for the first structural connectivity oracle but insufficient for downstream consumers to know what kind of arm those indices denote without reparsing source. The missing seam is not activation semantics and not a richer value model; it is mechanical carriage of parse-owned arm metadata across lowering. This sharpens the belief: preservation must include classifier/metadata rows even when the nearest evaluator vertical only needs connectivity.

Measured 2026-12-03 in the AoC 2015 Day 1 byte-stream lane: arm-body chain ownership is still not surviving the seam completely. A terminal arm body shaped as `print-int(...) |> print-int(...)` parsed and lowered far enough to reach contract derivation, but derivation refused before invocation with lane-internal class 23 because the producer join scanned backward for an armless schedule row and no longer joined the terminal arm to the byte producer. Removing the chained tail, while keeping the same terminal print capability and puzzle core, turned the same oracle green. The belief sharpens: representation preservation must include chain-step ownership sufficient for producer derivation, not only first arm-body invocation ownership. Until that carriage exists, multi-step terminal print chains are an unsupported topology to report loudly, not a composition shape oracle authors should route around silently.
