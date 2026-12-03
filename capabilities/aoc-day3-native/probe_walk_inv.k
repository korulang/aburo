// COUNT-IN-INDEX-PIN — red-first pin for an evaluator semantics gap measured
// 2026-12-05 in the day3 vertical: an indexed store read whose INDEX
// EXPRESSION contains the store's own count metadata leaf
// (powers[powers.count - 1].value) mis-evaluates inside nested control
// (stream-arm done-chained for, switch arm, insert initializer). Measured
// evidence in this lane (probe rounds 5): the doubling insert
// value: powers[powers.count - 1].value * 2 writes rows 1,0,2,0,4 over
// iterations k=0..4 where honest doubling is 1,2,4,8,16; the SAME program
// with payload-binding index powers[k - 1] writes exactly 1,2,4,8,16.
// powers.count as a bare initializer leaf (powers.count + 100) and fixed-index
// store reads in initializers (powers[0].value + 100) are both green, so the
// gap is specifically the count leaf nested inside the index expression.
//
// This oracle pins the CORRECT semantics: it is red on the lane base and must
// flip green when the evaluator's index-expression evaluation is fixed. It
// must not be edited green.
//~ run
//~ expect: probe


std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    allcap: {{ ENTRY }}
    hostcap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import allcap/grid_bits_all
import hostcap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "pin-bareleaf") {
    allcap.grid_bits_all:grid-ints-all -> grid-ints-all
    hostcap.print_int:print-int -> print-int
}

// Minimal shape: one doubling loop over a width-5 stream, count-in-index
// initializer, then a single-iteration default arm accumulating
// powers[1]*10 + powers[2] into a capture printed at done. Honest: 24.
aburo/driver:run(source: "store(rows, capacity: 256) {\n    bitmap: i64\n    row_index: i64\n}\n\nstore(powers, capacity: 64) {\n    value: i64\n}\n\ncapture(forest) {\n    width: 0\n    span: 0\n    count: 0\n}\n\ncapture(ev) {\n    p4: 0\n    pc: 0\n}\n\ngrid-ints-all()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [0 > v] |> captured {\n            forest.width: 0 - v\n        } |> captured {\n            forest.span: forest.width * forest.width\n        }\n        | default |> insert(rows) {\n            bitmap: v\n            row_index: rows.count\n        }\n    | done\n| done n |> for(0..forest.width + 1)\n    ! each k |> switch()\n        | [k == 0] |> insert(powers) {\n            value: 1\n        }\n        | [forest.width > k] |> insert(powers) {\n            value: powers[powers.count - 1].value * 2\n        }\n        | default |> captured {\n            forest.count: forest.count + powers[1].value * 10 + powers[2].value + powers[3].value + powers[4].value\n            ev.p4: 7\n        }\n    | done |> print-int(value: ev.p4): pa |> print-int(value: ev.pc): pb |> print-int(value: forest.count)\n", scope: "pin-bareleaf"): rb
|> std/io:print.ln("B complete={{ rb.complete:d }} parse={{ rb.parseverdict:d }} evalf={{ rb.evalfailurecount:d }} evalc0={{ rb.evalfailureclasses[0]:d }} driverf={{ rb.driverfailurecount:d }} inv={{ rb.invocationcount:d }} w1={{ rb.receiptplainints[1]:d }} w2={{ rb.receiptplainints[2]:d }} w3={{ rb.receiptplainints[3]:d }} driverc0={{ rb.driverfailureclasses[0]:d }}")

aburo/driver:run(source: "store(rows, capacity: 256) {\n    bitmap: i64\n    row_index: i64\n}\n\nstore(powers, capacity: 64) {\n    value: i64\n}\n\ncapture(forest) {\n    width: 0\n    span: 0\n    count: 0\n}\n\ncapture(ev) {\n    p4: 0\n    pc: 0\n}\n\ngrid-ints-all()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [0 > v] |> captured {\n            forest.width: 0 - v\n        } |> captured {\n            forest.span: forest.width * forest.width\n        }\n        | default |> insert(rows) {\n            bitmap: v\n            row_index: rows.count\n        }\n    | done\n| done n |> for(0..forest.width + 1)\n    ! each k |> switch()\n        | [k == 0] |> insert(powers) {\n            value: 1\n        }\n        | [forest.width > k] |> insert(powers) {\n            value: powers[powers.count - 1].value * 2\n        }\n        | default |> captured {\n            ev.p4: 7\n            forest.count: forest.count + powers[1].value * 10 + powers[2].value + powers[3].value + powers[4].value\n        }\n    | done |> print-int(value: ev.p4): pa |> print-int(value: ev.pc): pb |> print-int(value: forest.count)\n", scope: "pin-bareleaf"): rc
|> std/io:print.ln("C complete={{ rc.complete:d }} parse={{ rc.parseverdict:d }} evalf={{ rc.evalfailurecount:d }} evalc0={{ rc.evalfailureclasses[0]:d }} driverf={{ rc.driverfailurecount:d }} inv={{ rc.invocationcount:d }} w1={{ rc.receiptplainints[1]:d }} w2={{ rc.receiptplainints[2]:d }} w3={{ rc.receiptplainints[3]:d }} driverc0={{ rc.driverfailureclasses[0]:d }}")

aburo/driver:run(source: "store(rows, capacity: 256) {\n    bitmap: i64\n    row_index: i64\n}\n\nstore(powers, capacity: 64) {\n    value: i64\n}\n\ncapture(forest) {\n    width: 0\n    span: 0\n    count: 0\n}\n\ncapture(ev) {\n    p4: 0\n    pc: 0\n}\n\ngrid-ints-all()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [0 > v] |> captured {\n            forest.width: 0 - v\n        } |> captured {\n            forest.span: forest.width * forest.width\n        }\n        | default |> insert(rows) {\n            bitmap: v\n            row_index: rows.count\n        }\n    | done\n| done n |> for(0..forest.width + 1)\n    ! each k |> switch()\n        | [k == 0] |> insert(powers) {\n            value: 1\n        }\n        | [forest.width > k] |> insert(powers) {\n            value: powers[powers.count - 1].value * 2\n        }\n        | default |> captured {\n            forest.count: forest.count + powers[1].value * 10 + powers[2].value + powers[3].value + powers[4].value\n            ev.p4: powers[4].value\n            ev.pc: powers.count\n        }\n    | done |> print-int(value: ev.p4): pa |> print-int(value: ev.pc): pb |> print-int(value: forest.count)\n", scope: "pin-bareleaf"): rd
|> std/io:print.ln("D complete={{ rd.complete:d }} parse={{ rd.parseverdict:d }} evalf={{ rd.evalfailurecount:d }} evalc0={{ rd.evalfailureclasses[0]:d }} driverf={{ rd.driverfailurecount:d }} inv={{ rd.invocationcount:d }} w1={{ rd.receiptplainints[1]:d }} w2={{ rd.receiptplainints[2]:d }} w3={{ rd.receiptplainints[3]:d }} driverc0={{ rd.driverfailureclasses[0]:d }}")

