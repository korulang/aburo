// SCAN-PROBE v2 — k-encoded iteration scan. Each snapshot guard writes the
// loop payload itself (evidence the guard fired at all) plus powers.count
// and powers[1], and the default arm increments forest.count (iteration
// traffic counter) — separates guard-misfire from zero-readback.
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

std/runtime:register(scope: "scan-probe3") {
    allcap.grid_bits_all:grid-ints-all -> grid-ints-all
    hostcap.print_int:print-int -> print-int
}

aburo/driver:run(source: "store(rows, capacity: 256) {\n    bitmap: i64\n    row_index: i64\n}\n\nstore(powers, capacity: 64) {\n    value: i64\n}\n\ncapture(forest) {\n    width: 0\n    span: 0\n    count: 0\n}\n\ncapture(ev) {\n    k6: 0\n    c6: 0\n    v6: 0\n    k30: 0\n    c30: 0\n    v30: 0\n    k129: 0\n    c129: 0\n    v129: 0\n}\n\ngrid-ints-all()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [0 > v] |> captured {\n            forest.width: 0 - v\n        } |> captured {\n            forest.span: forest.width * forest.width\n        }\n        | default |> insert(rows) {\n            bitmap: v\n            row_index: rows.count\n        }\n    | done\n| done n |> for(0..forest.width + rows.count * forest.span)\n    ! each k |> switch()\n        | [k == 0] |> insert(powers) {\n            value: 1\n        }\n        | [forest.width > k] |> insert(powers) {\n            value: powers[k - 1].value * 2\n        }\n        | [k == 6] |> captured {\n            ev.k6: k\n        } |> captured {\n            ev.c6: forest.count\n        } |> captured {\n            ev.v6: powers[1].value\n        }\n        | [k == 30] |> captured {\n            ev.k30: k\n        } |> captured {\n            ev.c30: forest.count\n        } |> captured {\n            ev.v30: powers[1].value\n        }\n        | [k == 129] |> captured {\n            ev.k129: k\n        } |> captured {\n            ev.c129: forest.count\n        } |> captured {\n            ev.v129: powers[1].value\n        }\n        | default |> captured {\n            forest.count: forest.count + 1\n        }\n    | done |> print-int(value: ev.k6): a |> print-int(value: ev.c6): b |> print-int(value: ev.v6): c |> print-int(value: ev.k30): d |> print-int(value: ev.c30): e |> print-int(value: ev.v30): f |> print-int(value: ev.k129): g |> print-int(value: ev.c129): h |> print-int(value: ev.v129): i |> print-int(value: forest.count)\n", scope: "scan-probe3"): r1
|> std/io:print.ln("SCAN3 complete={{ r1.complete:d }} evalf={{ r1.evalfailurecount:d }} evalc0={{ r1.evalfailureclasses[0]:d }} k6={{ r1.receiptplainints[1]:d }} c6={{ r1.receiptplainints[2]:d }} v6={{ r1.receiptplainints[3]:d }} k30={{ r1.receiptplainints[4]:d }} c30={{ r1.receiptplainints[5]:d }} v30={{ r1.receiptplainints[6]:d }} k129={{ r1.receiptplainints[7]:d }} c129={{ r1.receiptplainints[8]:d }} v129={{ r1.receiptplainints[9]:d }} traffic={{ r1.receiptplainints[10]:d }}")
