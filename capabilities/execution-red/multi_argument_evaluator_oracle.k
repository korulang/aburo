// EVALUATOR-MULTIARG — execution-red oracle for evaluator dispatch-argument
// rows over multi-argument invocations, tracer shape
// `produce(): p |> consume(a: p, b: p)`.
//
// Question pressured: does evaluation emit one dispatch-argument row per
// typed argument of a dispatching node — each with its own contract-field
// spelling join, its own opaque denotation passage, its own access-base
// resolution — or does it keep the one-row-per-node moving cursor that was
// correct only for the single-row projection?
//
// Seam discipline is unchanged from the chain oracle: dispatch is
// bridge-owned, capability identity is a vocabulary row index resolved by
// spelling join, denotations are opaque i64 tokens carried uninspected, and
// vocabulary/receipts cross in as execution-context data. The harness
// supplies three abstract probe capabilities: `produce` (no fields),
// `consume` (fields a, b), `use` (field c), plus one direct-result receipt
// for the producer carrying token 777.
//
// Failure-scope ruling pinned, defended once: failure classes already exist
// per node (1 unknown verb, 2 unresolved reference, 3 contract-field
// mismatch). With multiple argument rows the honest reading is per-ROW
// checking with node-level effect: ANY argument row of the node whose
// reference/access base is unresolved fails the node class 2; ANY row whose
// label joins no contract field fails it class 3. This invents no new
// class — it extends the existing check's scope to the evidence that now
// exists. An implementation that examines only the first (or only the last)
// row of a multi-argument node is exactly the wrongness this oracle
// discriminates.
//
// Measured baseline (2026-12-02, this session): lowering drops or strands
// every argument row past the first of a multi-argument invocation, so the
// evaluator inherits incomplete execution input. Every red this file
// measures while the lowering oracle is red is classified MISSING
// IMPLEMENTATION with upstream inheritance noted — the lowering red must be
// read first. All columns pinned here already exist in the evaluator record,
// so this file compiles today. These expects must not be weakened to green
// the board.
//~ run
//~ expect: PASS EVAL-MARG-001 two-dispatch-argument-rows dargcount=2 owner=dispatch1 fieldrows=0,1 denotations=777,777
//~ expect: PASS EVAL-MARG-002 chain-tail-alignment dargcount=3 owners=1,1,2 tail-fieldrow=2
//~ expect: PASS EVAL-MARG-003 unresolved-second-argument-fails node1-class2 dispatchcount=1
//~ expect: PASS EVAL-MARG-004 unresolved-first-argument-fails node1-class2 dispatchcount=1
//~ expect: PASS EVAL-MARG-005 field-mismatch-second-position node1-class3 dispatchcount=1
//~ expect: PASS EVAL-MARG-006 access-base-per-row kind3-row0-base777-then-plain-row1

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/evaluator
import std/io

// Vocabulary context: produce=0..7 consume=7..14 use=14..17 inside
// "produceconsumeuse". consume carries contract fields a (global row 0) and
// b (global row 1); use carries c (global row 2) inside "abc".
tor capnamestarts-t { } -> [8]i64
capnamestarts-t -> [8]i64{ 0, 7, 14, 0, 0, 0, 0, 0 }

tor capnameends-t { } -> [8]i64
capnameends-t -> [8]i64{ 7, 14, 17, 0, 0, 0, 0, 0 }

tor capfieldbase-t { } -> [8]i64
capfieldbase-t -> [8]i64{ 0, 0, 2, 0, 0, 0, 0, 0 }

tor capfieldcounts-t { } -> [8]i64
capfieldcounts-t -> [8]i64{ 0, 2, 1, 0, 0, 0, 0, 0 }

tor fieldnamestarts-t { } -> [8]i64
fieldnamestarts-t -> [8]i64{ 0, 1, 2, 0, 0, 0, 0, 0 }

tor fieldnameends-t { } -> [8]i64
fieldnameends-t -> [8]i64{ 1, 2, 3, 0, 0, 0, 0, 0 }

