// AOC-DAY1-L08-STORE-STREAM — red-first oracle for store execution
// scheduling across streaming admissions, lane L08's execution half. Real
// Aburo source declares one integer-row store, inserts one row per streamed
// line activation, and terminal control emits the live row count through
// print-int. Transport is not hand-constructed: this must run through
// parse→lower→driver→membrane→evaluate with the registered host producer
// emitting two real line deliveries.
//
// Question pressured: do insertion rows (unified write kind 3) reach an
// honest execution lane — arm-write ownership derived from the merged write
// metadata, one dense appended row per activation generation, live count
// advancing across streaming admissions — so the terminal print reads
// exactly 2?
//
// The two-line host fixture is generic transport machinery, not puzzle
// logic. Expected host-visible decimal output is the count of rows inserted
// by its two deliveries. The PASS line intentionally does not carry that
// decimal digit.
//~ run
//~ expect: 2
//~ expect: PASS L08S-001 driver-stream-insertion-scheduling terminal-count-print complete no-eval-or-driver-failure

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

std/runtime:register(scope: "aoc-day1-l08-store-stream") {
    effectfixture.input_lines:input-lines -> input-lines
    hostcap.print_int:print-int -> print-int
}

aburo/driver:run(source: "store(freqs, capacity: 4) {\n    id: i64\n    count: i64\n}\n\ninput-lines()\n! line l |> insert(freqs) {\n    id: 7\n    count: 1\n}\n| done n |> print-int(value: freqs.count)", scope: "aoc-day1-l08-store-stream"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L08S-001 driver-stream-insertion-scheduling terminal-count-print complete no-eval-or-driver-failure")
    | else |> std/io:print.ln("RED L08S-001 driver-store-stream-evidence-wrong complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }}")
