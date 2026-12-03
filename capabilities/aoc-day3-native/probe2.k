// PROBE2 — capture-threading threshold scan. Wide literal loop for(0..130).
// Every arm increments acc.count exactly once; guard arms at k in
// 1,2,4,8,16,32,64,129 snapshot acc.count BEFORE the increment. Honest:
// cN = N at every guard, final acc = 130, evalf = 0. No stores in the wide
// loop — pure capture threading. Narrow loop copies scan_probe verbatim.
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

std/runtime:register(scope: "probe2") {
    allcap.grid_bits_all:grid-ints-all -> grid-ints-all
    hostcap.print_int:print-int -> print-int
}

aburo/driver:run(source: "store(rows, capacity: 256) {\n    bitmap: i64\n    row_index: i64\n}\n\ncapture(forest) {\n    width: 0\n    span: 0\n}\n\ncapture(acc) {\n    count: 0\n}\n\ncapture(ev) {\n    c1: 0\n    c2: 0\n    c4: 0\n    c8: 0\n    c16: 0\n    c32: 0\n    c64: 0\n    c129: 0\n}\n\ngrid-ints-all()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [0 > v] |> captured {\n            forest.width: 0 - v\n        } |> captured {\n            forest.span: forest.width * forest.width\n        }\n        | default |> insert(rows) {\n            bitmap: v\n            row_index: rows.count\n        }\n    | done n |> for(0..130)\n    ! each k |> switch()\n        | [k == 1] |> captured {\n            ev.c1: acc.count\n        } |> captured {\n            acc.count: acc.count + 1\n        }\n        | [k == 2] |> captured {\n            ev.c2: acc.count\n        } |> captured {\n            acc.count: acc.count + 1\n        }\n        | [k == 4] |> captured {\n            ev.c4: acc.count\n        } |> captured {\n            acc.count: acc.count + 1\n        }\n        | [k == 8] |> captured {\n            ev.c8: acc.count\n        } |> captured {\n            acc.count: acc.count + 1\n        }\n        | [k == 16] |> captured {\n            ev.c16: acc.count\n        } |> captured {\n            acc.count: acc.count + 1\n        }\n        | [k == 32] |> captured {\n            ev.c32: acc.count\n        } |> captured {\n            acc.count: acc.count + 1\n        }\n        | [k == 64] |> captured {\n            ev.c64: acc.count\n        } |> captured {\n            acc.count: acc.count + 1\n        }\n        | [k == 129] |> captured {\n            ev.c129: acc.count\n        } |> captured {\n            acc.count: acc.count + 1\n        }\n        | default |> captured {\n            acc.count: acc.count + 1\n        }\n    | done |> print-int(value: ev.c1): a |> print-int(value: ev.c2): b |> print-int(value: ev.c4): c |> print-int(value: ev.c8): d |> print-int(value: ev.c16): e |> print-int(value: ev.c32): f |> print-int(value: ev.c64): g |> print-int(value: ev.c129): h |> print-int(value: acc.count)\n", scope: "probe2"): r1
|> std/io:print.ln("PROBE2 complete={{ r1.complete:d }} evalf={{ r1.evalfailurecount:d }} evalc0={{ r1.evalfailureclasses[0]:d }} evaln0={{ r1.evalfailurenodes[0]:d }} c1={{ r1.receiptplainints[1]:d }} c2={{ r1.receiptplainints[2]:d }} c4={{ r1.receiptplainints[3]:d }} c8={{ r1.receiptplainints[4]:d }} c16={{ r1.receiptplainints[5]:d }} c32={{ r1.receiptplainints[6]:d }} c64={{ r1.receiptplainints[7]:d }} c129={{ r1.receiptplainints[8]:d }} acc={{ r1.receiptplainints[9]:d }}")
