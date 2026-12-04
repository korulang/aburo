// Diagnostic pin for the Day 7 phantom-arm regression. The embedded source
// is the part-1 fixpoint probe; output rows expose lowering arm kind/name/body
// evidence directly so a zero-initialized counted arm cannot hide behind the
// driver-level contract failure.
//~ run
//~ expect: arms=11 nodes=3 refs=0 exprs=173 writes=21
//~ expect: ak=1,3,2,2,2,2,2,0,3,2,0
//~ expect: as=400,422,447,522,616,790,981,992,1028,2378,2451
//~ expect: an0=402..406 an1=428..432 an2=457..457 an3=532..532
//~ expect: an4=626..626 an5=800..800 an6=987..991 an7=994..998
//~ expect: an8=1034..1038 an9=2384..2388 an10=2453..2459
//~ expect: bs8=1040 bs9=2388 bs10=2461 be8=1054 be9=2450 be10=2484
//~ expect: acp=-1,0,1,1,1,1,0,-1,7,7,-1
//~ expect: DIAG-DONE

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

tor day7-p1probe-source { } -> string
day7-p1probe-source -> "store(rules, capacity: 340) {\n    bits: i64\n}\n\nstore(wires, capacity: 340) {\n    bits: i64\n}\n\ncapture(inp) {\n    tag: 0\n    phase: 0\n}\n\ncapture(st) {\n    meta: 0\n    a1: 0\n    aid: 0\n    bid: 0\n}\n\ncapture(calc) {\n    row: 0\n    pa: 0\n    pb: 0\n    outid: 0\n    parow: 0\n    pbrow: 0\n    outrow: 0\n    aval: 0\n    bval: 0\n    ready: 0\n    res: 0\n    pass: 0\n    j: 0\n    first: 0\n}\n\ngate-ints-part1()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [v + 1024 == 0] |> captured {\n            inp.phase: 0\n        }\n        | [0 > v] |> captured {\n            inp.tag: 0 - v\n            inp.phase: 1\n        }\n        | [inp.phase * inp.tag == 768] |> captured {\n            st.meta: v\n            st.aid: v & 511\n            st.bid: (v >> 9) & 511\n            inp.phase: 0\n        }\n        | [inp.phase == 1] |> insert(rules) {\n            bits: inp.tag + (v << 6)\n        } |> insert(wires) {\n            bits: 0\n        } |> captured {\n            inp.phase: 0\n        }\n    | done\n| done n |> for(0..8 * rules.count)\n    ! each k |> captured {\n        calc.j: k % rules.count\n    } |>     captured {\n        calc.row: rules[calc.j].bits\n    } |> captured {\n        calc.pa: (calc.row >> 6) & 131071\n        calc.pb: (calc.row >> 23) & 131071\n        calc.outid: (calc.row >> 40) & 511\n    } |> captured {\n        calc.parow: wires[(calc.pa / 2) * (calc.pa % 2)].bits\n        calc.pbrow: wires[(calc.pb / 2) * (calc.pb % 2)].bits\n        calc.outrow: wires[calc.outid].bits\n    } |> captured {\n        calc.aval: (1 - (calc.pa % 2)) * (calc.pa / 2) + (calc.pa % 2) * ((calc.parow >> 1) & 65535)\n        calc.bval: (1 - (calc.pb % 2)) * (calc.pb / 2) + (calc.pb % 2) * ((calc.pbrow >> 1) & 65535)\n        calc.ready: (1 - (calc.outrow & 1)) * ((1 - (calc.pa % 2)) + (calc.pa % 2) * (calc.parow & 1)) * ((1 - (calc.pb % 2)) + (calc.pb % 2) * (calc.pbrow & 1))\n    } |> captured {\n        calc.res: calc.aval * (calc.row & 1) + (calc.aval & calc.bval) * ((calc.row & 2) / 2) + (calc.aval | calc.bval) * ((calc.row & 4) / 4) + ((calc.aval << (calc.bval & 63)) & 65535) * ((calc.row & 8) / 8) + ((calc.aval >> (calc.bval & 63)) & 65535) * ((calc.row & 16) / 16) + (calc.aval ^ 65535) * ((calc.row & 32) / 32)\n    } |> stored {\n        wires[calc.outid].bits: calc.outrow + calc.ready * ((1 + (calc.res << 1)) - calc.outrow)\n    } |> captured {\n        calc.j: calc.j\n    }\n    | done |> print-int(value: (wires[st.meta & 511].bits >> 1) & 65535)\n| failed f |> print-int(value: f)"

