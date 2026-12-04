// AOC-DAY14-L20 — end-to-end native vertical oracle, both parts. The
// checked-in reference statement input streams through generic reindeer-integer
// host fixtures as tagged integer tuples: -1 then speed fly rest. Tuple framing
// and decimal/sentence parsing are input mechanics; every store insertion,
// closed-form cycle distance, comparison, point award, and maximum below is
// Aburo source text. print-int owns only decimal host-visible output. The tuple
// tag test uses arithmetic zero equality (`v + 1 == 0`) rather than direct
// negative-literal equality, matching the measured prior-lane spelling.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_141 input.txt is exactly the two-statement reindeer Comet (14 km/s for
// 10 seconds, rest 127) and Dancer (16 km/s for 11 seconds, rest 162), and
// actual.txt pins 1120 at T=1000; 810_142 uses the byte-identical input and
// actual.txt pins Dancer's winning score 689. These are statement-scale
// oracles, not the personalized nine-reindeer puzzle input.
//
// Capacity measurement for this exact contract: two reindeer rows need two
// store rows times three fields. Part one scans the rows once. Part two uses
// the same two rows as parallel positional state because nested per-reindeer
// scans inside a 1000-step outer control are not the pinned control shape;
// the statement corpus is exactly two rows, and a third insertion fails loudly
// at capacity rather than being silently dropped. Distances are recomputed by
// closed-form arithmetic each second for t=1..1000 — exactly 1000 iterations,
// inside the evaluator's 1024 bound. Comparisons are sign-bit arithmetic over
// nonnegative distances, so ties award both leaders. No puzzle answer or input
// parameter is host-hardcoded.
//
// Expected host-visible stdout contains exactly two puzzle output lines: 1120
// and 689, each emitted by print-int. PASS lines avoid those decimal
// substrings.
//~ run
//~ expect: 1120
//~ expect: PASS L20-001 native-reindeer-distance-part1 complete-no-failure
//~ expect: 689
//~ expect: PASS L20-002 native-reindeer-points-part2 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    p2cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/reindeer_ints_part1
import p2cap/reindeer_ints_part2
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day14-l20-part1") {
    p1cap.reindeer_ints_part1:reindeer-ints-part1 -> reindeer-ints-part1
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day14-l20-part2") {
    p2cap.reindeer_ints_part2:reindeer-ints-part2 -> reindeer-ints-part2
    day1cap.print_int:print-int -> print-int
}

tor day14-part1-source { } -> string
day14-part1-source -> "store(deer, capacity: 2) {\n    speed: i64\n    fly: i64\n    rest: i64\n}\n\ncapture(st) {\n    phase: 0\n    speed: 0\n    fly: 0\n    count: 0\n    best: 0\n}\n\ncapture(calc) {\n    cycle: 0\n    full: 0\n    rem: 0\n    ge: 0\n    dist: 0\n    gt: 0\n}\n\nreindeer-ints-part1()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [v + 1 == 0] |> captured {\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            st.speed: v\n            st.phase: 2\n        }\n        | [st.phase == 2] |> captured {\n            st.fly: v\n            st.phase: 3\n        }\n        | default |> insert(deer) {\n            speed: st.speed\n            fly: st.fly\n            rest: v\n        } |> captured {\n            st.count: st.count + 1\n            st.phase: 0\n        }\n    | done\n| done n |> for(0..st.count)\n    ! each i |> switch()\n        | default |> captured {\n        calc.cycle: deer[i].fly + deer[i].rest\n    } |> captured {\n        calc.full: 1000 / calc.cycle\n        calc.rem: 1000 % calc.cycle\n    } |> captured {\n        calc.ge: 1 - ((calc.rem - deer[i].fly) >> 63)\n    } |> captured {\n        calc.dist: deer[i].speed * (calc.full * deer[i].fly + deer[i].fly * calc.ge + calc.rem * (1 - calc.ge))\n    } |> captured {\n        calc.gt: 1 - ((calc.dist - st.best) >> 63)\n    } |> captured {\n        st.best: calc.dist * calc.gt + st.best * (1 - calc.gt)\n    }\n    | done |> print-int(value: st.best)\n| failed f |> print-int(value: f)\n"

