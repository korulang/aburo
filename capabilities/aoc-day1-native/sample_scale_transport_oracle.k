// AOC-DAY1-L00 — sample-scale membrane-mediated effect transport through
// the real driver. The registered host producer emits the public Dusty Shed
// sample's 21 plain-int line deliveries in order, then done. The membrane
// transports that invocation-enclosed batch, the driver admits it, and the
// evaluator mints exactly generations 0..20 for the canonical consume/count
// effect arm before routing the terminal outcome. This is deliberately a
// fixed-width sample-scale tracer under Q9: it is evidence for the public
// 21-line sample only, never a claim of unbounded or paged streaming.
//
// Expected invocation/receipt order is producer (-1), consume/count for
// generation 0, consume/count for generation 1, ... consume/count for
// generation 20, then terminal done (-1): 44 ordered receipts total. No file
// input, puzzle frequency logic, capture/store/arithmetic/control surface,
// concurrency, incremental admission, or unbounded-streaming semantics is
// pinned here.
//~ run
//~ expect: PASS L00-001 ordered-sample-generations 21 deliveries 42 activation invocations keys0..20 terminal-last
//~ expect: PASS L00-002 exact-composite-receipt-feedback 44 rows ordered sample payloads
//~ expect: PASS L00-003 terminal-after-activations complete no-capacity-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    effectfixture: {{ ENTRY }}/../effect-fixtures
}

import aburo/driver
import effectfixture/input_lines_21
import std/runtime
import std/io

pub tor consume-line { value: i64 } -> i64
consume-line -> value

pub tor count-line { value: i64 } -> i64
count-line -> value

pub tor finish-lines { value: i64 } -> i64
finish-lines -> value

std/runtime:register(scope: "aoc-day1-l00-probe") {
    effectfixture.input_lines_21:input-lines-21 -> input-lines
    consume-line
    count-line
    finish-lines
}

tor at64 { t: [64]i64, i: i64 } -> i64
at64 -> t[@as(usize, @intCast(i))]

// Public sample rows in delivery order. This table is oracle expectation,
// not implementation input.
tor sample-line { i: i64 } -> i64
sample-line = switch()
| [i == 0] -> 57
| [i == 1] -> 57
| [i == 2] -> 55
| [i == 3] -> 57
| [i == 4] -> 76
| [i == 5] -> 78
| [i == 6] -> 57
| [i == 7] -> 45
| [i == 8] -> 43
| [i == 9] -> 78
| [i == 10] -> 43
| [i == 11] -> 76
| [i == 12] -> 43
| [i == 13] -> 78
| [i == 14] -> 57
| [i == 15] -> 45
| [i == 16] -> 57
| [i == 17] -> 76
| [i == 18] -> 43
| [i == 19] -> 43
| [i == 20] -> 76
| default -> -1

// Each generation emits the consume/count pair before the next generation.
// Rows are 1+2g and 2+2g because row 0 is the producing invocation.
tor invocation-generation-walk { nodes: [64]i64, caps: [64]i64, keys: [64]i64, i: i64 } -> i64
invocation-generation-walk = switch()
| [i >= 21] -> 1
| default |> at64(t: nodes, i: 1 + i * 2): n0
    |> at64(t: nodes, i: 2 + i * 2): n1
    |> at64(t: caps, i: 1 + i * 2): c0
    |> at64(t: caps, i: 2 + i * 2): c1
    |> at64(t: keys, i: 1 + i * 2): k0
    |> at64(t: keys, i: 2 + i * 2): k1
    |> if(n0 == 1 and n1 == 2 and c0 == 1 and c1 == 2 and k0 == i and k1 == i)
        | then |> invocation-generation-walk(nodes, caps, keys, i: i + 1): ok -> ok
        | else -> 0

