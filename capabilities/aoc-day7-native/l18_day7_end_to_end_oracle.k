// AOC-DAY7-L18 — native vertical oracle, both reference parts.
// Host fixtures own text parsing, output-order wire interning, integer tuple
// transport, and answer-wire naming metadata only. Rule storage, readiness,
// all 16-bit gate semantics, bounded fixpoint relaxation, wire-a capture,
// wire-b override, and answer extraction are Aburo source text below.
// print-int owns only host-visible decimal output.
//~ run
//~ expect: 72
//~ expect: 507
//~ expect: 492
//~ expect: 114
//~ expect: 65412
//~ expect: 65079
//~ expect: PASS L18-p1 native-fixpoint-part1 complete-no-failure
//~ expect: 40149
//~ expect: PASS L18-p2 native-fixpoint-part2 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    p2cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/gate_ints_part1
import p2cap/gate_ints_part2
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day7-l18-p1") {
    p1cap.gate_ints_part1:gate-ints-part1 -> gate-ints-part1
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day7-l18-p2") {
    p2cap.gate_ints_part2:gate-ints-part2 -> gate-ints-part2
    day1cap.print_int:print-int -> print-int
}

tor day7-p1-source { } -> string
day7-p1-source -> "store(rules, capacity: 340) {\n    bits: i64\n}\n\nstore(wires, capacity: 340) {\n    bits: i64\n}\n\ncapture(inp) {\n    tag: 0\n    phase: 0\n}\n\ncapture(st) {\n    meta: 0\n    a1: 0\n    aid: 0\n    bid: 0\n}\n\ncapture(calc) {\n    row: 0\n    pa: 0\n    pb: 0\n    outid: 0\n    parow: 0\n    pbrow: 0\n    outrow: 0\n    aval: 0\n    bval: 0\n    ready: 0\n    res: 0\n    pass: 0\n    j: 0\n    first: 0\n}\n\ngate-ints-part1()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [v + 1024 == 0] |> captured {\n            inp.phase: 0\n        }\n        | [0 > v] |> captured {\n            inp.tag: 0 - v\n            inp.phase: 1\n        }\n        | [inp.phase * inp.tag == 768] |> captured {\n            st.meta: v\n            st.aid: v & 511\n            st.bid: (v >> 9) & 511\n            inp.phase: 0\n        }\n        | [inp.phase == 1] |> insert(rules) {\n            bits: inp.tag + (v << 6)\n        } |> insert(wires) {\n            bits: 0\n        } |> captured {\n            inp.phase: 0\n        }\n    | done\n| done n |> for(0..8 * rules.count)\n    ! each k |> captured {\n        calc.j: k % rules.count\n    } |>     captured {\n        calc.row: rules[calc.j].bits\n    } |> captured {\n        calc.pa: (calc.row >> 6) & 131071\n        calc.pb: (calc.row >> 23) & 131071\n        calc.outid: (calc.row >> 40) & 511\n    } |> captured {\n        calc.parow: wires[(calc.pa / 2) * (calc.pa % 2)].bits\n        calc.pbrow: wires[(calc.pb / 2) * (calc.pb % 2)].bits\n        calc.outrow: wires[calc.outid].bits\n    } |> captured {\n        calc.aval: (1 - (calc.pa % 2)) * (calc.pa / 2) + (calc.pa % 2) * ((calc.parow >> 1) & 65535)\n        calc.bval: (1 - (calc.pb % 2)) * (calc.pb / 2) + (calc.pb % 2) * ((calc.pbrow >> 1) & 65535)\n        calc.ready: (1 - (calc.outrow & 1)) * ((1 - (calc.pa % 2)) + (calc.pa % 2) * (calc.parow & 1)) * ((1 - (calc.pb % 2)) + (calc.pb % 2) * (calc.pbrow & 1))\n    } |> captured {\n        calc.res: calc.aval * (calc.row & 1) + (calc.aval & calc.bval) * ((calc.row & 2) / 2) + (calc.aval | calc.bval) * ((calc.row & 4) / 4) + ((calc.aval << (calc.bval & 63)) & 65535) * ((calc.row & 8) / 8) + ((calc.aval >> (calc.bval & 63)) & 65535) * ((calc.row & 16) / 16) + (calc.aval ^ 65535) * ((calc.row & 32) / 32)\n    } |> stored {\n        wires[calc.outid].bits: calc.outrow + calc.ready * ((1 + (calc.res << 1)) - calc.outrow)\n    } |> captured {\n        calc.j: calc.j\n    }\n    | done |> print-int(value: (wires[st.meta & 511].bits >> 1) & 65535)\n| failed f |> print-int(value: f)"

