// AOC-DAY16-L21 — end-to-end native vertical oracle, both parts. The
// checked-in Koru regression statement corpora stream through lane-local host
// fixtures as fixed-width tagged integer tuples: -1, Sue number, then three
// compound-id/value pairs. The fixtures own only file reading, line/token
// shape validation, decimal conversion, compound-name interning, absent-slot
// framing, and loud malformed-input failure. Aburo source owns tuple decode,
// the tape constants, exact or ranged comparison selection, per-Sue matching,
// winner retention, and final output. print-int owns only decimal host-visible
// output.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_161 input.txt is exactly three Sue records and actual.txt pins 2;
// 810_162 uses the byte-identical three-record corpus and actual.txt pins 1.
// These are statement-scale oracles, not the personalized 500-Sue puzzle
// input. Compound ids are input mechanics: children 1, cats 2, samoyeds 3,
// pomeranians 4, akitas 5, vizslas 6, goldfish 7, trees 8, cars 9, perfumes
// 10, absent slot 11. The Aburo tape constants are the reference readout
// children 3, cats 7, samoyeds 2, pomeranians 3, akitas 0, vizslas 0,
// goldfish 5, trees 3, cars 2, perfumes 1, packed three bits per compound id
// as 175376059. Part 2 uses rule bitmasks 130 for cats/trees greater-than and
// 72 for pomeranians/goldfish fewer-than. Comparison indicators use the
// evaluator's pinned logical right shift: a negative i64 difference bitcasts
// with its high bit set, so (x - v) >> 63 is exactly the greater-than bit and
// (v - x) >> 63 exactly the fewer-than bit over the fixture's nonnegative-i64
// value domain. No measurement value or puzzle answer is host-hardcoded.
//
// Expected host-visible stdout contains exactly two puzzle output lines: 2
// and 1, each emitted by print-int. PASS lines avoid those decimal substrings.
//~ run
//~ expect: 2
//~ expect: PASS L21-001 native-sue-exact-match-part1 complete-no-failure
//~ expect: 1
//~ expect: PASS L21-002 native-sue-ranged-match-part2 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    p2cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/sue_ints_part1
import p2cap/sue_ints_part2
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day16-l21-part1") {
    p1cap.sue_ints_part1:sue-ints-part1 -> sue-ints-part1
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day16-l21-part2") {
    p2cap.sue_ints_part2:sue-ints-part2 -> sue-ints-part2
    day1cap.print_int:print-int -> print-int
}

tor day16-part1-source { } -> string
day16-part1-source -> "capture(st) {\n    phase: 0\n    num: 0\n    c1: 0\n    v1: 0\n    c2: 0\n    v2: 0\n    c3: 0\n    v3: 0\n    answer: 0\n}\n\ncapture(calc) {\n    p1: 0\n    x1: 0\n    q1: 0\n    m1: 0\n    p2: 0\n    x2: 0\n    q2: 0\n    m2: 0\n    p3: 0\n    x3: 0\n    q3: 0\n    m3: 0\n    match: 0\n}\n\nsue-ints-part1()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [v + 1 == 0] |> captured {\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            st.num: v\n            st.phase: 2\n        }\n        | [st.phase == 2] |> captured {\n            st.c1: v\n            st.phase: 3\n        }\n        | [st.phase == 3] |> captured {\n            st.v1: v\n            st.phase: 4\n        }\n        | [st.phase == 4] |> captured {\n            st.c2: v\n            st.phase: 5\n        }\n        | [st.phase == 5] |> captured {\n            st.v2: v\n            st.phase: 6\n        }\n        | [st.phase == 6] |> captured {\n            st.c3: v\n            st.phase: 7\n        }\n        | [st.phase == 7] |> captured {\n            st.v3: v\n        } |> captured {\n            calc.p1: 1 - 1 / ((st.c1 - 11) * (st.c1 - 11) + 1)\n            calc.x1: (175376059 >> ((st.c1 - 1) * 3)) & 7\n            calc.p2: 1 - 1 / ((st.c2 - 11) * (st.c2 - 11) + 1)\n            calc.x2: (175376059 >> ((st.c2 - 1) * 3)) & 7\n            calc.p3: 1 - 1 / ((st.c3 - 11) * (st.c3 - 11) + 1)\n            calc.x3: (175376059 >> ((st.c3 - 1) * 3)) & 7\n        } |> captured {\n            calc.q1: 1 - ((calc.x1 - st.v1) >> 63) - ((st.v1 - calc.x1) >> 63)\n            calc.q2: 1 - ((calc.x2 - st.v2) >> 63) - ((st.v2 - calc.x2) >> 63)\n            calc.q3: 1 - ((calc.x3 - st.v3) >> 63) - ((st.v3 - calc.x3) >> 63)\n        } |> captured {\n            calc.m1: (1 - calc.p1) + calc.p1 * calc.q1\n            calc.m2: (1 - calc.p2) + calc.p2 * calc.q2\n            calc.m3: (1 - calc.p3) + calc.p3 * calc.q3\n        } |> captured {\n            calc.match: calc.m1 * calc.m2 * calc.m3\n        } |> captured {\n            st.answer: st.num * calc.match + st.answer * (1 - calc.match)\n            st.phase: 0\n        }\n    | done\n| done n |> print-int(value: st.answer)\n| failed f |> print-int(value: f)\n"

