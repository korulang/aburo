// AOC0-DRIVER — red-first oracle for the smallest complete-program execution
// driver. The pressure shape is deliberately the generic vertical-003 probe,
// not AoC puzzle logic:
//
//   produce(): p |> consume(value: p)
//
// Question pressured: can a runtime/session driver consume complete Aburo
// source text, parse it in complete-program mode, lower it, evaluate the next
// dispatch decision, invoke the membrane for exactly that new envelope, feed
// the tagged plain-int receipt back as evaluator context, continue to the
// consumer, stop when no new dispatch remains, and return machine-readable
// evidence/failure rows — all without the evaluator invoking anything and
// without custody/reference semantics?
//
// Proposed minimal driver surface, documented in driver-surface-proposal.md:
//
//   aburo/driver:run(source: string, scope: string, captext: string,
//       capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64,
//       capfieldbase: [8]i64, capfieldcounts: [8]i64, capfieldtext: string,
//       fieldnamestarts: [8]i64, fieldnameends: [8]i64,
//       armoutcomes: [32]i64)
//     -> { complete: i64, parseverdict: i64, loweringnodecount: i64,
//          invocationcount: i64, invocationnodes: [8]i64,
//          invocationcaps: [8]i64, receiptnodes: [8]i64,
//          receiptkinds: [8]i64, receiptplainints: [8]i64,
//          evalfailurecount: i64, evalfailurenodes: [8]i64,
//          evalfailureclasses: [8]i64 }
//
// `source` is immutable source text already obtained by the host. File I/O is
// outside this minimal seam: it would add allocation/custody pressure that is
// not needed to measure the execution loop. `run` is complete-program mode by
// contract, so there is no mode parameter and partial tails are never admitted
// silently. `scope` names registered membrane capabilities. Vocabulary rows
// are the existing evaluator execution-context input; this oracle deliberately
// invents no final registration/introspection API.
//
// The evidence schema is deliberately origin-split instead of inventing SPEC's
// open public failure vocabulary: parseverdict reuses itemizer/parse verdict
// integers, evalfailure* reuses evaluator failure rows, and invocation/receipt
// rows are ordered membrane evidence. `complete` is only the loop's terminal
// no-new-dispatch bit. kind 1 is plain-int with the integer inline; kind 2
// bridge-ref remains reserved and is not exercised.
//
// Red classification expected at pinning: compile-time missing implementation
// (`aburo/driver` absent), classified MISSING IMPLEMENTATION. These expects
// must not be weakened to green the board.
//~ run
//~ expect: PASS A0DRV-001 complete-source-parse-lowered verdict0 schedule2
//~ expect: PASS A0DRV-002 driver-invoked-exactly-two-new-envelopes node0cap0-then-node1cap1
//~ expect: PASS A0DRV-003 tagged-receipt-feedback-plain-int inline777-then-inline778
//~ expect: PASS A0DRV-004 driver-continued-after-receipt-and-stopped-complete no-extra-dispatch
//~ expect: PASS A0DRV-005 successful-loop-has-no-evaluation-failure
//~ expect: PASS A0DRV-006 unknown-verb-stops-before-membrane machine-readable-evalfailure-node0class1

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/driver
import std/runtime
import std/io

pub tor produce { } -> i64
produce -> 777

pub tor consume { value: i64 } -> i64
consume -> value + 1

std/runtime:register(scope: "aoc0-driver-red") {
    produce
    consume
}