day7-p1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day7-l18-p1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L18-p1 native-fixpoint-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L18-p1 complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} exoverflow={{ l.exproverflow:d }} writes={{ l.writecount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} armoverflow={{ l.armoverflow:d }}")

tor day7-p2-source { } -> string
day7-p2-source -> "store(rules, capacity: 340) {\n    bits: i64\n}\n\nstore(wires, capacity: 340) {\n    bits: i64\n}\n\ncapture(inp) {\n    tag: 0\n    phase: 0\n}\n\ncapture(st) {\n    meta: 0\n    a1: 0\n    aid: 0\n    bid: 0\n}\n\ncapture(calc) {\n    row: 0\n    pa: 0\n    pb: 0\n    outid: 0\n    parow: 0\n    pbrow: 0\n    outrow: 0\n    aval: 0\n    bval: 0\n    ready: 0\n    res: 0\n    pass: 0\n    j: 0\n    first: 0\n}\n\ngate-ints-part2()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [v + 1024 == 0] |> captured {\n            inp.phase: 0\n        }\n        | [0 > v] |> captured {\n            inp.tag: 0 - v\n            inp.phase: 1\n        }\n        | [inp.phase * inp.tag == 768] |> captured {\n            st.meta: v\n            st.aid: v & 511\n            st.bid: (v >> 9) & 511\n            inp.phase: 0\n        }\n        | [inp.phase == 1] |> insert(rules) {\n            bits: inp.tag + (v << 6)\n        } |> insert(wires) {\n            bits: 0\n        } |> captured {\n            inp.phase: 0\n        }\n    | done\n| done n |> for(0..257 * rules.count)\n    ! each k |> captured {\n        calc.pass: k / rules.count\n        calc.j: k % rules.count\n    } |> switch()\n        | [calc.pass == 128] |>             captured {\n                calc.first: 1 / ((calc.j * calc.j) + 1)\n            } |> captured {\n                st.a1: st.a1 + calc.first * ((wires[st.aid].bits >> 1) & 65535)\n                calc.outid: (rules[calc.j].bits >> 40) & 511\n            } |> stored {\n                wires[calc.outid].bits: (1 / (((calc.outid - st.bid) * (calc.outid - st.bid)) + 1)) * (1 + (st.a1 << 1))\n            } |> captured {\n                calc.j: calc.j\n            }\n        | default |>             captured {\n                calc.row: rules[calc.j].bits\n            } |> captured {\n                calc.pa: (calc.row >> 6) & 131071\n                calc.pb: (calc.row >> 23) & 131071\n                calc.outid: (calc.row >> 40) & 511\n            } |> captured {\n                calc.parow: wires[(calc.pa / 2) * (calc.pa % 2)].bits\n                calc.pbrow: wires[(calc.pb / 2) * (calc.pb % 2)].bits\n                calc.outrow: wires[calc.outid].bits\n            } |> captured {\n                calc.aval: (1 - (calc.pa % 2)) * (calc.pa / 2) + (calc.pa % 2) * ((calc.parow >> 1) & 65535)\n                calc.bval: (1 - (calc.pb % 2)) * (calc.pb / 2) + (calc.pb % 2) * ((calc.pbrow >> 1) & 65535)\n                calc.ready: (1 - (calc.outrow & 1)) * ((1 - (calc.pa % 2)) + (calc.pa % 2) * (calc.parow & 1)) * ((1 - (calc.pb % 2)) + (calc.pb % 2) * (calc.pbrow & 1))\n            } |> captured {\n                calc.res: calc.aval * (calc.row & 1) + (calc.aval & calc.bval) * ((calc.row & 2) / 2) + (calc.aval | calc.bval) * ((calc.row & 4) / 4) + ((calc.aval << (calc.bval & 63)) & 65535) * ((calc.row & 8) / 8) + ((calc.aval >> (calc.bval & 63)) & 65535) * ((calc.row & 16) / 16) + (calc.aval ^ 65535) * ((calc.row & 32) / 32)\n            } |> stored {\n                wires[calc.outid].bits: calc.outrow + calc.ready * ((1 + (calc.res << 1)) - calc.outrow)\n            } |> captured {\n                calc.j: calc.j\n            }\n    | done |> print-int(value: (wires[st.aid].bits >> 1) & 65535)\n| failed f |> print-int(value: f)"

day7-p2-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day7-l18-p2"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L18-p2 native-fixpoint-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L18-p2 complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} exoverflow={{ l.exproverflow:d }} writes={{ l.writecount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} armoverflow={{ l.armoverflow:d }}")

