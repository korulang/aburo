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

tor run-probe { } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, invocationactivations: [8]i64, receiptnodes: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64, receiptactivations: [8]i64, evalfailurecount: i64, evalfailurenodes: [8]i64, evalfailureclasses: [8]i64, driverfailurecount: i64, driverfailurenodes: [8]i64, driverfailureclasses: [8]i64, driverfailureactivations: [8]i64 }
run-probe = capnamestarts-t(): v0
    |> capnameends-t(): v1
    |> capfieldbase-t(): v2
    |> capfieldcounts-t(): v3
    |> fieldnamestarts-t(): v4
    |> fieldnameends-t(): v5
    |> armoutcomes-t(): ao
    |> armeffects-t(): ae
    |> aburo/driver:run(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", scope: "effect-transport-empty-probe", captext: "input-linesconsume-linecount-linefinish-lines", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, armoutcomes: ao, armeffects: ae): r -> r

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