tor deliveryzero16-t { } -> [16]i64
deliveryzero16-t -> [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor armeffectsnone-t { } -> [32]i64
armeffectsnone-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor capnamestarts-t { } -> [8]i64
capnamestarts-t -> [8]i64{ 0, 7, 0, 0, 0, 0, 0, 0 }

tor capnameends-t { } -> [8]i64
capnameends-t -> [8]i64{ 7, 14, 0, 0, 0, 0, 0, 0 }

tor capfieldbase-t { } -> [8]i64
capfieldbase-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor capfieldcounts-t { } -> [8]i64
capfieldcounts-t -> [8]i64{ 0, 1, 0, 0, 0, 0, 0, 0 }

tor fieldnamestarts-t { } -> [8]i64
fieldnamestarts-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor fieldnameends-t { } -> [8]i64
fieldnameends-t -> [8]i64{ 5, 0, 0, 0, 0, 0, 0, 0 }

tor armoutcomes-none-t { } -> [32]i64
armoutcomes-none-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> armoutcomes-none-t(): ao |> deliveryzero16-t(): dz |> armeffectsnone-t(): ae |> aburo/driver:run(source: "produce(): p |> consume(value: p)", scope: "aoc0-driver-red", captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, armoutcomes: ao, deliverycount: 0, deliverynodes: dz, deliveryeffects: dz, deliveryordinals: dz, deliverydenotations: dz, deliverytags: dz, armeffects: ae): r
|> if(r.parseverdict == 0 and r.loweringnodecount == 2)
    | then |> std/io:print.ln("PASS A0DRV-001 complete-source-parse-lowered verdict0 schedule2")
    | else |> std/io:print.ln("RED A0DRV-001 parse-or-lowering-evidence-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> armoutcomes-none-t(): ao |> deliveryzero16-t(): dz |> armeffectsnone-t(): ae |> aburo/driver:run(source: "produce(): p |> consume(value: p)", scope: "aoc0-driver-red", captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, armoutcomes: ao, deliverycount: 0, deliverynodes: dz, deliveryeffects: dz, deliveryordinals: dz, deliverydenotations: dz, deliverytags: dz, armeffects: ae): r
|> if(r.invocationcount == 2 and r.invocationnodes[0] == 0 and r.invocationcaps[0] == 0 and r.invocationnodes[1] == 1 and r.invocationcaps[1] == 1)
    | then |> std/io:print.ln("PASS A0DRV-002 driver-invoked-exactly-two-new-envelopes node0cap0-then-node1cap1")
    | else |> std/io:print.ln("RED A0DRV-002 invocation-order-or-new-row-selection-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> armoutcomes-none-t(): ao |> deliveryzero16-t(): dz |> armeffectsnone-t(): ae |> aburo/driver:run(source: "produce(): p |> consume(value: p)", scope: "aoc0-driver-red", captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, armoutcomes: ao, deliverycount: 0, deliverynodes: dz, deliveryeffects: dz, deliveryordinals: dz, deliverydenotations: dz, deliverytags: dz, armeffects: ae): r
|> if(r.receiptnodes[0] == 0 and r.receiptkinds[0] == 1 and r.receiptplainints[0] == 777 and r.receiptnodes[1] == 1 and r.receiptkinds[1] == 1 and r.receiptplainints[1] == 778)
    | then |> std/io:print.ln("PASS A0DRV-003 tagged-receipt-feedback-plain-int inline777-then-inline778")
    | else |> std/io:print.ln("RED A0DRV-003 tagged-receipt-feedback-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> armoutcomes-none-t(): ao |> deliveryzero16-t(): dz |> armeffectsnone-t(): ae |> aburo/driver:run(source: "produce(): p |> consume(value: p)", scope: "aoc0-driver-red", captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, armoutcomes: ao, deliverycount: 0, deliverynodes: dz, deliveryeffects: dz, deliveryordinals: dz, deliverydenotations: dz, deliverytags: dz, armeffects: ae): r
|> if(r.complete == 1 and r.invocationcount == 2)
    | then |> std/io:print.ln("PASS A0DRV-004 driver-continued-after-receipt-and-stopped-complete no-extra-dispatch")
    | else |> std/io:print.ln("RED A0DRV-004 continue-or-stop-evidence-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> armoutcomes-none-t(): ao |> deliveryzero16-t(): dz |> armeffectsnone-t(): ae |> aburo/driver:run(source: "produce(): p |> consume(value: p)", scope: "aoc0-driver-red", captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, armoutcomes: ao, deliverycount: 0, deliverynodes: dz, deliveryeffects: dz, deliveryordinals: dz, deliverydenotations: dz, deliverytags: dz, armeffects: ae): r
|> if(r.evalfailurecount == 0)
    | then |> std/io:print.ln("PASS A0DRV-005 successful-loop-has-no-evaluation-failure")
    | else |> std/io:print.ln("RED A0DRV-005 successful-loop-reported-failure")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> armoutcomes-none-t(): ao |> deliveryzero16-t(): dz |> armeffectsnone-t(): ae |> aburo/driver:run(source: "missing-verb()", scope: "aoc0-driver-red", captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, armoutcomes: ao, deliverycount: 0, deliverynodes: dz, deliveryeffects: dz, deliveryordinals: dz, deliverydenotations: dz, deliverytags: dz, armeffects: ae): r
|> if(r.parseverdict == 0 and r.complete == 0 and r.invocationcount == 0 and r.evalfailurecount == 1 and r.evalfailurenodes[0] == 0 and r.evalfailureclasses[0] == 1)
    | then |> std/io:print.ln("PASS A0DRV-006 unknown-verb-stops-before-membrane machine-readable-evalfailure-node0class1")
    | else |> std/io:print.ln("RED A0DRV-006 machine-readable-failure-or-stop-wrong")
