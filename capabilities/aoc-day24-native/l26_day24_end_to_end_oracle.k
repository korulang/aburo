// AOC-DAY24-L26 — end-to-end native vertical oracle, both parts. The
// checked-in reference statement corpus streams through lane-local host
// fixtures as untagged positive integer cells, one weight per row. The
// fixtures own only file reading, line validation, decimal conversion,
// positional source-order delivery, and loud malformed-input failure.
// Aburo source owns store insertion, total accumulation, the per-group
// target division, the full bitmask enumeration over exactly 1024 masks,
// subset sum/cardinality/quantum-entanglement computation, branchless
// minimum-cardinality then minimum-product tracking, and final output.
// print-int owns only decimal host-visible output.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_241 input.k reads the ten-package statement corpus 1 2 3 4 5 7 8 9
// 10 11 (total 60), enumerates all 2^10 subsets by bitmask, minimises the
// first-group package count among subsets summing to total/3 = 20, then
// minimises the quantum entanglement (product) among minimum-count subsets,
// and actual.txt pins 99; 810_242 uses the byte-identical corpus at target
// total/4 = 15 and actual.txt pins 44. Both pins were verified independently
// this session by brute force over the same corpus before the first oracle
// compile: part 1 minimum cardinality 2 with minimum product 99 (9+11),
// part 2 minimum cardinality 2 with minimum product 44 (4+11). Lane copies
// are byte-identical to the reference input, sha256
// 8ec4b4ad16c34377de3bac60d35f95bc5b2eb42994194b0bb0cf24c594885bfc, 10
// lines / 21 bytes each. These are statement-scale oracles, not the
// personalized puzzle input.
//
// Capacity measurement for this exact contract: ten packages need ten
// store rows of one field; the statement corpus is exactly ten rows, and
// an eleventh insertion fails loudly at capacity rather than being silently
// dropped. The bitmask sweep is 2^10 = 1024 masks. The evaluator control
// bound measured in src/evaluator.k valid-itercount admits count <= 1024
// inclusive, so for(0..(1 << st.ingested)) at exactly 1024 iterations sits
// exactly at the inclusive cap boundary — one more package would not fit
// this shape. The per-mask bit scan is NOT a nested loop (nested
// per-iteration control is outside the measured surface): each mask's ten
// bit selections, the subset sum, the cardinality, and the quantum
// entanglement are computed in fully unrolled branchless arithmetic inside
// one iteration, so total control cost is exactly 1024 iterations of one
// flattened loop. The minimum-cardinality and minimum-product scans are
// fused into the same single sweep: branchless sign arithmetic through
// logical right shift (a - b) >> 63 yields 1 exactly when a < b, and the
// zero-equality quotient 1 / (d * d + 1) yields 1 exactly at zero. No
// package weight, subset, cardinality, or puzzle answer is host-hardcoded.
//
// Expected host-visible stdout contains exactly two puzzle output lines:
// 99 and 44, each emitted by print-int. PASS lines avoid those decimal
// substrings.
//~ run
//~ expect: 99
//~ expect: PASS L26-001 native-balance-quantum-part1 complete-no-failure
//~ expect: 44
//~ expect: PASS L26-002 native-balance-quantum-part2 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    p2cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/package_ints_part1
import p2cap/package_ints_part2
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day24-l26-part1") {
    p1cap.package_ints_part1:package-ints-part1 -> package-ints-part1
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day24-l26-part2") {
    p2cap.package_ints_part2:package-ints-part2 -> package-ints-part2
    day1cap.print_int:print-int -> print-int
}

