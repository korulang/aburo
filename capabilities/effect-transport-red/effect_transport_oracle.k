// EFFECT-TRANSPORT — membrane-mediated producer activation through the real
// driver. Unlike the activation-driver oracle, NO delivery rows are admitted
// as explicit closed-batch input. The registered producer capability itself
// emits `! line` deliveries during its membrane invocation, the membrane
// transports ordered delivery evidence beside the terminal receipt, the
// driver admits that evidence into evaluator delivery rows, and activation
// generations 0/1 dispatch exactly as the closed-batch vertical already
// pins. The terminal receipt of the producing invocation is the only stream
// closure evidence; closure is never inferred from ordinals or count.
//
// The source shape is the canonical single-producer vertical:
//
//   input-lines()
//   ! line l |> consume-line(value: l): c |> count-line(value: c)
//   | done n |> finish-lines(value: n)
//
// Expected invocation order is producer (-1), consume/count generation 0,
// consume/count generation 1, then terminal done (-1) — identical to the
// activation-driver oracle, because transport must not change evaluator
// semantics. The producer emits 701 then 702 in emission order; the membrane
// mints dense producer-local ordinals; the evaluator preserves them as
// evidence. No file input, custody, bridge references, text payloads,
// concurrency, interleaving, budgets, or AoC puzzle logic is pinned here.
//~ run
//~ expect: PASS EFT-001 membrane-mediated-ordered-generations nodes0,1,2,1,2,3 keys-1,0,0,1,1,-1
//~ expect: PASS EFT-002 exact-composite-receipt-feedback exact-payload-flow-701-702
//~ expect: PASS EFT-003 terminal-after-activations complete no-eval-or-driver-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/driver
import std/runtime
import std/io

pub tor input-lines { }
! line i64
| done i64
| cancel

// Effect production spelled in pure Koru: the declared effect branch name is
// invocable inside the producer body, emissions are synchronous and ordered,
// and the terminal outcome ends the body. Measured this session against the
// membrane-substrate koruc: this spelling parses and typechecks to backend
// emission for an inline consumer; pure-Koru files cannot use `~proc`|zig
// at all (PARSE003), so this is the only candidate producer spelling a `.k`
// fixture can carry. How ANY emission crosses ordinal dispatch into membrane
// delivery evidence is exactly the substrate this oracle measures as absent;
// if the implementation lane rules a different emission spelling, this
// fixture body migrates mechanically — the pinned assertions are
// spelling-independent.
input-lines = line(701)
    |> line(702)
    |> done(900)

pub tor consume-line { value: i64 } -> i64
consume-line -> value

pub tor count-line { value: i64 } -> i64
count-line -> value

pub tor finish-lines { value: i64 } -> i64
finish-lines -> value

std/runtime:register(scope: "effect-transport-probe") {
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

// The driver surface pinned here has NO delivery inputs: deliveries are not
// execution-context input anymore, they are membrane transport output. The
// contract-validation rows (armoutcomes, armeffects) remain input because the
// contract seam is upstream of transport and out of this lane.
tor run-probe { } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, invocationactivations: [8]i64, receiptnodes: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64, receiptactivations: [8]i64, evalfailurecount: i64, evalfailurenodes: [8]i64, evalfailureclasses: [8]i64, driverfailurecount: i64, driverfailurenodes: [8]i64, driverfailureclasses: [8]i64, driverfailureactivations: [8]i64 }
run-probe = capnamestarts-t(): v0
    |> capnameends-t(): v1
    |> capfieldbase-t(): v2
    |> capfieldcounts-t(): v3
    |> fieldnamestarts-t(): v4
    |> fieldnameends-t(): v5
    |> armoutcomes-t(): ao
    |> armeffects-t(): ae
    |> aburo/driver:run(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", scope: "effect-transport-probe", captext: "input-linesconsume-linecount-linefinish-lines", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, armoutcomes: ao, armeffects: ae): r -> r

run-probe(): r
|> if(r.invocationcount == 6 and r.invocationnodes[0] == 0 and r.invocationnodes[1] == 1 and r.invocationnodes[2] == 2 and r.invocationnodes[3] == 1 and r.invocationnodes[4] == 2 and r.invocationnodes[5] == 3 and r.invocationcaps[0] == 0 and r.invocationcaps[1] == 1 and r.invocationcaps[2] == 2 and r.invocationcaps[3] == 1 and r.invocationcaps[4] == 2 and r.invocationcaps[5] == 3 and r.invocationactivations[0] == -1 and r.invocationactivations[1] == 0 and r.invocationactivations[2] == 0 and r.invocationactivations[3] == 1 and r.invocationactivations[4] == 1 and r.invocationactivations[5] == -1)
    | then |> std/io:print.ln("PASS EFT-001 membrane-mediated-ordered-generations nodes0,1,2,1,2,3 keys-1,0,0,1,1,-1")
    | else |> std/io:print.ln("RED EFT-001 invocation-order-or-generation-key-selection-wrong")

run-probe(): r
|> if(r.receiptnodes[0] == 0 and r.receiptnodes[1] == 1 and r.receiptnodes[2] == 2 and r.receiptnodes[3] == 1 and r.receiptnodes[4] == 2 and r.receiptnodes[5] == 3 and r.receiptactivations[0] == -1 and r.receiptactivations[1] == 0 and r.receiptactivations[2] == 0 and r.receiptactivations[3] == 1 and r.receiptactivations[4] == 1 and r.receiptactivations[5] == -1 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 701 and r.receiptplainints[2] == 701 and r.receiptplainints[3] == 702 and r.receiptplainints[4] == 702 and r.receiptplainints[5] == 900)
    | then |> std/io:print.ln("PASS EFT-002 exact-composite-receipt-feedback exact-payload-flow-701-702")
    | else |> std/io:print.ln("RED EFT-002 composite-receipt-feedback-or-payload-flow-wrong")

run-probe(): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.loweringnodecount == 4 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS EFT-003 terminal-after-activations complete no-eval-or-driver-failure")
    | else |> std/io:print.ln("RED EFT-003 terminal-completion-or-failure-evidence-wrong")