tor day14-part2-source { } -> string
day14-part2-source -> "store(deer, capacity: 2) {\n    speed: i64\n    fly: i64\n    rest: i64\n}\n\ncapture(st) {\n    phase: 0\n    speed: 0\n    fly: 0\n    count: 0\n    p0: 0\n    p1: 0\n    best: 0\n}\n\ncapture(calc) {\n    c0: 0\n    c1: 0\n    full0: 0\n    rem0: 0\n    full1: 0\n    rem1: 0\n    ge0: 0\n    ge1: 0\n    dist0: 0\n    dist1: 0\n    lead0: 0\n    lead1: 0\n    gt: 0\n}\n\nreindeer-ints-part2()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [v + 1 == 0] |> captured {\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            st.speed: v\n            st.phase: 2\n        }\n        | [st.phase == 2] |> captured {\n            st.fly: v\n            st.phase: 3\n        }\n        | default |> insert(deer) {\n            speed: st.speed\n            fly: st.fly\n            rest: v\n        } |> captured {\n            st.count: st.count + 1\n            st.phase: 0\n        }\n    | done\n| done n |> for(1..1001)\n    ! each t |> switch()\n        | default |> captured {\n        calc.c0: deer[0].fly + deer[0].rest\n        calc.c1: deer[1].fly + deer[1].rest\n    } |> captured {\n        calc.full0: t / calc.c0\n        calc.rem0: t % calc.c0\n        calc.full1: t / calc.c1\n        calc.rem1: t % calc.c1\n    } |> captured {\n        calc.ge0: 1 - ((calc.rem0 - deer[0].fly) >> 63)\n        calc.ge1: 1 - ((calc.rem1 - deer[1].fly) >> 63)\n    } |> captured {\n        calc.dist0: deer[0].speed * (calc.full0 * deer[0].fly + deer[0].fly * calc.ge0 + calc.rem0 * (1 - calc.ge0))\n        calc.dist1: deer[1].speed * (calc.full1 * deer[1].fly + deer[1].fly * calc.ge1 + calc.rem1 * (1 - calc.ge1))\n    } |> captured {\n        calc.lead0: 1 - ((calc.dist0 - calc.dist1) >> 63)\n        calc.lead1: 1 - ((calc.dist1 - calc.dist0) >> 63)\n    } |> captured {\n        st.p0: st.p0 + calc.lead0\n        st.p1: st.p1 + calc.lead1\n    } |> captured {\n        calc.gt: 1 - ((st.p0 - st.p1) >> 63)\n    } |> captured {\n        st.best: st.p0 * calc.gt + st.p1 * (1 - calc.gt)\n    }\n    | done |> print-int(value: st.best)\n| failed f |> print-int(value: f)\n"

day14-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day14-l20-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L20-001 native-reindeer-distance-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L20-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} ln={{ l.nodecount:d }} cw={{ l.writecount:d }} ins={{ l.insertcount:d }} sw={{ l.storewritecount:d }} fc={{ l.forcount:d }}")

day14-part2-source(): src2
|> aburo/lowering:lower(source: src2, mode: 0): l2
|> aburo/driver:run(source: src2, scope: "aoc-day14-l20-part2"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L20-002 native-reindeer-points-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L20-002 driver complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evaln0={{ r2.evalfailurenodes[0]:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} drivern0={{ r2.driverfailurenodes[0]:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }} exprs={{ l2.exprcount:d }} refs={{ l2.refusalcount:d }} arms={{ l2.armcount:d }} ln={{ l2.nodecount:d }} cw={{ l2.writecount:d }} ins={{ l2.insertcount:d }} sw={{ l2.storewritecount:d }} fc={{ l2.forcount:d }}")