tor day24-part1-source { } -> string
day24-part1-source -> "store(pkgs, capacity: 10) {\n    mass: i64\n}\n\ncapture(st) {\n    total: 0\n    ingested: 0\n    seen: 0\n    mn: 0\n    mq: 0\n}\n\ncapture(cur) {\n    bits: 0\n    sum: 0\n    p: 0\n}\n\ncapture(calc) {\n    b0: 0\n    b1: 0\n    b2: 0\n    b3: 0\n    b4: 0\n    b5: 0\n    b6: 0\n    b7: 0\n    b8: 0\n    b9: 0\n    diff: 0\n    delta: 0\n    unseen: 0\n    exact: 0\n    less: 0\n    sameb: 0\n    better: 0\n    same: 0\n    mqless: 0\n}\n\npackage-ints-part1()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | default |> insert(pkgs) {\n            mass: v\n        } |> captured {\n            st.total: st.total + v\n            st.ingested: st.ingested + 1\n        }\n    | done\n| done n |> for(0..(1 << st.ingested))\n    ! each mask |> switch()\n        | default |> captured {\n        calc.b0: (mask >> 0) & 1\n        calc.b1: (mask >> 1) & 1\n        calc.b2: (mask >> 2) & 1\n        calc.b3: (mask >> 3) & 1\n        calc.b4: (mask >> 4) & 1\n        calc.b5: (mask >> 5) & 1\n        calc.b6: (mask >> 6) & 1\n        calc.b7: (mask >> 7) & 1\n        calc.b8: (mask >> 8) & 1\n        calc.b9: (mask >> 9) & 1\n    } |> captured {\n        cur.bits: calc.b0 + calc.b1 + calc.b2 + calc.b3 + calc.b4 + calc.b5 + calc.b6 + calc.b7 + calc.b8 + calc.b9\n        cur.sum: (pkgs[0].mass * calc.b0) + (pkgs[1].mass * calc.b1) + (pkgs[2].mass * calc.b2) + (pkgs[3].mass * calc.b3) + (pkgs[4].mass * calc.b4) + (pkgs[5].mass * calc.b5) + (pkgs[6].mass * calc.b6) + (pkgs[7].mass * calc.b7) + (pkgs[8].mass * calc.b8) + (pkgs[9].mass * calc.b9)\n        cur.p: (1 + (calc.b0 * (pkgs[0].mass - 1))) * (1 + (calc.b1 * (pkgs[1].mass - 1))) * (1 + (calc.b2 * (pkgs[2].mass - 1))) * (1 + (calc.b3 * (pkgs[3].mass - 1))) * (1 + (calc.b4 * (pkgs[4].mass - 1))) * (1 + (calc.b5 * (pkgs[5].mass - 1))) * (1 + (calc.b6 * (pkgs[6].mass - 1))) * (1 + (calc.b7 * (pkgs[7].mass - 1))) * (1 + (calc.b8 * (pkgs[8].mass - 1))) * (1 + (calc.b9 * (pkgs[9].mass - 1)))\n    } |> captured {\n        calc.diff: cur.sum - (st.total / 3)\n        calc.delta: cur.bits - st.mn\n        calc.unseen: 1 - st.seen\n    } |> captured {\n        calc.exact: 1 / ((calc.diff * calc.diff) + 1)\n        calc.less: calc.delta >> 63\n        calc.sameb: 1 / ((calc.delta * calc.delta) + 1)\n    } |> captured {\n        calc.better: calc.exact * (calc.unseen + (st.seen * calc.less))\n        calc.same: (calc.exact * st.seen) * calc.sameb\n        calc.mqless: (cur.p - st.mq) >> 63\n    } |> captured {\n        st.mq: (cur.p * (calc.better + (calc.same * calc.mqless))) + (st.mq * (1 - calc.better - (calc.same * calc.mqless)))\n        st.mn: (cur.bits * calc.better) + (st.mn * (1 - calc.better))\n        st.seen: calc.better + (st.seen * (1 - calc.better))\n    }\n    | done |> print-int(value: st.mq)\n| failed f |> print-int(value: f)"

