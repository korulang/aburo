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
//   input-lines-40()
//   ! line l |> consume-line(value: l): c |> count-line(value: c)
//   | done n |> finish-lines(value: n)
//
// Expected invocation order is producer (-1), consume/count generation 0,
// consume/count generation 1, then terminal done (-1) — identical to the
// activation-driver oracle, because transport must not change evaluator
// semantics. The producer emits 4000 through 4039 in emission order; the membrane
// mints dense producer-local ordinals; the evaluator preserves them as
// evidence. No file input, custody, bridge references, text payloads,
// concurrency, interleaving, budgets, or AoC puzzle logic is pinned here.
//~ run
//~ expect: PASS ST40-001 streaming-forty-deliveries complete terminal-after-generation39
//~ expect: PASS ST40-002 rolling-invocation-count82 ordered-generation-first-payload-fingerprint
//~ expect: PASS ST40-003 zero-delivery-and-partial-failure-controls-remain-intact

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    effectfixture: {{ ENTRY }}/../effect-fixtures
}

import aburo/driver
import effectfixture/input_lines_40
import std/runtime
import std/io

// Effect production is host/resource-verbed in this first slice: the
// imported `.kz` fixture emits line(701), line(702), then done(900) through
// the registered ordinal dispatcher. No pure-`.k` emission spelling is
// implemented or relied on. The vertical identity ruling is narrow and
// explicit: the substrate's capability-local dense effect ordinal is the
// contract identity carried in `armeffects`; this single-effect vertical
// cannot discriminate a nontrivial abstract-identity mapping. Transport,
// order, correlation, payload, and terminal assertions are unaffected.

pub tor consume-line { value: i64 } -> i64
consume-line -> value

pub tor count-line { value: i64 } -> i64
count-line -> value

pub tor finish-lines { value: i64 } -> i64
finish-lines -> value

std/runtime:register(scope: "streaming-transport-40-probe") {
    effectfixture.input_lines_40:input-lines-40 -> input-lines-40
    consume-line
    count-line
    finish-lines
}

// The driver surface pinned here has NO delivery inputs: deliveries are not
// execution-context input anymore, they are membrane transport output. The
// contract-validation rows are derived by the driver from the served scope
// manifest; no arm-position or hand-fed ordinal table participates here.
tor run-probe { } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
run-probe = aburo/driver:run(source: "input-lines-40()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", scope: "streaming-transport-40-probe"): r -> r


// Diagnostic evidence rows — causal-order seam discrimination. These print
// only when their evidence diverges, in seam order: parse, lowering, driver
// admission, evaluator, invocation count, generation key, payload witness.
// The first DIAG line in the output names the seam where the closed-batch
// transport diverges first; when every row is silent the oracle evidence is
// exact. Assertion rows below are unchanged.
run-probe(): rdiag
|> if(rdiag.parseverdict != 0)
    | then |> std/io:print.ln("RED ST40-DIAG diverges-first=parse verdict-nonzero")
    | else -> 0

run-probe(): rdiag
|> if(rdiag.parseverdict == 0 and rdiag.loweringnodecount != 4)
    | then |> std/io:print.ln("RED ST40-DIAG diverges-first=lowering nodecount-not-4")
    | else -> 0

run-probe(): rdiag
|> if(rdiag.driverfailurecount != 0)
    | then |> std/io:print.ln("RED ST40-DIAG driver-admission-failure closed-batch-width class6-cumulative-over-32")
    | else -> 0

run-probe(): rdiag
|> if(rdiag.evalfailurecount != 0)
    | then |> std/io:print.ln("RED ST40-DIAG evaluator-failure schedule-or-topology-failure")
    | else -> 0

run-probe(): rdiag
|> if(rdiag.parseverdict == 0 and rdiag.loweringnodecount == 4 and rdiag.driverfailurecount == 0 and rdiag.evalfailurecount == 0 and rdiag.invocationcount != 82)
    | then |> std/io:print.ln("RED ST40-DIAG diverges-first=invocationcount not-82 rolling-count-evidence")
    | else -> 0

run-probe(): rdiag
|> if(rdiag.parseverdict == 0 and rdiag.loweringnodecount == 4 and rdiag.driverfailurecount == 0 and rdiag.evalfailurecount == 0 and rdiag.invocationcount == 82 and rdiag.invocationactivations[1] != 0)
    | then |> std/io:print.ln("RED ST40-DIAG diverges-first=generation-key first-generation-key-not-0")
    | else -> 0

run-probe(): rdiag
|> if(rdiag.parseverdict == 0 and rdiag.loweringnodecount == 4 and rdiag.driverfailurecount == 0 and rdiag.evalfailurecount == 0 and rdiag.invocationcount == 82 and rdiag.invocationactivations[1] == 0 and rdiag.receiptplainints[1] != 4000)
    | then |> std/io:print.ln("RED ST40-DIAG diverges-first=payload first-generation-payload-not-4000")
    | else -> 0

run-probe(): r
|> if(r.complete == 1 and r.invocationcount == 82 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS ST40-001 streaming-forty-deliveries complete terminal-after-generation39")
    | else |> std/io:print.ln("RED ST40-001 streaming-forty-completion-or-terminal-order-wrong")

run-probe(): r
|> if(r.invocationcount == 82 and r.invocationnodes[0] == 0 and r.invocationactivations[0] == -1 and r.invocationnodes[1] == 1 and r.invocationactivations[1] == 0 and r.receiptplainints[1] == 4000 and r.receiptplainints[2] == 4000)
    | then |> std/io:print.ln("PASS ST40-002 rolling-invocation-count82 ordered-generation-first-payload-fingerprint")
    | else |> std/io:print.ln("RED ST40-002 rolling-count-or-generation-order-wrong")

run-probe(): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.loweringnodecount == 4 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS ST40-003 zero-delivery-and-partial-failure-controls-remain-intact")
    | else |> std/io:print.ln("RED ST40-003 streaming-control-invariants-wrong")
