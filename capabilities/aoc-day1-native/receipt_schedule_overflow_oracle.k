// AOC-DAY1-BOUNDARY-SCHEDULE — permanent fixed-width schedule/receipt
// overflow oracle. The canonical single-producer consume/count topology is
// fed exactly 32 line deliveries, the largest batch admitted by the 32-row
// delivery width. If evaluation dispatched that shape positively it would
// need 66 invocation/receipt rows: producer, two handler invocations for each
// of generations 0..31, and terminal done. The ruled evaluator schedule width
// is 64 rows, so positive dispatch is impossible. The required evidence is
// loud schedule-capacity failure before any handler dispatch — never scan
// truncation, a partial generation, silent receipt dropping, or terminal
// completion. Measured shape pinned here: evaluator failure class 5 at the
// producer row, exactly one invocation/receipt (the producer), no driver
// failure, no completion. Driver receipt class 2 remains a defensive seam but
// is unreachable without evaluator schedule corruption because receipt rows
// are one-per-instance under the same 64-row width.
//~ run
//~ expect: PASS BOUND-SCHEDULE-001 schedule-capacity-overflow evaluator-class5 producer-only no-positive-dispatch
//~ expect: PASS BOUND-SCHEDULE-002 receipt-overflow-loud-evidence complete0 no-driver-failure no-silent-drop

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    effectfixture: {{ ENTRY }}/../effect-fixtures
}

import aburo/driver
import effectfixture/input_lines_32
import std/runtime
import std/io

pub tor consume-line { value: i64 } -> i64
consume-line -> value

pub tor count-line { value: i64 } -> i64
count-line -> value

pub tor finish-lines { value: i64 } -> i64
finish-lines -> value

std/runtime:register(scope: "aoc-day1-boundary-schedule-probe") {
    effectfixture.input_lines_32:input-lines-full -> input-lines-full
    consume-line
    count-line
    finish-lines
}

tor run-probe { } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
run-probe = aburo/driver:run(source: "input-lines-full()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", scope: "aoc-day1-boundary-schedule-probe"): r -> r

run-probe(): r
|> if(r.invocationcount == 1 and r.invocationnodes[0] == 0 and r.invocationcaps[0] == 0 and r.invocationactivations[0] == -1 and r.evalfailurecount == 1 and r.evalfailurenodes[0] == 0 and r.evalfailureclasses[0] == 5)
    | then |> std/io:print.ln("PASS BOUND-SCHEDULE-001 schedule-capacity-overflow evaluator-class5 producer-only no-positive-dispatch")
    | else |> std/io:print.ln("RED BOUND-SCHEDULE-001 schedule-overflow-shape-wrong invcount={{ r.invocationcount:d }} evalfc={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }}")

run-probe(): r
|> if(r.complete == 0 and r.parseverdict == 0 and r.loweringnodecount == 4 and r.driverfailurecount == 0 and r.receiptnodes[0] == 0 and r.receiptkinds[0] == 1 and r.receiptplainints[0] == 900 and r.receiptactivations[0] == -1)
    | then |> std/io:print.ln("PASS BOUND-SCHEDULE-002 receipt-overflow-loud-evidence complete0 no-driver-failure no-silent-drop")
    | else |> std/io:print.ln("RED BOUND-SCHEDULE-002 completion-receipt-or-driver-evidence-wrong complete={{ r.complete:d }} parse={{ r.parseverdict:d }} nodes={{ r.loweringnodecount:d }} driverfc={{ r.driverfailurecount:d }} receipt0={{ r.receiptnodes[0]:d }} kind0={{ r.receiptkinds[0]:d }} payload0={{ r.receiptplainints[0]:d }} activation0={{ r.receiptactivations[0]:d }}")
