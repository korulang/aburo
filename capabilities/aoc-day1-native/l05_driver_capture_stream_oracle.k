// AOC-DAY1-L05-DRIVER — minimal red-first oracle for the first missing
// composition piece beneath the native frequency vertical. Real Aburo source
// seeds one capture, increments it once in each streamed line activation, and
// terminal control emits the accumulated count through print-int. Unlike
// l05_capture_join_oracle.k, transport is not hand-constructed: this must run
// through parse→lower→driver→membrane→evaluate with the registered host
// producer emitting two real line deliveries.
//
// The two-line host fixture is generic transport machinery, not puzzle logic.
// Expected host-visible decimal output is the count of its two deliveries.
// The PASS line intentionally does not carry that decimal digit.
//~ run
//~ expect: 2
//~ expect: PASS L05D-001 driver-stream-capture-persistence terminal-print complete no-eval-or-driver-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    effectfixture: {{ ENTRY }}/../effect-fixtures
    hostcap: {{ ENTRY }}
}

import aburo/driver
import effectfixture/input_lines
import hostcap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day1-l05-driver-capture") {
    effectfixture.input_lines:input-lines -> input-lines
    hostcap.print_int:print-int -> print-int
}

aburo/driver:run(source: "capture(acc) {\n    count: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.count: acc.count + 1\n}\n| done n |> print-int(value: acc.count)", scope: "aoc-day1-l05-driver-capture"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L05D-001 driver-stream-capture-persistence terminal-print complete no-eval-or-driver-failure")
    | else |> std/io:print.ln("RED L05D-001 driver-capture-stream-evidence-wrong complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} driverf={{ r.driverfailurecount:d }} inv={{ r.invocationcount:d }}")
