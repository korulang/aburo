// Aburo stream-driver benchmark probe. Measurement-only harness.
// std/time:now is the substrate monotonic Instant-backed clock. Raw timings are
// inclusive public-surface timings; the runner derives overlap-aware increments.

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    benchfixture: {{ ENTRY }}/fixtures
}

import aburo/parse_api
import aburo/lowering
import aburo/evaluator
import aburo/driver
import benchfixture/input_lines_10
import benchfixture/input_lines_21
import benchfixture/input_lines_31
import std/runtime
import std/io
import std/time

pub tor consume-line { value: i64 } -> i64
consume-line -> value

pub tor count-line { value: i64 } -> i64
count-line -> value

pub tor finish-lines { value: i64 } -> i64
finish-lines -> value

std/runtime:register(scope: "bench-stream-10") {
    benchfixture.input_lines_10:input-lines-10 -> input-lines
    consume-line
    count-line
    finish-lines
}

std/runtime:register(scope: "bench-stream-21") {
    benchfixture.input_lines_21:input-lines-21 -> input-lines
    consume-line
    count-line
    finish-lines
}

std/runtime:register(scope: "bench-stream-31") {
    benchfixture.input_lines_31:input-lines-31 -> input-lines
    consume-line
    count-line
    finish-lines
}

tor at64 { t: [64]i64, i: i64 } -> i64
at64 -> t[@as(usize, @intCast(i))]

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

