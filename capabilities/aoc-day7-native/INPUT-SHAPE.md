# AoC 2015 Day 7 host/input boundary

The host fixture is input mechanics only. It parses instruction text, interns output wire names in definition order, and streams integer tuples. It does not evaluate gates, test readiness, sort dependencies, compute either answer, or choose the part-2 override value.

Rule tuple: negative one-hot operator tag, then nonnegative payload `pa | pb<<17 | outid<<34`. Tags: 1 identity, 2 AND, 4 OR, 8 LSHIFT, 16 RSHIFT, 32 NOT. Operands mirror the Koru reference encoding: even is literal `p/2`; odd is wire index `p/2`. Tag 768 carries naming metadata (part 1: output ids d,e,f,g,h,i in nine-bit lanes; part 2: ids a,b). Tag 1024 is end framing.

Aburo owns rule storage, wire rows (`bit0=resolved`, value in higher bits), readiness, all gate semantics, bounded fixpoint scans, the wire-a capture, wire-b override, and answer extraction. The lane uses capacity 340 because the measured part-2 contract has 339 rules/wires; rules and wires each use one packed i64 field so both stores fit the evaluator's 1024-cell state table (680 store cells plus capture state).

Current blocker evidence: direct compilation reaches contract derivation but fails before invocation with driver class 23. Lowering evidence for the flat single-loop part-one probe is `parse=0 refs=0 nodes=3 arms=11 exprs=172 writes=20`; one arm row is a zero-length phantom (`kind=0 name=0-0`) at the loop-done continuation, so contract validation cannot join branch evidence. This is a parser/lowering representation blocker, not a gate-semantics red.