tor day24-part2-source { } -> string
day24-part2-source -> "store(pkgs, capacity: 10) {\n    mass: i64\n}\n\ncapture(st) {\n    total: 0\n    ingested: 0\n    seen: 0\n    mn: 0\n    mq: 0\n}\n\ncapture(cur) {\n    bits: 0\n    sum: 0\n    p: 0\n}\n\ncapture(calc) {\n    b0: 0\n    b1: 0\n    b2: 0\n    b3: 0\n    b4: 0\n    b5: 0\n    b6: 0\n    b7: 0\n    b8: 0\n    b9: 0\n    diff: 0\n    delta: 0\n    unseen: 0\n    exact: 0\n    less: 0\n    sameb: 0\n    better: 0\n    same: 0\n    mqless: 0\n}\n\npackage-ints-part2()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | default |> insert(pkgs) {\n            mass: v\n        } |> captured {\n            st.total: st.total + v\n            st.ingested: st.ingested + 1\n        }\n    | done\n| done n |> for(0..(1 << st.ingested))\n    ! each mask |> switch()\n        | default |> captured {\n        calc.b0: (mask >> 0) & 1\n        calc.b1: (mask >> 1) & 1\n        calc.b2: (mask >> 2) & 1\n        calc.b3: (mask >> 3) & 1\n        calc.b4: (mask >> 4) & 1\n        calc.b5: (mask >> 5) & 1\n        calc.b6: (mask >> 6) & 1\n        calc.b7: (mask >> 7) & 1\n        calc.b8: (mask >> 8) & 1\n        calc.b9: (mask >> 9) & 1\n    } |> captured {\n        cur.bits: calc.b0 + calc.b1 + calc.b2 + calc.b3 + calc.b4 + calc.b5 + calc.b6 + calc.b7 + calc.b8 + calc.b9\n        cur.sum: (pkgs[0].mass * calc.b0) + (pkgs[1].mass * calc.b1) + (pkgs[2].mass * calc.b2) + (pkgs[3].mass * calc.b3) + (pkgs[4].mass * calc.b4) + (pkgs[5].mass * calc.b5) + (pkgs[6].mass * calc.b6) + (pkgs[7].mass * calc.b7) + (pkgs[8].mass * calc.b8) + (pkgs[9].mass * calc.b9)\n        cur.p: (1 + (calc.b0 * (pkgs[0].mass - 1))) * (1 + (calc.b1 * (pkgs[1].mass - 1))) * (1 + (calc.b2 * (pkgs[2].mass - 1))) * (1 + (calc.b3 * (pkgs[3].mass - 1))) * (1 + (calc.b4 * (pkgs[4].mass - 1))) * (1 + (calc.b5 * (pkgs[5].mass - 1))) * (1 + (calc.b6 * (pkgs[6].mass - 1))) * (1 + (calc.b7 * (pkgs[7].mass - 1))) * (1 + (calc.b8 * (pkgs[8].mass - 1))) * (1 + (calc.b9 * (pkgs[9].mass - 1)))\n    } |> captured {\n        calc.diff: cur.sum - (st.total / 4)\n        calc.delta: cur.bits - st.mn\n        calc.unseen: 1 - st.seen\n    } |> captured {\n        calc.exact: 1 / ((calc.diff * calc.diff) + 1)\n        calc.less: calc.delta >> 63\n        calc.sameb: 1 / ((calc.delta * calc.delta) + 1)\n    } |> captured {\n        calc.better: calc.exact * (calc.unseen + (st.seen * calc.less))\n        calc.same: (calc.exact * st.seen) * calc.sameb\n        calc.mqless: (cur.p - st.mq) >> 63\n    } |> captured {\n        st.mq: (cur.p * (calc.better + (calc.same * calc.mqless))) + (st.mq * (1 - calc.better - (calc.same * calc.mqless)))\n        st.mn: (cur.bits * calc.better) + (st.mn * (1 - calc.better))\n        st.seen: calc.better + (st.seen * (1 - calc.better))\n    }\n    | done |> print-int(value: st.mq)\n| failed f |> print-int(value: f)"

day24-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day24-l26-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L26-001 native-balance-quantum-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L26-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} ln={{ l.nodecount:d }} cw={{ l.writecount:d }} ins={{ l.insertcount:d }} sw={{ l.storewritecount:d }} fc={{ l.forcount:d }}")

day24-part2-source(): src2
|> aburo/lowering:lower(source: src2, mode: 0): l2
|> aburo/driver:run(source: src2, scope: "aoc-day24-l26-part2"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L26-002 native-balance-quantum-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L26-002 driver complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evaln0={{ r2.evalfailurenodes[0]:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} drivern0={{ r2.driverfailurenodes[0]:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }} exprs={{ l2.exprcount:d }} refs={{ l2.refusalcount:d }} arms={{ l2.armcount:d }} ln={{ l2.nodecount:d }} cw={{ l2.writecount:d }} ins={{ l2.insertcount:d }} sw={{ l2.storewritecount:d }} fc={{ l2.forcount:d }}")
