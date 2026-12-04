// EVAL-PROBE — eval failure node/activation evidence for the chained oracle
// source. Same source string as l16 day3-source verbatim; diagnostics only.
//~ run
//~ expect: PROBE-DONE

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

std/runtime:register(scope: "aoc-day3-l16-all") {
    allcap.grid_bits_all:grid-ints-all -> grid-ints-all
    hostcap.print_int:print-int -> print-int
}

tor day3-source { } -> string
day3-source -> "store(rows, capacity: 256) {\n    bitmap: i64\n    row_index: i64\n}\n\nstore(powers, capacity: 64) {\n    value: i64\n}\n\ncapture(forest) {\n    width: 0\n    span: 0\n    count: 0\n}\n\ncapture(calc) {\n    q: 0\n    r: 0\n    c: 0\n    d: 0\n    br: 0\n    cr: 0\n    rowout: 0\n    sbr: 0\n    colout: 0\n    scr: 0\n    tl: 0\n    tr: 0\n    bl: 0\n    bb: 0\n}\n\ngrid-ints-all()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [0 > v] |> captured {\n            forest.width: 0 - v\n        } |> captured {\n            forest.span: forest.width * forest.width\n        }\n        | default |> insert(rows) {\n            bitmap: v\n            row_index: rows.count\n        }\n    | done\n| done n |> for(0..forest.width)\n    ! each k |> switch()\n        | [k == 0] |> insert(powers) {\n            value: 1\n        }\n        | [forest.width > k] |> insert(powers) {\n            value: powers[k - 1].value * 2\n        }\n        | default |> captured {\n            forest.count: forest.count\n        }\n    | done |> for(0..rows.count * forest.span)\n        ! each k |> switch()\n            | [0 < k + 1] |> captured {\n            calc.q: k\n        } |> captured {\n            calc.r: calc.q / forest.span\n            calc.c: (calc.q / forest.width) % forest.width\n            calc.d: calc.q % forest.width + 1\n        } |> captured {\n            calc.br: calc.r + calc.d\n            calc.cr: calc.c + calc.d\n        } |> captured {\n            calc.rowout: (calc.br - rows.count + 4096) / 4096\n            calc.colout: (calc.cr - forest.width + 4096) / 4096\n        } |> captured {\n            calc.sbr: calc.br - calc.rowout * rows.count\n            calc.scr: calc.cr - calc.colout * forest.width\n        } |> captured {\n            calc.tl: ((rows[calc.r].bitmap / powers[calc.c].value) % 2) * (1 - calc.rowout)\n            calc.tr: ((rows[calc.r].bitmap / powers[calc.scr].value) % 2) * (1 - calc.rowout) * (1 - calc.colout)\n            calc.bl: (rows[calc.sbr].bitmap / powers[calc.c].value) % 2\n            calc.bb: ((rows[calc.sbr].bitmap / powers[calc.scr].value) % 2) * (1 - calc.colout)\n        } |> captured {\n            forest.count: forest.count + calc.tl * calc.tr * calc.bl * calc.bb\n        }\n            | default |> captured {\n            forest.count: forest.count\n        }\n        | done |> print-int(value: forest.count)"

day3-source(): src
|> aburo/driver:run(source: src, scope: "aoc-day3-l16-all"): r
|> std/io:print.ln("E complete={{ r.complete:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc1={{ r.evalfailureclasses[1]:d }} evaln1={{ r.evalfailurenodes[1]:d }} driverf={{ r.driverfailurecount:d }} inv={{ r.invocationcount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }}")
|> std/io:print.ln("PROBE-DONE")