day7-p1probe-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> std/io:print.ln("arms={{ l.armcount:d }} nodes={{ l.nodecount:d }} refs={{ l.refusalcount:d }} exprs={{ l.exprcount:d }} writes={{ l.writecount:d }}")
|> std/io:print.ln("ak={{ l.armkinds[@as(usize,0)]:d }},{{ l.armkinds[@as(usize,1)]:d }},{{ l.armkinds[@as(usize,2)]:d }},{{ l.armkinds[@as(usize,3)]:d }},{{ l.armkinds[@as(usize,4)]:d }},{{ l.armkinds[@as(usize,5)]:d }},{{ l.armkinds[@as(usize,6)]:d }},{{ l.armkinds[@as(usize,7)]:d }},{{ l.armkinds[@as(usize,8)]:d }},{{ l.armkinds[@as(usize,9)]:d }},{{ l.armkinds[@as(usize,10)]:d }}")
|> std/io:print.ln("as={{ l.armstarts[@as(usize,0)]:d }},{{ l.armstarts[@as(usize,1)]:d }},{{ l.armstarts[@as(usize,2)]:d }},{{ l.armstarts[@as(usize,3)]:d }},{{ l.armstarts[@as(usize,4)]:d }},{{ l.armstarts[@as(usize,5)]:d }},{{ l.armstarts[@as(usize,6)]:d }},{{ l.armstarts[@as(usize,7)]:d }},{{ l.armstarts[@as(usize,8)]:d }},{{ l.armstarts[@as(usize,9)]:d }},{{ l.armstarts[@as(usize,10)]:d }}")
|> std/io:print.ln("an0={{ l.namestarts[@as(usize,0)]:d }}..{{ l.nameends[@as(usize,0)]:d }} an1={{ l.namestarts[@as(usize,1)]:d }}..{{ l.nameends[@as(usize,1)]:d }} an2={{ l.namestarts[@as(usize,2)]:d }}..{{ l.nameends[@as(usize,2)]:d }} an3={{ l.namestarts[@as(usize,3)]:d }}..{{ l.nameends[@as(usize,3)]:d }}")
|> std/io:print.ln("an4={{ l.namestarts[@as(usize,4)]:d }}..{{ l.nameends[@as(usize,4)]:d }} an5={{ l.namestarts[@as(usize,5)]:d }}..{{ l.nameends[@as(usize,5)]:d }} an6={{ l.namestarts[@as(usize,6)]:d }}..{{ l.nameends[@as(usize,6)]:d }} an7={{ l.namestarts[@as(usize,7)]:d }}..{{ l.nameends[@as(usize,7)]:d }}")
|> std/io:print.ln("an8={{ l.namestarts[@as(usize,8)]:d }}..{{ l.nameends[@as(usize,8)]:d }} an9={{ l.namestarts[@as(usize,9)]:d }}..{{ l.nameends[@as(usize,9)]:d }} an10={{ l.namestarts[@as(usize,10)]:d }}..{{ l.nameends[@as(usize,10)]:d }}")
|> std/io:print.ln("bs8={{ l.bodystarts[@as(usize,8)]:d }} bs9={{ l.bodystarts[@as(usize,9)]:d }} bs10={{ l.bodystarts[@as(usize,10)]:d }} be8={{ l.bodyends[@as(usize,8)]:d }} be9={{ l.bodyends[@as(usize,9)]:d }} be10={{ l.bodyends[@as(usize,10)]:d }}")
|> std/io:print.ln("acp={{ l.armcontrolparents[@as(usize,0)]:d }},{{ l.armcontrolparents[@as(usize,1)]:d }},{{ l.armcontrolparents[@as(usize,2)]:d }},{{ l.armcontrolparents[@as(usize,3)]:d }},{{ l.armcontrolparents[@as(usize,4)]:d }},{{ l.armcontrolparents[@as(usize,5)]:d }},{{ l.armcontrolparents[@as(usize,6)]:d }},{{ l.armcontrolparents[@as(usize,7)]:d }},{{ l.armcontrolparents[@as(usize,8)]:d }},{{ l.armcontrolparents[@as(usize,9)]:d }},{{ l.armcontrolparents[@as(usize,10)]:d }}")
|> std/io:print.ln("DIAG-DONE")
