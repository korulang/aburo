// PROBE-TRIMMED round 7 — wide-loop bisection. T22: k-1 doubling in the
// WIDE loop bound (forest.width + rows.count * forest.span), default arm
// overwrites evidence captures with powers row values; prints measure
// whether doubling survives wide iteration. T23: full fixed calc arithmetic
// but bit-extraction divisions replaced by raw reads — tests capture-field
// arithmetic and capture-in-index reads in the wide loop with zero division
// by store values anywhere (only capture-field and literal divisors).
//~ run
//~ expect: ZZZFORCEFAIL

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

std/runtime:register(scope: "probe-t25") {
    allcap.grid_bits_all:grid-ints-all -> grid-ints-all
    hostcap.print_int:print-int -> print-int
}

aburo/driver:run(source: "store(rows, capacity: 256) {\n    bitmap: i64\n    row_index: i64\n}\n\nstore(powers, capacity: 64) {\n    value: i64\n}\n\ncapture(forest) {\n    width: 0\n    span: 0\n    count: 0\n}\n\ncapture(ev) {\n    p1: 0\n    p4: 0\n    pc: 0\n}\n\ngrid-ints-all()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [0 > v] |> captured {\n            forest.width: 0 - v\n        } |> captured {\n            forest.span: forest.width * forest.width\n        }\n        | default |> insert(rows) {\n            bitmap: v\n            row_index: rows.count\n        }\n    | done\n| done n |> for(0..rows.count * forest.width)\n    ! each k |> switch()\n        | [k == 0] |> insert(powers) {\n            value: 1\n        }\n        | [forest.width > k] |> insert(powers) {\n            value: powers[k - 1].value * 2\n        }\n        | default |> captured {\n            ev.p1: powers[1].value\n            ev.p4: powers[4].value\n            ev.pc: powers.count\n        }\n    | done |> print-int(value: ev.p1): a |> print-int(value: ev.p4): b |> print-int(value: ev.pc)\n", scope: "probe-t25"): r22
|> if(r22.complete == 1 and r22.evalfailurecount == 0)
    | then |> std/io:print.ln("T22 complete p1={{ r22.receiptplainints[1]:d }} p4={{ r22.receiptplainints[2]:d }} pc={{ r22.receiptplainints[3]:d }}")
    | else |> std/io:print.ln("T22 red complete={{ r22.complete:d }} parse={{ r22.parseverdict:d }} evalf={{ r22.evalfailurecount:d }} evalc0={{ r22.evalfailureclasses[0]:d }} driverf={{ r22.driverfailurecount:d }} driverc0={{ r22.driverfailureclasses[0]:d }} inv={{ r22.invocationcount:d }} r0={{ r22.receiptplainints[0]:d }} r1={{ r22.receiptplainints[1]:d }} r2={{ r22.receiptplainints[2]:d }} r3={{ r22.receiptplainints[3]:d }}")
