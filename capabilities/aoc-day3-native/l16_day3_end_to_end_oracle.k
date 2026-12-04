// AOC-DAY3-L16 — end-to-end native vertical oracle. Two public Foggy Forest
// vectors stream through the row-bitmap host fixtures as tagged plain ints;
// negative-width/row framing and character-to-bit positional encoding are
// input mechanics. Store construction, power-of-two doubling, flat index decoding,
// bounds normalization, bit extraction, corner conjunction, and accumulation
// below are Aburo source text. print-int owns only decimal host-visible output.
//
// Contract pinned from aoc2026/shell/caps.kz and tests/test_day03_vectors.py:
// count grid-aligned squares of side distance d >= 1 whose four exact corners
// (r,c), (r,c+d), (r+d,c), (r+d,c+d) are trees. Five all-tree rows of width
// five contain 30; the checked public five-square map contains 5.
//
// Membrane-shape assessment: delivering width and rows as distinct effect
// branches is the cleaner denotation, but the current evaluator explicitly
// loud-fails activations spanning distinct effect arms as unsupported topology
// (src/evaluator.k topology-fail). Per-cell delivery would avoid bitmap
// extraction but multiplies deliveries and still needs the same width framing.
// The negative-width integer stream is therefore the honest mainline shape
// here: one positional transport representation feeding one effect arm, with all square
// logic in Aburo. This is narrower than the ideal multi-branch membrane and is
// not silently generalized beyond rectangular grids of width at most 62.
//
// Expected host-visible stdout contains exactly two puzzle output lines, 30
// then 5, emitted by print-int. PASS lines avoid those decimal substrings.
//~ run
//~ expect: 30
//~ expect: 5
//~ expect: PASS L16-001 native-bitmap-foggy-forest all-trees complete-no-failure
//~ expect: PASS L16-002 native-bitmap-foggy-forest public-five-square complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    allcap: {{ ENTRY }}
    checkcap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import allcap/grid_bits_all
import checkcap/grid_bits_checker
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day3-l16-all") {
    allcap.grid_bits_all:grid-ints-all -> grid-ints-all
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day3-l16-checker") {
    checkcap.grid_bits_checker:grid-ints-checker -> grid-ints-checker
    day1cap.print_int:print-int -> print-int
}

