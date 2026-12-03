// AOC-DAY1-L04/L06-CONTROL-STREAM — red-first oracle for control execution
// semantics in the evaluator: switch() guard dispatch with written-order
// first-true selection, and bounded integer-range for iteration, composed
// inside streamed effect activations. Real Aburo source runs the full
// pipeline: parse→lower→driver→membrane→evaluate with the registered host
// producer emitting three real deliveries 40, 41, 40.
//
// The program is the honest Day 1 upsert/scan shape. Per delivery, a bounded
// for scans the frequency store comparing each row's id against the delivery
// value; a match increments the row through a switch-selected indexed write
// and counts the match event in a capture. After each scan, a second switch
// selects insert-or-skip: when no row matched (hit count did not advance),
// default inserts the new row; otherwise the prev watermark catches up. When
// the stream completes, a second bounded for scans the store counting rows
// with frequency above one, and print-int emits exactly 1.
//
// Question pressured: do guard expressions evaluate against current state,
// does first-true-guard branch selection run exactly one branch in written
// order, does bounded for iterate the half-open range with the loop payload
// bound per iteration — nested one level inside effect arms — so the
// upserted frequencies are honestly 2 for value 40 and 1 for value 41, and
// the terminal scan counts exactly one row with frequency above one?
//
// The three-line host fixture is generic transport machinery, not puzzle
// logic. Expected host-visible decimal output is exactly one line `1`.
//~ run
//~ expect: 1
//~ expect: PASS CTL-001 control-stream-upsert-scan terminal-print complete no-eval-or-driver-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    effectfixture: {{ ENTRY }}/../effect-fixtures
    hostcap: {{ ENTRY }}
}

import aburo/driver
import effectfixture/input_lines_upsert
import hostcap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day1-l0406-control-stream") {
    effectfixture.input_lines_upsert:input-lines -> input-lines
    hostcap.print_int:print-int -> print-int
}

aburo/driver:run(source: "capture(acc) {\n    hit: 0\n    prev: 0\n    dup: 0\n}\n\nstore(freqs, capacity: 8) {\n    id: i64\n    count: i64\n}\n\ninput-lines()\n! line l |> for(0..freqs.count)\n    ! each i |> switch()\n        | [freqs[i].id == l] |> stored {\n            freqs[i].count: freqs[i].count + 1\n        } |> captured {\n            acc.hit: acc.hit + 1\n        }\n    | done |> switch()\n        | [acc.hit > acc.prev] |> captured {\n            acc.prev: acc.hit\n        }\n        | default |> insert(freqs) {\n            id: l\n            count: 1\n        }\n| done n |> for(0..freqs.count)\n    ! each i |> switch()\n        | [freqs[i].count > 1] |> captured {\n            acc.dup: acc.dup + 1\n        }\n    | done |> print-int(value: acc.dup)\n", scope: "aoc-day1-l0406-control-stream"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS CTL-001 control-stream-upsert-scan terminal-print complete no-eval-or-driver-failure")
    | else |> std/io:print.ln("RED CTL-001 control-stream-evidence-wrong complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }}")
