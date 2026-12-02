// EFFECT-TRANSPORT-EMPTY — zero-delivery done through membrane transport.
// A producer whose stream emits zero deliveries still terminates, and the
// terminal receipt of the producing invocation is still the stream closure
// evidence. No activation is minted, no effect handler dispatches, and the
// terminal outcome body routes exactly once. This is the C-037 shape
// ("effect arm firing zero times followed by done: legal; terminal outcome
// still fires") crossed with membrane transport instead of closed-batch
// input. Delivery absence must never be inferred as closure and closure
// must never be inferred from delivery count; the terminal receipt alone
// admits both closure and outcome routing.
//~ run
//~ expect: PASS EFTE-001 zero-delivery-terminal-only nodes0,3 keys-1,-1
//~ expect: PASS EFTE-002 zero-delivery-receipt-feedback exact-payload-900
//~ expect: PASS EFTE-003 zero-delivery-complete no-eval-or-driver-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/driver
import std/runtime
import std/io

// Zero emissions: the body returns the terminal outcome without ever
// producing through the declared effect branch. This uses only the measured
// pure-Koru terminal shorthand — no host-proc emission spelling is needed
// for the zero-delivery case, which is why it is the minimal oracle half.
pub tor input-lines { }
! line i64
| done i64
| cancel

input-lines => done 900

pub tor consume-line { value: i64 } -> i64
consume-line -> value

pub tor count-line { value: i64 } -> i64
count-line -> value

pub tor finish-lines { value: i64 } -> i64
finish-lines -> value

std/runtime:register(scope: "effect-transport-empty-probe") {
    input-lines
    consume-line
    count-line
    finish-lines
}

tor run-probe { } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
run-probe = aburo/driver:run(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", scope: "effect-transport-empty-probe"): r -> r

run-probe(): r
|> if(r.invocationcount == 2 and r.invocationnodes[0] == 0 and r.invocationnodes[1] == 3 and r.invocationcaps[0] == 0 and r.invocationcaps[1] == 3 and r.invocationactivations[0] == -1 and r.invocationactivations[1] == -1)
    | then |> std/io:print.ln("PASS EFTE-001 zero-delivery-terminal-only nodes0,3 keys-1,-1")
    | else |> std/io:print.ln("RED EFTE-001 zero-delivery-invocation-sequence-wrong")

run-probe(): r
|> if(r.receiptnodes[0] == 0 and r.receiptnodes[1] == 3 and r.receiptactivations[0] == -1 and r.receiptactivations[1] == -1 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 900)
    | then |> std/io:print.ln("PASS EFTE-002 zero-delivery-receipt-feedback exact-payload-900")
    | else |> std/io:print.ln("RED EFTE-002 zero-delivery-receipt-evidence-wrong")

run-probe(): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.loweringnodecount == 4 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS EFTE-003 zero-delivery-complete no-eval-or-driver-failure")
    | else |> std/io:print.ln("RED EFTE-003 zero-delivery-completion-or-failure-evidence-wrong")
