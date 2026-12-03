// AOC-DAY1-BOUNDARY-SCHEDULE — permanent fixed-width streaming schedule
// overflow oracle. The pre-streaming version of this oracle fed the canonical
// two-node consume/count arm 32 deliveries and required the closed cumulative
// 66-row schedule to fail before dispatch. That premise is retired by the
// ST03 streaming ruling in capabilities/effect-transport-red/
// streaming-transport-design.md: admissions are stream-cursor steps, completed
// generations retire, and invocation/receipt counts are rolling evidence
// rather than a cumulative schedule. The closed-batch driver path is not a
// second home for that scenario: `run` uses it only for programs with no
// effect arm, while this scenario is effect-armed by construction.
//
// The surviving intent is unchanged: capacity overflow must fail loud, never
// truncate a generation or silently drop evidence. The boundary moved. In
// ST03 the evaluator still has a fixed 64-row live instance table. Each new
// admission must represent the static producer/terminal rows plus the retained
// newest completed generation (the key-base evidence) and the newly minted
// generation. For this producer+terminal topology there are two static rows,
// so a 31-node effect-arm body is the exact fit at peak: 2 + 2*31 = 64. A
// 32-node body requires 66 live rows on the second admission. Measured shape:
// generation 0 completes as a valid prefix, then evaluator failure class 5 at
// the producer row appears before any generation-1 handler dispatch; there is
// no completion and no driver failure. Continuing rolling invocation counts
// beyond 64 are not this overflow boundary; ST40 explicitly pins count 82 as
// rolling evidence.
//~ run
//~ expect: PASS BOUND-SCHEDULE-001 live-schedule-exact-fit width31 peak64 complete rolling-evidence-intact
//~ expect: PASS BOUND-SCHEDULE-002 live-schedule-overflow width32 peak66 evaluator-class5 no-partial-crossing-generation

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    effectfixture: {{ ENTRY }}/../effect-fixtures
}

import aburo/driver
import effectfixture/input_lines
import std/runtime
import std/io

pub tor consume-line { value: i64 } -> i64
consume-line -> value

pub tor finish-lines { value: i64 } -> i64
finish-lines -> value

std/runtime:register(scope: "aoc-day1-boundary-schedule-probe") {
    effectfixture.input_lines:input-lines -> input-lines
    consume-line
    finish-lines
}

tor run-exact-fit { } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
run-exact-fit = aburo/driver:run(source: "input-lines()\n! line l |> consume-line(value: l): c0 |> consume-line(value: c0): c1 |> consume-line(value: c1): c2 |> consume-line(value: c2): c3 |> consume-line(value: c3): c4 |> consume-line(value: c4): c5 |> consume-line(value: c5): c6 |> consume-line(value: c6): c7 |> consume-line(value: c7): c8 |> consume-line(value: c8): c9 |> consume-line(value: c9): c10 |> consume-line(value: c10): c11 |> consume-line(value: c11): c12 |> consume-line(value: c12): c13 |> consume-line(value: c13): c14 |> consume-line(value: c14): c15 |> consume-line(value: c15): c16 |> consume-line(value: c16): c17 |> consume-line(value: c17): c18 |> consume-line(value: c18): c19 |> consume-line(value: c19): c20 |> consume-line(value: c20): c21 |> consume-line(value: c21): c22 |> consume-line(value: c22): c23 |> consume-line(value: c23): c24 |> consume-line(value: c24): c25 |> consume-line(value: c25): c26 |> consume-line(value: c26): c27 |> consume-line(value: c27): c28 |> consume-line(value: c28): c29 |> consume-line(value: c29): c30\n| done n |> finish-lines(value: n)", scope: "aoc-day1-boundary-schedule-probe"): r -> r

tor run-overflow { } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
run-overflow = aburo/driver:run(source: "input-lines()\n! line l |> consume-line(value: l): c0 |> consume-line(value: c0): c1 |> consume-line(value: c1): c2 |> consume-line(value: c2): c3 |> consume-line(value: c3): c4 |> consume-line(value: c4): c5 |> consume-line(value: c5): c6 |> consume-line(value: c6): c7 |> consume-line(value: c7): c8 |> consume-line(value: c8): c9 |> consume-line(value: c9): c10 |> consume-line(value: c10): c11 |> consume-line(value: c11): c12 |> consume-line(value: c12): c13 |> consume-line(value: c13): c14 |> consume-line(value: c14): c15 |> consume-line(value: c15): c16 |> consume-line(value: c16): c17 |> consume-line(value: c17): c18 |> consume-line(value: c18): c19 |> consume-line(value: c19): c20 |> consume-line(value: c20): c21 |> consume-line(value: c21): c22 |> consume-line(value: c22): c23 |> consume-line(value: c23): c24 |> consume-line(value: c24): c25 |> consume-line(value: c25): c26 |> consume-line(value: c26): c27 |> consume-line(value: c27): c28 |> consume-line(value: c28): c29 |> consume-line(value: c29): c30 |> consume-line(value: c30): c31\n| done n |> finish-lines(value: n)", scope: "aoc-day1-boundary-schedule-probe"): r -> r

run-exact-fit(): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.loweringnodecount == 33 and r.invocationcount == 64 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationnodes[0] == 0 and r.invocationactivations[0] == -1 and r.invocationnodes[1] == 1 and r.invocationactivations[1] == 0 and r.receiptactivations[62] == 1 and r.receiptactivations[63] == -1)
    | then |> std/io:print.ln("PASS BOUND-SCHEDULE-001 live-schedule-exact-fit width31 peak64 complete rolling-evidence-intact")
    | else |> std/io:print.ln("RED BOUND-SCHEDULE-001 exact-fit-shape-wrong complete={{ r.complete:d }} parse={{ r.parseverdict:d }} nodes={{ r.loweringnodecount:d }} invcount={{ r.invocationcount:d }} evalfc={{ r.evalfailurecount:d }} driverfc={{ r.driverfailurecount:d }} r62={{ r.receiptactivations[62]:d }} r63={{ r.receiptactivations[63]:d }}")

run-overflow(): r
|> if(r.complete == 0 and r.parseverdict == 0 and r.loweringnodecount == 34 and r.invocationcount == 33 and r.invocationnodes[0] == 0 and r.invocationactivations[0] == -1 and r.invocationnodes[1] == 1 and r.invocationactivations[1] == 0 and r.evalfailurecount == 1 and r.evalfailurenodes[0] == 0 and r.evalfailureclasses[0] == 5 and r.driverfailurecount == 0 and r.receiptnodes[0] == 0 and r.receiptkinds[0] == 1 and r.receiptplainints[0] == 900 and r.receiptactivations[0] == -1)
    | then |> std/io:print.ln("PASS BOUND-SCHEDULE-002 live-schedule-overflow width32 peak66 evaluator-class5 no-partial-crossing-generation")
    | else |> std/io:print.ln("RED BOUND-SCHEDULE-002 overflow-shape-wrong complete={{ r.complete:d }} parse={{ r.parseverdict:d }} nodes={{ r.loweringnodecount:d }} invcount={{ r.invocationcount:d }} evalfc={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverfc={{ r.driverfailurecount:d }} receipt0={{ r.receiptnodes[0]:d }} kind0={{ r.receiptkinds[0]:d }} payload0={{ r.receiptplainints[0]:d }} activation0={{ r.receiptactivations[0]:d }}")
