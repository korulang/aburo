// AOC-DAY1-STORE-CAPACITY-OVERFLOW-STREAM — red-first oracle for loud
// insertion-capacity failure evidence in the streaming execution path.
// Real Aburo source declares a capacity-4 integer-row store and inserts one
// row per streamed line activation; the host fixture emits thirty identical
// line-7 deliveries, so 26 insertions must refuse class 9 at count ==
// capacity. The loud shape pinned here: evaluation failure evidence
// accumulates across streaming admission windows instead of being silently
// overwritten per window, the run does not complete, exactly 26 class-9
// rows are counted once each (one per failing generation), the count clamp
// at 4 is the honest zero-partial-write residue, and the driver itself
// records no failure.
//~ run
//~ expect: 4
//~ expect: PASS STORECAP-STREAM-001 insertion-capacity-overflow-streaming loud-class9 26-rows no-complete zero-partial-writes

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    effectfixture: {{ ENTRY }}/../effect-fixtures
    hostcap: {{ ENTRY }}
}

import aburo/driver
import effectfixture/input_lines_30x7
import hostcap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day1-store-capacity-overflow-stream") {
    effectfixture.input_lines_30x7:input-lines-30x7 -> input-lines-30x7
    hostcap.print_int:print-int -> print-int
}

aburo/driver:run(source: "store(freqs, capacity: 4) {\n    id: i64\n    count: i64\n}\n\ninput-lines-30x7()\n! line l |> insert(freqs) {\n    id: 7\n    count: 1\n}\n| done n |> print-int(value: freqs.count)", scope: "aoc-day1-store-capacity-overflow-stream"): r
|> if(r.complete == 0 and r.parseverdict == 0 and r.evalfailurecount == 26 and r.evalfailureclasses[0] == 9 and r.evalfailureclasses[25] == 9 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS STORECAP-STREAM-001 insertion-capacity-overflow-streaming loud-class9 26-rows no-complete zero-partial-writes")
    | else |> std/io:print.ln("RED STORECAP-STREAM-001 insertion-capacity-overflow-streaming-wrong complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} inv={{ r.invocationcount:d }}")
