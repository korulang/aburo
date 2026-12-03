// MICRO-PROBE w1 — wide-loop state degradation bisect. One wide loop of 130
// iterations. Capture increment in default arm (threading evidence), disjoint
// snapshot guard arms at k=30 and k=100 (loop-reach + in-loop readback),
// insert guard arm for k<10 (store persistence). Honest expectations:
//   k30=30 c30=20 p30=10 v30=3  k100=100 c100=90 p100=10 v100=3  acc=120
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

std/runtime:register(scope: "micro-probe") {
    allcap.grid_bits_all:grid-ints-all -> grid-ints-all
    hostcap.print_int:print-int -> print-int
}

aburo/driver:run(source: "store(powers, capacity: 64) {\n    value: i64\n}\n\ncapture(acc) {\n    count: 0\n}\n\ncapture(ev) {\n    k30: 0\n    c30: 0\n    p30: 0\n    v30: 0\n    k100: 0\n    c100: 0\n    p100: 0\n    v100: 0\n}\n\ngrid-ints-all()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | default |> captured {\n            acc.count: 0\n        }\n    | done n |> for(0..130)\n    ! each k |> switch()\n        | [k == 30] |> captured {\n            ev.k30: k\n        } |> captured {\n            ev.c30: acc.count\n        } |> captured {\n            ev.p30: powers.count\n        } |> captured {\n            ev.v30: powers[3].value\n        } |> captured {\n            acc.count: acc.count + 1\n        }\n        | [k == 100] |> captured {\n            ev.k100: k\n        } |> captured {\n            ev.c100: acc.count\n        } |> captured {\n            ev.p100: powers.count\n        } |> captured {\n            ev.v100: powers[3].value\n        } |> captured {\n            acc.count: acc.count + 1\n        }\n        | [10 > k] |> insert(powers) {\n            value: k\n        }\n        | default |> captured {\n            acc.count: acc.count + 1\n        }\n    | done |> print-int(value: ev.k30): a |> print-int(value: ev.c30): b |> print-int(value: ev.p30): c |> print-int(value: ev.v30): d |> print-int(value: ev.k100): e |> print-int(value: ev.c100): f |> print-int(value: ev.p100): g |> print-int(value: ev.v100): h |> print-int(value: acc.count)\n", scope: "micro-probe"): r1
|> std/io:print.ln("MICRO complete={{ r1.complete:d }} evalf={{ r1.evalfailurecount:d }} evalc0={{ r1.evalfailureclasses[0]:d }} k30={{ r1.receiptplainints[1]:d }} c30={{ r1.receiptplainints[2]:d }} p30={{ r1.receiptplainints[3]:d }} v30={{ r1.receiptplainints[4]:d }} k100={{ r1.receiptplainints[5]:d }} c100={{ r1.receiptplainints[6]:d }} p100={{ r1.receiptplainints[7]:d }} v100={{ r1.receiptplainints[8]:d }} acc={{ r1.receiptplainints[9]:d }}")