tor receiptnodes-t { } -> [64]i64
receiptnodes-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptdenotations-t { } -> [64]i64
receiptdenotations-t -> [64]i64{ 777, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptoutcomes-direct-t { } -> [64]i64
receiptoutcomes-direct-t -> [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor armoutcomes-none-t { } -> [32]i64
armoutcomes-none-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

// EVAL-MARG-001 — the tracer dispatches both nodes; the consumer's dispatch
// carries TWO argument rows in source order. Row 0 joins label a to global
// contract field row 0 and carries the resolved opaque token 777; row 1
// joins label b to global field row 1 with the same independent resolution
// edge — two rows, two joins, two passages.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz1a |> acteval-armeffects-none-t(): an1a |> acteval-receiptactivations-none-t(): rn1a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(a: p, b: p)", mode: 0, captext: "produceconsumeuse", capcount: 3, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "abc", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz1a, deliveryeffects: dz1a, deliveryordinals: dz1a, deliverydenotations: dz1a, deliverytags: dz1a, armeffects: an1a, receiptactivations: rn1a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an1a, staterootkinds: an1a, storecapacities: an1a, staterootfieldcounts: an1a, staterootseedexprs: an1a, expropers: rn1a, exprlefts: rn1a, exprrights: rn1a, exprleafkinds: rn1a, exprleafstarts: rn1a, exprleafends: rn1a, exprleafroots: rn1a, exprleafslots: rn1a, exprleafindexexprs: rn1a, writenodes: rn1a, writeordinals: rn1a, writeroots: rn1a, writepathkinds: rn1a, writepathslots: rn1a, writeindexexprs: rn1a, writerhsexprs: rn1a, writeblocks: rn1a): e
|> if(e.dispatchcount == 2 and e.dargcount == 2 and e.dargdispatch[0] == 1 and e.dargdispatch[1] == 1 and e.dargfieldrows[0] == 0 and e.dargfieldrows[1] == 1 and e.dargdenotations[0] == 777 and e.dargdenotations[1] == 777 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-MARG-001 two-dispatch-argument-rows dargcount=2 owner=dispatch1 fieldrows=0,1 denotations=777,777")
    | else |> std/io:print.ln("RED EVAL-MARG-001 two-dispatch-argument-rows-absent-or-wrong")

// EVAL-MARG-002 — chain-tail alignment: the middle invocation's two rows are
// owned by dispatch 1 and the tail invocation's row by dispatch 2. A
// one-row-per-node cursor strands the tail row behind the unconsumed middle
// rows exactly as in lowering; ownership-aware carriage carries all three.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz2a |> acteval-armeffects-none-t(): an2a |> acteval-receiptactivations-none-t(): rn2a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(a: p, b: p): r |> use(c: p)", mode: 0, captext: "produceconsumeuse", capcount: 3, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "abc", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz2a, deliveryeffects: dz2a, deliveryordinals: dz2a, deliverydenotations: dz2a, deliverytags: dz2a, armeffects: an2a, receiptactivations: rn2a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an2a, staterootkinds: an2a, storecapacities: an2a, staterootfieldcounts: an2a, staterootseedexprs: an2a, expropers: rn2a, exprlefts: rn2a, exprrights: rn2a, exprleafkinds: rn2a, exprleafstarts: rn2a, exprleafends: rn2a, exprleafroots: rn2a, exprleafslots: rn2a, exprleafindexexprs: rn2a, writenodes: rn2a, writeordinals: rn2a, writeroots: rn2a, writepathkinds: rn2a, writepathslots: rn2a, writeindexexprs: rn2a, writerhsexprs: rn2a, writeblocks: rn2a): e
|> if(e.dispatchcount == 3 and e.dargcount == 3 and e.dargdispatch[0] == 1 and e.dargdispatch[1] == 1 and e.dargdispatch[2] == 2 and e.dargfieldrows[2] == 2 and e.dargdenotations[2] == 777 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-MARG-002 chain-tail-alignment dargcount=3 owners=1,1,2 tail-fieldrow=2")
    | else |> std/io:print.ln("RED EVAL-MARG-002 chain-tail-dispatch-rows-misaligned")

// EVAL-MARG-003 — unresolved reference in the SECOND argument position:
// `missing` has no introducing invocation, so the consumer node fails class
// 2 and never dispatches; the producer is unaffected. This is the
// discriminating probe against first-row-only checking.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz3a |> acteval-armeffects-none-t(): an3a |> acteval-receiptactivations-none-t(): rn3a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(a: p, b: missing)", mode: 0, captext: "produceconsumeuse", capcount: 3, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "abc", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz3a, deliveryeffects: dz3a, deliveryordinals: dz3a, deliverydenotations: dz3a, deliverytags: dz3a, armeffects: an3a, receiptactivations: rn3a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an3a, staterootkinds: an3a, storecapacities: an3a, staterootfieldcounts: an3a, staterootseedexprs: an3a, expropers: rn3a, exprlefts: rn3a, exprrights: rn3a, exprleafkinds: rn3a, exprleafstarts: rn3a, exprleafends: rn3a, exprleafroots: rn3a, exprleafslots: rn3a, exprleafindexexprs: rn3a, writenodes: rn3a, writeordinals: rn3a, writeroots: rn3a, writepathkinds: rn3a, writepathslots: rn3a, writeindexexprs: rn3a, writerhsexprs: rn3a, writeblocks: rn3a): e
|> if(e.dispatchcount == 1 and e.dispatchnodes[0] == 0 and e.failurecount == 1 and e.failurenodes[0] == 1 and e.failureclasses[0] == 2)
    | then |> std/io:print.ln("PASS EVAL-MARG-003 unresolved-second-argument-fails node1-class2 dispatchcount=1")
    | else |> std/io:print.ln("RED EVAL-MARG-003 unresolved-second-argument-missed-or-misclassified")

// EVAL-MARG-004 — unresolved reference in the FIRST position with the second
// resolved: symmetric negative. The same class 2 at the same node; the
// resolved sibling row does not rescue the node and the unresolved row does
// not erase the sibling's evidence.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz4a |> acteval-armeffects-none-t(): an4a |> acteval-receiptactivations-none-t(): rn4a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(a: missing, b: p)", mode: 0, captext: "produceconsumeuse", capcount: 3, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "abc", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz4a, deliveryeffects: dz4a, deliveryordinals: dz4a, deliverydenotations: dz4a, deliverytags: dz4a, armeffects: an4a, receiptactivations: rn4a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an4a, staterootkinds: an4a, storecapacities: an4a, staterootfieldcounts: an4a, staterootseedexprs: an4a, expropers: rn4a, exprlefts: rn4a, exprrights: rn4a, exprleafkinds: rn4a, exprleafstarts: rn4a, exprleafends: rn4a, exprleafroots: rn4a, exprleafslots: rn4a, exprleafindexexprs: rn4a, writenodes: rn4a, writeordinals: rn4a, writeroots: rn4a, writepathkinds: rn4a, writepathslots: rn4a, writeindexexprs: rn4a, writerhsexprs: rn4a, writeblocks: rn4a): e
|> if(e.dispatchcount == 1 and e.failurecount == 1 and e.failurenodes[0] == 1 and e.failureclasses[0] == 2)
    | then |> std/io:print.ln("PASS EVAL-MARG-004 unresolved-first-argument-fails node1-class2 dispatchcount=1")
    | else |> std/io:print.ln("RED EVAL-MARG-004 unresolved-first-argument-missed-or-misclassified")

// EVAL-MARG-005 — contract-field mismatch in the second position: label q
// joins no field row of consume, so the node fails class 3 even though the
// first row's join is clean.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz5a |> acteval-armeffects-none-t(): an5a |> acteval-receiptactivations-none-t(): rn5a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(a: p, q: p)", mode: 0, captext: "produceconsumeuse", capcount: 3, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "abc", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz5a, deliveryeffects: dz5a, deliveryordinals: dz5a, deliverydenotations: dz5a, deliverytags: dz5a, armeffects: an5a, receiptactivations: rn5a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an5a, staterootkinds: an5a, storecapacities: an5a, staterootfieldcounts: an5a, staterootseedexprs: an5a, expropers: rn5a, exprlefts: rn5a, exprrights: rn5a, exprleafkinds: rn5a, exprleafstarts: rn5a, exprleafends: rn5a, exprleafroots: rn5a, exprleafslots: rn5a, exprleafindexexprs: rn5a, writenodes: rn5a, writeordinals: rn5a, writeroots: rn5a, writepathkinds: rn5a, writepathslots: rn5a, writeindexexprs: rn5a, writerhsexprs: rn5a, writeblocks: rn5a): e
|> if(e.dispatchcount == 1 and e.failurecount == 1 and e.failurenodes[0] == 1 and e.failureclasses[0] == 3)
    | then |> std/io:print.ln("PASS EVAL-MARG-005 field-mismatch-second-position node1-class3 dispatchcount=1")
    | else |> std/io:print.ln("RED EVAL-MARG-005 field-mismatch-second-position-missed-or-misclassified")

// EVAL-MARG-006 — kind-3 access structure in row 0 beside a plain reference
// in row 1: the access base resolves through exactly the plain-reference
// path and carries the opaque base token 777 with first-field provenance
// 29..34 and depth 1; the flattened direct-value denotation stays -1 because
// no selected field value exists at this seam. Row 1 is the plain row:
// base -1, count 0, denotation 777. No field selection, denotation
// inspection, or contract typing occurs.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz6a |> acteval-armeffects-none-t(): an6a |> acteval-receiptactivations-none-t(): rn6a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(a: p.floor, b: p)", mode: 0, captext: "produceconsumeuse", capcount: 3, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "abc", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz6a, deliveryeffects: dz6a, deliveryordinals: dz6a, deliverydenotations: dz6a, deliverytags: dz6a, armeffects: an6a, receiptactivations: rn6a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an6a, staterootkinds: an6a, storecapacities: an6a, staterootfieldcounts: an6a, staterootseedexprs: an6a, expropers: rn6a, exprlefts: rn6a, exprrights: rn6a, exprleafkinds: rn6a, exprleafstarts: rn6a, exprleafends: rn6a, exprleafroots: rn6a, exprleafslots: rn6a, exprleafindexexprs: rn6a, writenodes: rn6a, writeordinals: rn6a, writeroots: rn6a, writepathkinds: rn6a, writepathslots: rn6a, writeindexexprs: rn6a, writerhsexprs: rn6a, writeblocks: rn6a): e
|> if(e.dargcount == 2 and e.dargdispatch[0] == 1 and e.dargdispatch[1] == 1 and e.dargaccessbasedenotations[0] == 777 and e.dargaccessfieldstarts[0] == 29 and e.dargaccessfieldends[0] == 34 and e.dargaccessfieldcounts[0] == 1 and e.dargdenotations[0] == -1 and e.dargaccessbasedenotations[1] == -1 and e.dargaccessfieldcounts[1] == 0 and e.dargdenotations[1] == 777 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-MARG-006 access-base-per-row kind3-row0-base777-then-plain-row1")
    | else |> std/io:print.ln("RED EVAL-MARG-006 mixed-kind-dispatch-rows-wrong")


// Activationless migration context — schema-migration constant rows for the
// generation-keyed evaluator surface. Every delivery row count is zero,
// armeffects carries no joined contract identity, and every receipt is
// activationless static or terminal work keyed -1. These are explicit empty
// execution-context rows, not evaluator behavior.
tor acteval-deliveryzeros32-t { } -> [32]i64
acteval-deliveryzeros32-t -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor acteval-armeffects-none-t { } -> [32]i64
acteval-armeffects-none-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor acteval-receiptactivations-none-t { } -> [64]i64
acteval-receiptactivations-none-t -> [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }
