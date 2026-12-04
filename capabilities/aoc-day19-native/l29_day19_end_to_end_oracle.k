// AOC-DAY19-L29 — end-to-end native vertical oracle, both parts. The
// checked-in Koru regression statement corpora stream through lane-local host
// fixtures as positive integer byte values, with -2 as line-boundary framing.
// The fixtures own only file reading, byte framing, newline/cardinality
// validation, and loud malformed-input failure. Aburo source owns fixed-column
// rule lexing for the measured corpus, packed-base128 molecule construction,
// replacement enumeration, exact distinct-output measurement, reverse
// reduction, and output ordering. print-int owns only decimal host-visible
// output.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_191 input.txt is 29 bytes, sha256
// 9ee042a6d76beb516045ff028907e94724285be66b5e6de2303568feb1d94749: three
// newline-terminated rule lines H=>HO, H=>OH, O=>HH, one empty separator, and
// target HOH; actual.txt pins 4. 810_192 input.txt is 43 bytes, sha256
// 10996fcf4757968f402b95d2d947bb525681ecf3fdee73de8af848ddbde5067c: the same
// shape plus e=>H and e=>O, target HOH, and actual.txt pins 3. Every measured
// rule has a one-byte left side and a one- or two-byte right side; every
// molecule byte is one ASCII letter. These are statement-scale oracles, not
// personalized puzzle inputs.
//
// Capacity and algorithm measurement for this exact contract: molecules are
// packed little-endian base-128 byte strings in i64 cells. Part one has three
// rules and molecule length three, hence nine position/rule candidates and at
// most nine materialized outputs; the exact distinct pass compares the
// triangular 9x9 pair grid, with row validity masks making out-of-range rows
// inert. Part two is direct bounded reverse reduction, not a general Day 19
// solver: in this measured corpus non-start rules are one-to-two-byte
// expansions, e never occurs in any right side, and the length-three target
// needs two expanding steps plus at least one e-production, so depth three is
// a lower bound. The reverse reductions HOH -> HH -> O -> e exhibit three
// steps, therefore the bounded reduction is exact here. No rule, molecule,
// replacement count, or puzzle answer is host-hardcoded.
//
// Expected host-visible stdout contains exactly two puzzle output lines: 4
// and 3, each emitted by print-int. PASS lines avoid those decimal substrings.
//~ run
//~ expect: 4
//~ expect: PASS L29-001 native-medicine-distinct-part1 complete-no-failure
//~ expect: 3
//~ expect: PASS L29-002 native-medicine-bounded-reduction-part2 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    p2cap: {{ ENTRY }}
    cap: {{ ENTRY }}
}

import aburo/driver
import aburo/lowering
import p1cap/medicine_bytes_part1
import p2cap/medicine_bytes_part2
import cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day19-l29-part1") {
    p1cap.medicine_bytes_part1:medicine-bytes-part1 -> medicine-bytes-part1
    cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day19-l29-part2") {
    p2cap.medicine_bytes_part2:medicine-bytes-part2 -> medicine-bytes-part2
    cap.print_int:print-int -> print-int
}

tor day19-part1-source { } -> string
day19-part1-source -> "store(rules, capacity: 8) {\n    c: i64\n    tc: i64\n    tl: i64\n}\n\nstore(outs, capacity: 9) {\n    code: i64\n}\n\ncapture(inp) {\n    phase: 0\n    linelen: 0\n    col: 0\n    c: 0\n    tc: 0\n    tl: 0\n    ml: 0\n    mc: 0\n    nr: 0\n}\n\ncapture(calc) {\n    dd: 0\n    end: 0\n}\n\ncapture(st) {\n    phase: 0\n    cand: 0\n    candn: 0\n    match: 0\n    out: 0\n    i: 0\n    j: 0\n    dupcur: 0\n    dups: 0\n    ans: 0\n}\n\nmedicine-bytes-part1()\n! cell b |> for(0..1)\n    ! each x |> switch()\n        | [b + 2 == 0] |> insert(rules) {\n            c: inp.c\n            tc: inp.tc\n            tl: inp.tl\n        } |> captured {\n            inp.nr: inp.nr + 1 - (1 / (inp.tl * inp.tl + 1))\n            inp.phase: (1 / (inp.linelen * inp.linelen + 1)) * 3 + (1 - (1 / (inp.linelen * inp.linelen + 1))) * (1 / (inp.tl * inp.tl + 1)) * inp.phase\n            inp.linelen: 0\n            inp.col: 0\n            inp.tl: 0\n        }\n        | [inp.phase == 3] |> captured {\n            inp.mc: inp.mc + (b << (inp.ml * 7))\n            inp.ml: inp.ml + 1\n            inp.linelen: 1\n        }\n        | [inp.col == 0] |> captured {\n            inp.c: b\n            inp.col: 1\n            inp.linelen: 1\n        }\n        | [inp.col == 5] |> captured {\n            inp.tc: b\n            inp.tl: 1\n            inp.col: 6\n            inp.linelen: 1\n        }\n        | [inp.col == 6] |> captured {\n            inp.tc: inp.tc + (b << 7)\n            inp.tl: 2\n            inp.col: 7\n            inp.linelen: 1\n        }\n        | default |> captured {\n            inp.col: inp.col + 1\n            inp.linelen: 1\n        }\n    | done\n| done n |> for(0..512)\n    ! each step |> switch()\n        | [st.phase == 0] |> captured {\n            st.candn: inp.ml * inp.nr\n            st.cand: 0\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            st.match: (((st.cand / inp.nr) - inp.ml) >> 63) * (1 / ((((inp.mc >> ((st.cand / inp.nr) * 7)) & 127) - rules[st.cand % inp.nr].c) * (((inp.mc >> ((st.cand / inp.nr) * 7)) & 127) - rules[st.cand % inp.nr].c) + 1))\n        } |> captured {\n            st.out: (inp.mc & ((1 << ((st.cand / inp.nr) * 7)) - 1)) + (rules[st.cand % inp.nr].tc << ((st.cand / inp.nr) * 7)) + ((inp.mc >> (((st.cand / inp.nr) + 1) * 7)) << (((st.cand / inp.nr) + rules[st.cand % inp.nr].tl) * 7))\n            st.phase: 2 + st.match\n        }\n        | [st.phase == 2] |> captured {\n            st.cand: st.cand + 1\n            st.phase: 1 + 3 * (1 / ((st.cand - (st.candn - 1)) * (st.cand - (st.candn - 1)) + 1))\n        }\n        | [st.phase == 3] |> insert(outs) {\n            code: st.out\n        } |> captured {\n            st.phase: 2\n        }\n        | [st.phase == 4] |> captured {\n            st.i: 0\n            st.j: 0\n            st.dupcur: 0\n            st.dups: 0\n            st.phase: 5\n        }\n        | [st.phase == 5] |> captured {\n            calc.dd: outs[st.i % outs.count].code - outs[st.j % outs.count].code\n        } |> captured {\n            st.dupcur: st.dupcur + ((st.i - st.j) >> 63) * ((st.j - outs.count) >> 63) * (1 / (calc.dd * calc.dd + 1))\n            st.phase: 6\n        }\n        | [st.phase == 6] |> captured {\n            calc.end: 1 / ((st.i - 8) * (st.i - 8) + 1)\n        } |> captured {\n            st.dups: st.dups + (1 - (1 / (st.dupcur * st.dupcur + 1))) * calc.end\n            st.dupcur: st.dupcur * (1 - calc.end)\n            st.i: (st.i + 1) * (1 - calc.end)\n            st.j: st.j + calc.end\n            st.phase: 5 + 2 * calc.end * (1 / ((st.j - 8) * (st.j - 8) + 1))\n        }\n        | [st.phase == 7] |> captured {\n            st.ans: outs.count - st.dups\n            st.phase: 8\n        }\n    | done |> print-int(value: st.ans)\n| failed f |> print-int(value: f)\n"

tor day19-part2-source { } -> string
day19-part2-source -> "store(rules, capacity: 8) {\n    c: i64\n    tc: i64\n    tl: i64\n}\n\n\ncapture(inp) {\n    phase: 0\n    linelen: 0\n    col: 0\n    c: 0\n    tc: 0\n    tl: 0\n    ml: 0\n    mc: 0\n    nr: 0\n}\n\ncapture(calc) {\n    pos: 0\n    r: 0\n    tl: 0\n    tc: 0\n    c: 0\n    mask: 0\n    seg: 0\n    diff: 0\n    lenok: 0\n    eq: 0\n    grow: 0\n    startok: 0\n    out: 0\n    outlen: 0\n}\n\ncapture(st) {\n    phase: 0\n    cidx: 0\n    candn: 0\n    cur: 0\n    curlen: 0\n    steps: 0\n    match: 0\n    ans: 0\n}\n\nmedicine-bytes-part2()\n! cell b |> for(0..1)\n    ! each x |> switch()\n        | [b + 2 == 0] |> insert(rules) {\n            c: inp.c\n            tc: inp.tc\n            tl: inp.tl\n        } |> captured {\n            inp.nr: inp.nr + 1 - (1 / (inp.tl * inp.tl + 1))\n            inp.phase: (1 / (inp.linelen * inp.linelen + 1)) * 3 + (1 - (1 / (inp.linelen * inp.linelen + 1))) * (1 / (inp.tl * inp.tl + 1)) * inp.phase\n            inp.linelen: 0\n            inp.col: 0\n            inp.tl: 0\n        }\n        | [inp.phase == 3] |> captured {\n            inp.mc: inp.mc + (b << (inp.ml * 7))\n            inp.ml: inp.ml + 1\n            inp.linelen: 1\n        }\n        | [inp.col == 0] |> captured {\n            inp.c: b\n            inp.col: 1\n            inp.linelen: 1\n        }\n        | [inp.col == 5] |> captured {\n            inp.tc: b\n            inp.tl: 1\n            inp.col: 6\n            inp.linelen: 1\n        }\n        | [inp.col == 6] |> captured {\n            inp.tc: inp.tc + (b << 7)\n            inp.tl: 2\n            inp.col: 7\n            inp.linelen: 1\n        }\n        | default |> captured {\n            inp.col: inp.col + 1\n            inp.linelen: 1\n        }\n    | done\n| done n |> for(0..512)\n    ! each step |> switch()\n        | [st.phase == 0] |> captured {\n            st.cur: inp.mc\n            st.curlen: inp.ml\n            st.steps: 0\n            st.cidx: 0\n            st.candn: inp.ml * inp.nr\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            calc.pos: st.cidx / inp.nr\n            calc.r: st.cidx % inp.nr\n        } |> captured {\n            calc.tl: rules[calc.r].tl\n            calc.tc: rules[calc.r].tc\n            calc.c: rules[calc.r].c\n        } |> captured {\n            calc.mask: (1 << (calc.tl * 7)) - 1\n            calc.lenok: (calc.pos + calc.tl - st.curlen - 1) >> 63\n        } |> captured {\n            calc.seg: (st.cur >> (calc.pos * 7)) & calc.mask\n        } |> captured {\n            calc.diff: calc.seg - calc.tc\n        } |> captured {\n            calc.eq: 1 / (calc.diff * calc.diff + 1)\n            calc.grow: (1 - calc.tl) >> 63\n            calc.startok: (1 / ((calc.c - 101) * (calc.c - 101) + 1)) * (1 / ((st.curlen - 1) * (st.curlen - 1) + 1))\n        } |> captured {\n            st.match: calc.lenok * calc.eq * (calc.grow + calc.startok)\n        } |> captured {\n            calc.out: (st.cur & ((1 << (calc.pos * 7)) - 1)) + (calc.c << (calc.pos * 7)) + ((st.cur >> ((calc.pos + calc.tl) * 7)) << ((calc.pos + 1) * 7))\n            calc.outlen: st.curlen - calc.tl + 1\n        } |> captured {\n            st.cur: st.cur * (1 - st.match) + calc.out * st.match\n            st.curlen: st.curlen * (1 - st.match) + calc.outlen * st.match\n            st.steps: st.steps + st.match\n            st.cidx: (st.cidx + 1) * (1 - st.match)\n            st.phase: 1 + 98 * (1 - st.match) * (1 / ((st.cidx - (st.candn - 1)) * (st.cidx - (st.candn - 1)) + 1))\n        }\n        | [st.phase == 99] |> captured {\n            st.ans: st.steps * (1 / ((st.cur - 101) * (st.cur - 101) + 1)) * (1 / ((st.curlen - 1) * (st.curlen - 1) + 1)) + (0 - 1) * (1 - (1 / ((st.cur - 101) * (st.cur - 101) + 1)) * (1 / ((st.curlen - 1) * (st.curlen - 1) + 1)))\n            st.phase: 100\n        }\n    | done |> print-int(value: st.ans)\n| failed f |> print-int(value: f)\n"

day19-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day19-l29-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.receiptplainints[1] == 4)
    | then |> std/io:print.ln("PASS L29-001 native-medicine-distinct-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L29-001 c={{ r.complete:d }} p={{ r.parseverdict:d }} ef={{ r.evalfailurecount:d }} en={{ r.evalfailurenodes[0]:d }} ec={{ r.evalfailureclasses[0]:d }} df={{ r.driverfailurecount:d }} dc={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} cw={{ l.writecount:d }} fc={{ l.forcount:d }}")

day19-part2-source(): src2
|> aburo/lowering:lower(source: src2, mode: 0): l2
|> aburo/driver:run(source: src2, scope: "aoc-day19-l29-part2"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0 and r2.receiptplainints[1] == 3)
    | then |> std/io:print.ln("PASS L29-002 native-medicine-bounded-reduction-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L29-002 c={{ r2.complete:d }} p={{ r2.parseverdict:d }} ef={{ r2.evalfailurecount:d }} en={{ r2.evalfailurenodes[0]:d }} ec={{ r2.evalfailureclasses[0]:d }} df={{ r2.driverfailurecount:d }} dc={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }} exprs={{ l2.exprcount:d }} refs={{ l2.refusalcount:d }} arms={{ l2.armcount:d }} cw={{ l2.writecount:d }} fc={{ l2.forcount:d }}")
