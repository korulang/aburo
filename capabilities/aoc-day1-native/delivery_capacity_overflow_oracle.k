// AOC-DAY1-BOUNDARY-DELIVERY — permanent fixed-width delivery-capacity
// oracle. Two sibling invocations of the same producer capability each emit
// 17 membrane-enclosed line deliveries, so no single invocation exceeds the
// substrate's 32-row invocation-local batch width. Cumulatively the producer
// emits 34 deliveries across the closed driver context. The first 17 rows are
// admitted (and are unmatched here by design, producing evaluator correlation
// evidence); the second 17-row batch crosses the driver's cumulative 32-row
// admission width. The driver must stop with admission failure class 6 before
// copying any of the second batch. Positive completion, truncation to 32, or
// silent dropping are all wrong.
//~ run
//~ expect: PASS BOUND-DELIVERY-001 admission-capacity-overflow class6 node1 activation-1 two-invocations no-third
//~ expect: PASS BOUND-DELIVERY-002 overflow-refusal-explicit complete0 unmatched17 class4 no-truncated-success

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    effectfixture: {{ ENTRY }}/../effect-fixtures
}

import aburo/driver
import effectfixture/input_lines_17
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day1-boundary-delivery-probe") {
    effectfixture.input_lines_17:input-lines-split -> input-lines-split
}

tor run-probe { } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
run-probe = aburo/driver:run(source: "input-lines-split()\ninput-lines-split()", scope: "aoc-day1-boundary-delivery-probe"): r -> r

run-probe(): r
|> if(r.invocationcount == 2 and r.invocationnodes[0] == 0 and r.invocationnodes[1] == 1 and r.invocationcaps[0] == 0 and r.invocationcaps[1] == 0 and r.invocationactivations[0] == -1 and r.invocationactivations[1] == -1 and r.driverfailurecount == 1 and r.driverfailurenodes[0] == 1 and r.driverfailureclasses[0] == 6 and r.driverfailureactivations[0] == -1)
    | then |> std/io:print.ln("PASS BOUND-DELIVERY-001 admission-capacity-overflow class6 node1 activation-1 two-invocations no-third")
    | else |> std/io:print.ln("RED BOUND-DELIVERY-001 admission-overflow-shape-wrong invcount={{ r.invocationcount:d }} driverfc={{ r.driverfailurecount:d }} node={{ r.driverfailurenodes[0]:d }} class={{ r.driverfailureclasses[0]:d }} activation={{ r.driverfailureactivations[0]:d }}")

run-probe(): r
|> if(r.complete == 0 and r.parseverdict == 0 and r.loweringnodecount == 2 and r.evalfailurecount == 17 and r.evalfailurenodes[0] == 0 and r.evalfailureclasses[0] == 4)
    | then |> std/io:print.ln("PASS BOUND-DELIVERY-002 overflow-refusal-explicit complete0 unmatched17 class4 no-truncated-success")
    | else |> std/io:print.ln("RED BOUND-DELIVERY-002 completion-or-unmatched-evidence-wrong complete={{ r.complete:d }} parse={{ r.parseverdict:d }} nodes={{ r.loweringnodecount:d }} evalfc={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }}")
