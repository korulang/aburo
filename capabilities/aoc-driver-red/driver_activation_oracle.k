// DRIVER-ACTIVATION — activation-aware dynamic row selection through the real
// driver. The closed batch evidence contains two pre-admitted line deliveries
// for one producer. Transport is deliberately absent: the rows are explicit
// oracle input, not membrane callback/pull-step machinery. They activate the
// same static consume/count chain as generations 0 and 1, so static-node-only
// receipt correlation is ambiguous. The driver must scan evaluator dispatch
// rows in evaluator order, select the first row unanswered under the composite
// (node, generation) key, invoke exactly that row, and copy the dispatch row's
// generation into receiptactivations feedback.
//
// The source shape is the canonical single-producer vertical:
//
//   input-lines()
//   ! line l |> consume-line(value: l): c |> count-line(value: c)
//   | done n |> finish-lines(value: n)
//
// Expected invocation order is producer (-1), consume/count generation 0,
// consume/count generation 1, then terminal done (-1). Every capability is an
// abstract registered plain-int probe. No effect transport, callback, pull/step
// protocol, custody, text, file input, capture, arithmetic language semantics,
// or AoC puzzle logic is pinned here.
//~ run
//~ expect: PASS DRACT-001 ordered-generation-invocations nodes0,1,2,1,2,3 keys-1,0,0,1,1,-1
//~ expect: PASS DRACT-002 exact-composite-receipt-feedback repeated-node1-generations0,1 exact-payload-flow
//~ expect: PASS DRACT-003 terminal-after-activations complete no-eval-or-driver-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/driver
import std/runtime
import std/io

pub tor input-lines { }
| done i64
| cancel

input-lines => done 900

pub tor consume-line { value: i64 } -> i64
consume-line -> value

pub tor count-line { value: i64 } -> i64
count-line -> value

pub tor finish-lines { value: i64 } -> i64
finish-lines -> value

std/runtime:register(scope: "driver-activation-probe") {
    input-lines
    consume-line
    count-line
    finish-lines
}

tor capnamestarts-t { } -> [8]i64
capnamestarts-t -> [8]i64{ 0, 11, 23, 33, 0, 0, 0, 0 }

tor capnameends-t { } -> [8]i64
capnameends-t -> [8]i64{ 11, 23, 33, 45, 0, 0, 0, 0 }

tor capfieldbase-t { } -> [8]i64
capfieldbase-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor capfieldcounts-t { } -> [8]i64
capfieldcounts-t -> [8]i64{ 0, 1, 1, 1, 0, 0, 0, 0 }

tor fieldnamestarts-t { } -> [8]i64
fieldnamestarts-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor fieldnameends-t { } -> [8]i64
fieldnameends-t -> [8]i64{ 5, 0, 0, 0, 0, 0, 0, 0 }

tor armoutcomes-t { } -> [32]i64
armoutcomes-t -> [32]i64{ -1, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor armeffects-t { } -> [32]i64
armeffects-t -> [32]i64{ 42, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor deliverynodes-t { } -> [16]i64
deliverynodes-t -> [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor deliveryeffects-t { } -> [16]i64
deliveryeffects-t -> [16]i64{ 42, 42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor deliveryordinals-t { } -> [16]i64
deliveryordinals-t -> [16]i64{ 10, 11, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor deliverydenotations-t { } -> [16]i64
deliverydenotations-t -> [16]i64{ 701, 702, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor deliverytags-t { } -> [16]i64
deliverytags-t -> [16]i64{ 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor run-probe { } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, invocationactivations: [8]i64, receiptnodes: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64, receiptactivations: [8]i64, evalfailurecount: i64, evalfailurenodes: [8]i64, evalfailureclasses: [8]i64, driverfailurecount: i64, driverfailurenodes: [8]i64, driverfailureclasses: [8]i64, driverfailureactivations: [8]i64 }
run-probe = capnamestarts-t(): v0
    |> capnameends-t(): v1
    |> capfieldbase-t(): v2
    |> capfieldcounts-t(): v3
    |> fieldnamestarts-t(): v4
    |> fieldnameends-t(): v5
    |> armoutcomes-t(): ao
    |> armeffects-t(): ae
    |> deliverynodes-t(): dn
    |> deliveryeffects-t(): de
    |> deliveryordinals-t(): do
    |> deliverydenotations-t(): dd
    |> deliverytags-t(): dt
    |> aburo/driver:run(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", scope: "driver-activation-probe", captext: "input-linesconsume-linecount-linefinish-lines", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, armoutcomes: ao, deliverycount: 2, deliverynodes: dn, deliveryeffects: de, deliveryordinals: do, deliverydenotations: dd, deliverytags: dt, armeffects: ae): r -> r

run-probe(): r
|> if(r.invocationcount == 6 and r.invocationnodes[0] == 0 and r.invocationnodes[1] == 1 and r.invocationnodes[2] == 2 and r.invocationnodes[3] == 1 and r.invocationnodes[4] == 2 and r.invocationnodes[5] == 3 and r.invocationcaps[0] == 0 and r.invocationcaps[1] == 1 and r.invocationcaps[2] == 2 and r.invocationcaps[3] == 1 and r.invocationcaps[4] == 2 and r.invocationcaps[5] == 3 and r.invocationactivations[0] == -1 and r.invocationactivations[1] == 0 and r.invocationactivations[2] == 0 and r.invocationactivations[3] == 1 and r.invocationactivations[4] == 1 and r.invocationactivations[5] == -1)
    | then |> std/io:print.ln("PASS DRACT-001 ordered-generation-invocations nodes0,1,2,1,2,3 keys-1,0,0,1,1,-1")
    | else |> std/io:print.ln("RED DRACT-001 invocation-order-or-generation-key-selection-wrong")

run-probe(): r
|> if(r.receiptnodes[0] == 0 and r.receiptnodes[1] == 1 and r.receiptnodes[2] == 2 and r.receiptnodes[3] == 1 and r.receiptnodes[4] == 2 and r.receiptnodes[5] == 3 and r.receiptactivations[0] == -1 and r.receiptactivations[1] == 0 and r.receiptactivations[2] == 0 and r.receiptactivations[3] == 1 and r.receiptactivations[4] == 1 and r.receiptactivations[5] == -1 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 701 and r.receiptplainints[2] == 701 and r.receiptplainints[3] == 702 and r.receiptplainints[4] == 702 and r.receiptplainints[5] == 900)
    | then |> std/io:print.ln("PASS DRACT-002 exact-composite-receipt-feedback repeated-node1-generations0,1 exact-payload-flow")
    | else |> std/io:print.ln("RED DRACT-002 composite-receipt-feedback-or-payload-flow-wrong")

run-probe(): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.loweringnodecount == 4 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS DRACT-003 terminal-after-activations complete no-eval-or-driver-failure")
    | else |> std/io:print.ln("RED DRACT-003 terminal-completion-or-failure-evidence-wrong")