tor day16-part2-source { } -> string
day16-part2-source -> "capture(st) {\n    phase: 0\n    num: 0\n    c1: 0\n    v1: 0\n    c2: 0\n    v2: 0\n    c3: 0\n    v3: 0\n    answer: 0\n}\n\ncapture(calc) {\n    p1: 0\n    x1: 0\n    gtreq1: 0\n    ltreq1: 0\n    q1: 0\n    gt1: 0\n    lt1: 0\n    m1: 0\n    p2: 0\n    x2: 0\n    gtreq2: 0\n    ltreq2: 0\n    q2: 0\n    gt2: 0\n    lt2: 0\n    m2: 0\n    p3: 0\n    x3: 0\n    gtreq3: 0\n    ltreq3: 0\n    q3: 0\n    gt3: 0\n    lt3: 0\n    m3: 0\n    match: 0\n}\n\nsue-ints-part2()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [v + 1 == 0] |> captured {\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            st.num: v\n            st.phase: 2\n        }\n        | [st.phase == 2] |> captured {\n            st.c1: v\n            st.phase: 3\n        }\n        | [st.phase == 3] |> captured {\n            st.v1: v\n            st.phase: 4\n        }\n        | [st.phase == 4] |> captured {\n            st.c2: v\n            st.phase: 5\n        }\n        | [st.phase == 5] |> captured {\n            st.v2: v\n            st.phase: 6\n        }\n        | [st.phase == 6] |> captured {\n            st.c3: v\n            st.phase: 7\n        }\n        | [st.phase == 7] |> captured {\n            st.v3: v\n        } |> captured {\n            calc.p1: 1 - 1 / ((st.c1 - 11) * (st.c1 - 11) + 1)\n            calc.x1: (175376059 >> ((st.c1 - 1) * 3)) & 7\n            calc.gtreq1: (130 >> (st.c1 - 1)) & 1\n            calc.ltreq1: (72 >> (st.c1 - 1)) & 1\n            calc.p2: 1 - 1 / ((st.c2 - 11) * (st.c2 - 11) + 1)\n            calc.x2: (175376059 >> ((st.c2 - 1) * 3)) & 7\n            calc.gtreq2: (130 >> (st.c2 - 1)) & 1\n            calc.ltreq2: (72 >> (st.c2 - 1)) & 1\n            calc.p3: 1 - 1 / ((st.c3 - 11) * (st.c3 - 11) + 1)\n            calc.x3: (175376059 >> ((st.c3 - 1) * 3)) & 7\n            calc.gtreq3: (130 >> (st.c3 - 1)) & 1\n            calc.ltreq3: (72 >> (st.c3 - 1)) & 1\n        } |> captured {\n            calc.q1: 1 - ((calc.x1 - st.v1) >> 63) - ((st.v1 - calc.x1) >> 63)\n            calc.gt1: (calc.x1 - st.v1) >> 63\n            calc.lt1: (st.v1 - calc.x1) >> 63\n            calc.q2: 1 - ((calc.x2 - st.v2) >> 63) - ((st.v2 - calc.x2) >> 63)\n            calc.gt2: (calc.x2 - st.v2) >> 63\n            calc.lt2: (st.v2 - calc.x2) >> 63\n            calc.q3: 1 - ((calc.x3 - st.v3) >> 63) - ((st.v3 - calc.x3) >> 63)\n            calc.gt3: (calc.x3 - st.v3) >> 63\n            calc.lt3: (st.v3 - calc.x3) >> 63\n        } |> captured {\n            calc.m1: (1 - calc.p1) + calc.p1 * (calc.gtreq1 * calc.gt1 + calc.ltreq1 * calc.lt1 + (1 - calc.gtreq1 - calc.ltreq1) * calc.q1)\n            calc.m2: (1 - calc.p2) + calc.p2 * (calc.gtreq2 * calc.gt2 + calc.ltreq2 * calc.lt2 + (1 - calc.gtreq2 - calc.ltreq2) * calc.q2)\n            calc.m3: (1 - calc.p3) + calc.p3 * (calc.gtreq3 * calc.gt3 + calc.ltreq3 * calc.lt3 + (1 - calc.gtreq3 - calc.ltreq3) * calc.q3)\n        } |> captured {\n            calc.match: calc.m1 * calc.m2 * calc.m3\n        } |> captured {\n            st.answer: st.num * calc.match + st.answer * (1 - calc.match)\n            st.phase: 0\n        }\n    | done\n| done n |> print-int(value: st.answer)\n| failed f |> print-int(value: f)\n"

day16-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day16-l21-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L21-001 native-sue-exact-match-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L21-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} exoverflow={{ l.exproverflow:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} ln={{ l.nodecount:d }} cw={{ l.writecount:d }} fc={{ l.forcount:d }}")

day16-part2-source(): src2
|> aburo/lowering:lower(source: src2, mode: 0): l2
|> aburo/driver:run(source: src2, scope: "aoc-day16-l21-part2"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L21-002 native-sue-ranged-match-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L21-002 driver complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evaln0={{ r2.evalfailurenodes[0]:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} drivern0={{ r2.driverfailurenodes[0]:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }} exprs={{ l2.exprcount:d }} exoverflow={{ l2.exproverflow:d }} refs={{ l2.refusalcount:d }} arms={{ l2.armcount:d }} ln={{ l2.nodecount:d }} cw={{ l2.writecount:d }} fc={{ l2.forcount:d }}")
