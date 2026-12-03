// EXEC-TRACE-MIDSTREAM-GAP — measured pin of the current missing
// mid-stream observability surface. The Aburo source chains print-int inside
// each streamed line activation after a real capture write. Measured at the
// base tree, the program completes but the driver invokes only the producer
// and terminal print-int (invocationcount two): no generation-keyed print
// dispatch is scheduled inside the admission drain, so the intermediate
// capture values never become host-visible. This oracle pins that absence as
// gap evidence; it is not a semantic ruling that the behavior is desired.
//~ run
//~ expect: PASS TRACE-GAP-MIDSTREAM print-int-inside-generation-not-scheduled invocationcount2

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    effectfixture: {{ ENTRY }}/../effect-fixtures
    hostcap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import effectfixture/input_lines
import hostcap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "execution-trace-midstream") {
    effectfixture.input_lines:input-lines -> input-lines
    hostcap.print_int:print-int -> print-int
}

aburo/driver:run(source: "capture(acc) {\n    count: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.count: acc.count + 1\n} |> print-int(value: acc.count)\n| done n |> print-int(value: acc.count)", scope: "execution-trace-midstream"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 2)
    | then |> std/io:print.ln("PASS TRACE-GAP-MIDSTREAM print-int-inside-generation-not-scheduled invocationcount2")
    | else |> std/io:print.ln("RED TRACE-MID-001 midstream-print-driver-evidence complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} drivera0={{ r.driverfailureactivations[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }}")