tor zeros64-t { } -> [64]i64
zeros64-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor negative64-t { } -> [64]i64
negative64-t -> [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor armoutcomes-none-t { } -> [32]i64
armoutcomes-none-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor deliveryzeros32-t { } -> [32]i64
deliveryzeros32-t -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor armeffects-none-t { } -> [32]i64
armeffects-none-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor stream-generation-fit { g: i64, scale: i64, invnodes: [64]i64, invcaps: [64]i64, invkeys: [64]i64, recnodes: [64]i64, reckinds: [64]i64, recpayloads: [64]i64, reckeys: [64]i64 } -> i64
stream-generation-fit = switch()
| [g >= scale] -> 1
| default |> at64(t: invnodes, i: 1 + g * 2): in0
    |> at64(t: invnodes, i: 2 + g * 2): in1
    |> at64(t: invcaps, i: 1 + g * 2): ic0
    |> at64(t: invcaps, i: 2 + g * 2): ic1
    |> at64(t: invkeys, i: 1 + g * 2): ik0
    |> at64(t: invkeys, i: 2 + g * 2): ik1
    |> at64(t: recnodes, i: 1 + g * 2): rn0
    |> at64(t: recnodes, i: 2 + g * 2): rn1
    |> at64(t: reckinds, i: 1 + g * 2): rk0
    |> at64(t: reckinds, i: 2 + g * 2): rk1
    |> at64(t: recpayloads, i: 1 + g * 2): rp0
    |> at64(t: recpayloads, i: 2 + g * 2): rp1
    |> at64(t: reckeys, i: 1 + g * 2): ra0
    |> at64(t: reckeys, i: 2 + g * 2): ra1
    |> if(in0 == 1 and in1 == 2 and ic0 == 1 and ic1 == 2 and ik0 == g and ik1 == g and rn0 == 1 and rn1 == 2 and rk0 == 1 and rk1 == 1 and rp0 == scale * 1000 + g and rp1 == scale * 1000 + g and ra0 == g and ra1 == g)
        | then |> stream-generation-fit(g: g + 1, scale, invnodes, invcaps, invkeys, recnodes, reckinds, recpayloads, reckeys): ok -> ok
        | else -> 0

tor stream-correct-fit { parseverdictx: i64, parsecountx: i64, lowercountx: i64, refusalcountx: i64, completex: i64, driverlowercountx: i64, invocationcountx: i64, evalfailurecountx: i64, driverfailurecountx: i64, rowsokx: i64, endpointsokx: i64 } -> i64
stream-correct-fit = switch()
| [parseverdictx == 0 and parsecountx == 4 and lowercountx == 4 and refusalcountx == 0 and completex == 1 and driverlowercountx == 4 and evalfailurecountx == 0 and driverfailurecountx == 0 and rowsokx == 1 and endpointsokx == 1] -> 1
| default -> 0

tor stream-endpoint-fit { nodes: [64]i64, caps: [64]i64, activations: [64]i64, payloads: [64]i64, last: i64 } -> i64
stream-endpoint-fit = switch()
| [nodes[0] == 0 and caps[0] == 0 and activations[0] == -1 and payloads[0] == 900 and nodes[@as(usize, @intCast(last))] == 3 and caps[@as(usize, @intCast(last))] == 3 and activations[@as(usize, @intCast(last))] == -1 and payloads[@as(usize, @intCast(last))] == 900] -> 1
| default -> 0

tor stream-final-fit { correct0: i64, invocationcountx: i64, expectedinvocations: i64 } -> i64
stream-final-fit = switch()
| [correct0 == 1 and invocationcountx == expectedinvocations] -> 1
| default -> 0

// Correctness gate is end-to-end receipt evidence: every generation's consume
// and count rows must carry the exact line payload and generation key, with
// producer/terminal endpoints exact. correct=0 lines are diagnostics, never
// valid benchmark results. There is no standalone evaluator timing here:
// the public evaluator surface cannot represent the driver's contract-derived
// streaming context without duplicating driver internals, so the honest
// measured evaluator cost is inside driver_total_inclusive_ns.
tor bench-stream-scale { source: string, scope: string, scale: i64, expectedinvocations: i64 } -> i64
bench-stream-scale = std/time:now(): t0
    |> aburo/parse_api:parse(source, mode: 0): p
    |> std/time:elapsed(start: t0): parse_d
    |> std/time:now(): t1
    |> aburo/lowering:lower(source, mode: 0): l
    |> std/time:elapsed(start: t1): lower_d
    |> std/time:now(): t3
    |> aburo/driver:run(source, scope): r
    |> std/time:elapsed(start: t3): driver_d
    |> stream-generation-fit(g: 0, scale, invnodes: r.invocationnodes, invcaps: r.invocationcaps, invkeys: r.invocationactivations, recnodes: r.receiptnodes, reckinds: r.receiptkinds, recpayloads: r.receiptplainints, reckeys: r.receiptactivations): rowsok
    |> stream-endpoint-fit(nodes: r.invocationnodes, caps: r.invocationcaps, activations: r.invocationactivations, payloads: r.receiptplainints, last: expectedinvocations - 1): endpointsok
    |> stream-correct-fit(parseverdictx: p.verdict, parsecountx: p.invocationcount, lowercountx: l.nodecount, refusalcountx: l.refusalcount, completex: r.complete, driverlowercountx: r.loweringnodecount, invocationcountx: r.invocationcount, evalfailurecountx: r.evalfailurecount, driverfailurecountx: r.driverfailurecount, rowsokx: rowsok, endpointsokx: endpointsok): correct0
    |> stream-final-fit(correct0, invocationcountx: r.invocationcount, expectedinvocations): correct
    |> std/io:print.ln("{\"workload\":\"stream_driver\",\"scale\":{{ scale:d }},\"invocations_expected\":{{ expectedinvocations:d }},\"correct\":{{ correct:d }},\"parse_ns\":{{ parse_d.ns:d }},\"lower_inclusive_ns\":{{ lower_d.ns:d }},\"driver_total_inclusive_ns\":{{ driver_d.ns:d }},\"parse_count\":{{ p.invocationcount:d }},\"lower_count\":{{ l.nodecount:d }},\"driver_count\":{{ r.invocationcount:d }},\"complete\":{{ r.complete:d }}}")
    |> correct-scale-value(correct): benchcorrect -> benchcorrect

tor correct-scale-value { correct: i64 } -> i64
correct-scale-value -> correct

bench-stream-scale(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", scope: "bench-stream-10", scale: 10, expectedinvocations: 22): _
bench-stream-scale(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", scope: "bench-stream-21", scale: 21, expectedinvocations: 44): _
bench-stream-scale(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", scope: "bench-stream-31", scale: 31, expectedinvocations: 64): _