// Receipt evidence is composite-keyed and payload-exact. The consume and
// count probes both return their input, so each pair carries the generation's
// sample line twice; producer/terminal endpoints are checked outside the walk.
tor receipt-generation-walk { nodes: [64]i64, kinds: [64]i64, plainints: [64]i64, keys: [64]i64, i: i64 } -> i64
receipt-generation-walk = switch()
| [i >= 21] -> 1
| default |> sample-line(i): sample
    |> at64(t: nodes, i: 1 + i * 2): n0
    |> at64(t: nodes, i: 2 + i * 2): n1
    |> at64(t: kinds, i: 1 + i * 2): k0
    |> at64(t: kinds, i: 2 + i * 2): k1
    |> at64(t: plainints, i: 1 + i * 2): p0
    |> at64(t: plainints, i: 2 + i * 2): p1
    |> at64(t: keys, i: 1 + i * 2): a0
    |> at64(t: keys, i: 2 + i * 2): a1
    |> if(n0 == 1 and n1 == 2 and k0 == 1 and k1 == 1 and p0 == sample and p1 == sample and a0 == i and a1 == i)
        | then |> receipt-generation-walk(nodes, kinds, plainints, keys, i: i + 1): ok -> ok
        | else -> 0

tor run-probe { } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
run-probe = aburo/driver:run(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", scope: "aoc-day1-l00-probe"): r -> r

run-probe(): r
|> invocation-generation-walk(nodes: r.invocationnodes, caps: r.invocationcaps, keys: r.invocationactivations, i: 0): ordered
|> at64(t: r.invocationnodes, i: 1): dbgn1
    |> at64(t: r.invocationnodes, i: 2): dbgn2
    |> at64(t: r.invocationactivations, i: 1): dbgk1
    |> at64(t: r.invocationactivations, i: 2): dbgk2
    |> if(r.invocationcount == 44 and ordered == 1 and r.invocationnodes[0] == 0 and r.invocationnodes[43] == 3 and r.invocationcaps[0] == 0 and r.invocationcaps[43] == 3 and r.invocationactivations[0] == -1 and r.invocationactivations[43] == -1)
    | then |> std/io:print.ln("PASS L00-001 ordered-sample-generations 21 deliveries 42 activation invocations keys0..20 terminal-last")
    | else |> std/io:print.ln("RED L00-001 invocation-order-or-generation-key-selection-wrong count={{ r.invocationcount:d }} ordered={{ ordered:d }} n1={{ dbgn1:d }} n2={{ dbgn2:d }} k1={{ dbgk1:d }} k2={{ dbgk2:d }}")

run-probe(): r
|> receipt-generation-walk(nodes: r.receiptnodes, kinds: r.receiptkinds, plainints: r.receiptplainints, keys: r.receiptactivations, i: 0): ordered
|> at64(t: r.receiptnodes, i: 1): dbgrn1
    |> at64(t: r.receiptplainints, i: 1): dbgrp1
    |> at64(t: r.receiptactivations, i: 1): dbgra1
    |> if(ordered == 1 and r.receiptnodes[0] == 0 and r.receiptnodes[43] == 3 and r.receiptkinds[0] == 1 and r.receiptkinds[43] == 1 and r.receiptplainints[0] == 900 and r.receiptplainints[43] == 900 and r.receiptactivations[0] == -1 and r.receiptactivations[43] == -1)
    | then |> std/io:print.ln("PASS L00-002 exact-composite-receipt-feedback 44 rows ordered sample payloads")
    | else |> std/io:print.ln("RED L00-002 composite-receipt-feedback-or-sample-payload-flow-wrong ordered={{ ordered:d }} n1={{ dbgrn1:d }} p1={{ dbgrp1:d }} a1={{ dbgra1:d }}")

run-probe(): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.loweringnodecount == 4 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L00-003 terminal-after-activations complete no-capacity-failure")
    | else |> std/io:print.ln("RED L00-003 terminal-completion-or-capacity-failure-evidence-wrong")