tor day3-source { } -> string
day3-source -> "store(rows, capacity: 256) {\n    bitmap: i64\n    row_index: i64\n}\n\nstore(powers, capacity: 64) {\n    value: i64\n}\n\ncapture(forest) {\n    width: 0\n    span: 0\n    count: 0\n}\n\ncapture(calc) {\n    q: 0\n    r: 0\n    c: 0\n    d: 0\n    br: 0\n    cr: 0\n    rowout: 0\n    sbr: 0\n    colout: 0\n    scr: 0\n    tl: 0\n    tr: 0\n    bl: 0\n    bb: 0\n}\n\ngrid-ints-all()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [0 > v] |> captured {\n            forest.width: 0 - v\n        } |> captured {\n            forest.span: forest.width * forest.width\n        }\n        | default |> insert(rows) {\n            bitmap: v\n            row_index: rows.count\n        }\n    | done\n| done n |> for(0..forest.width)\n    ! each k |> switch()\n        | [k == 0] |> insert(powers) {\n            value: 1\n        }\n        | [forest.width > k] |> insert(powers) {\n            value: powers[k - 1].value * 2\n        }\n        | default |> captured {\n            forest.count: forest.count\n        }\n    | done |> for(0..rows.count * forest.span)\n        ! each k |> switch()\n            | [0 < k + 1] |> captured {\n            calc.q: k\n        } |> captured {\n            calc.r: calc.q / forest.span\n            calc.c: (calc.q / forest.width) % forest.width\n            calc.d: calc.q % forest.width + 1\n        } |> captured {\n            calc.br: calc.r + calc.d\n            calc.cr: calc.c + calc.d\n        } |> captured {\n            calc.rowout: (calc.br - rows.count + 4096) / 4096\n            calc.colout: (calc.cr - forest.width + 4096) / 4096\n        } |> captured {\n            calc.sbr: calc.br - calc.rowout * rows.count\n            calc.scr: calc.cr - calc.colout * forest.width\n        } |> captured {\n            calc.tl: ((rows[calc.r].bitmap / powers[calc.c].value) % 2) * (1 - calc.rowout)\n            calc.tr: ((rows[calc.r].bitmap / powers[calc.scr].value) % 2) * (1 - calc.rowout) * (1 - calc.colout)\n            calc.bl: (rows[calc.sbr].bitmap / powers[calc.c].value) % 2\n            calc.bb: ((rows[calc.sbr].bitmap / powers[calc.scr].value) % 2) * (1 - calc.colout)\n        } |> captured {\n            forest.count: forest.count + calc.tl * calc.tr * calc.bl * calc.bb\n        }\n            | default |> captured {\n            forest.count: forest.count\n        }\n        | done |> print-int(value: forest.count)"
tor day3-source-checker { } -> string
day3-source-checker -> "store(rows, capacity: 256) {\n    bitmap: i64\n    row_index: i64\n}\n\nstore(powers, capacity: 64) {\n    value: i64\n}\n\ncapture(forest) {\n    width: 0\n    span: 0\n    count: 0\n}\n\ncapture(calc) {\n    q: 0\n    r: 0\n    c: 0\n    d: 0\n    br: 0\n    cr: 0\n    rowout: 0\n    sbr: 0\n    colout: 0\n    scr: 0\n    tl: 0\n    tr: 0\n    bl: 0\n    bb: 0\n}\n\ngrid-ints-checker()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [0 > v] |> captured {\n            forest.width: 0 - v\n        } |> captured {\n            forest.span: forest.width * forest.width\n        }\n        | default |> insert(rows) {\n            bitmap: v\n            row_index: rows.count\n        }\n    | done\n| done n |> for(0..forest.width)\n    ! each k |> switch()\n        | [k == 0] |> insert(powers) {\n            value: 1\n        }\n        | [forest.width > k] |> insert(powers) {\n            value: powers[k - 1].value * 2\n        }\n        | default |> captured {\n            forest.count: forest.count\n        }\n    | done |> for(0..rows.count * forest.span)\n        ! each k |> switch()\n            | [0 < k + 1] |> captured {\n            calc.q: k\n        } |> captured {\n            calc.r: calc.q / forest.span\n            calc.c: (calc.q / forest.width) % forest.width\n            calc.d: calc.q % forest.width + 1\n        } |> captured {\n            calc.br: calc.r + calc.d\n            calc.cr: calc.c + calc.d\n        } |> captured {\n            calc.rowout: (calc.br - rows.count + 4096) / 4096\n            calc.colout: (calc.cr - forest.width + 4096) / 4096\n        } |> captured {\n            calc.sbr: calc.br - calc.rowout * rows.count\n            calc.scr: calc.cr - calc.colout * forest.width\n        } |> captured {\n            calc.tl: ((rows[calc.r].bitmap / powers[calc.c].value) % 2) * (1 - calc.rowout)\n            calc.tr: ((rows[calc.r].bitmap / powers[calc.scr].value) % 2) * (1 - calc.rowout) * (1 - calc.colout)\n            calc.bl: (rows[calc.sbr].bitmap / powers[calc.c].value) % 2\n            calc.bb: ((rows[calc.sbr].bitmap / powers[calc.scr].value) % 2) * (1 - calc.colout)\n        } |> captured {\n            forest.count: forest.count + calc.tl * calc.tr * calc.bl * calc.bb\n        }\n            | default |> captured {\n            forest.count: forest.count\n        }\n        | done |> print-int(value: forest.count)"


day3-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day3-l16-all"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L16-001 native-bitmap-foggy-forest all-trees complete-no-failure")
    | else |> std/io:print.ln("RED L16-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} driverf={{ r.driverfailurecount:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }}")
        |> std/io:print.ln("RED L16-001 lowering ak={{ l.armkinds[@as(usize, 0)]:d }},{{ l.armkinds[@as(usize, 1)]:d }},{{ l.armkinds[@as(usize, 2)]:d }},{{ l.armkinds[@as(usize, 3)]:d }} ai={{ l.armitems[@as(usize, 0)]:d }},{{ l.armitems[@as(usize, 1)]:d }},{{ l.armitems[@as(usize, 2)]:d }},{{ l.armitems[@as(usize, 3)]:d }} an={{ l.namestarts[@as(usize, 0)]:d }}..{{ l.nameends[@as(usize, 0)]:d }},{{ l.namestarts[@as(usize, 1)]:d }}..{{ l.nameends[@as(usize, 1)]:d }} ni={{ l.nodeitems[@as(usize, 0)]:d }},{{ l.nodeitems[@as(usize, 1)]:d }},{{ l.nodeitems[@as(usize, 2)]:d }} na={{ l.nodearms[@as(usize, 0)]:d }},{{ l.nodearms[@as(usize, 1)]:d }},{{ l.nodearms[@as(usize, 2)]:d }} nv={{ l.nodeverbstarts[@as(usize, 0)]:d }}..{{ l.nodeverbends[@as(usize, 0)]:d }},{{ l.nodeverbstarts[@as(usize, 1)]:d }}..{{ l.nodeverbends[@as(usize, 1)]:d }},{{ l.nodeverbstarts[@as(usize, 2)]:d }}..{{ l.nodeverbends[@as(usize, 2)]:d }}")

day3-source-checker(): src2
|> aburo/driver:run(source: src2, scope: "aoc-day3-l16-checker"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L16-002 native-bitmap-foggy-forest public-five-square complete-no-failure")
    | else |> std/io:print.ln("RED L16-002 checker-driver-evidence-wrong complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }}")
