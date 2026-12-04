// AOC-DAY17-L22 — end-to-end native vertical oracle, both parts. The
// checked-in Koru regression statement corpora stream through lane-local host
// fixtures as tagged integer tuples: -1 then capacity. The fixtures own only file
// reading, line validation, decimal conversion, tuple framing, source-order delivery, and
// loud malformed-input failure. Aburo source owns store insertion, mask/count
// arithmetic, bit selection, subset-sum accumulation, exact-target counting,
// minimum-cardinality tracking, and final output. print-int owns only decimal
// host-visible output.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_171 input.txt is exactly the five-container statement corpus
// 20/15/10/5/5 and actual.txt pins 4 at target 25; 810_172 uses the
// byte-identical five-container corpus and actual.txt pins 3. The minimum
// cardinality is 2 containers and exactly 3 such subsets exist. These are
// statement-scale oracles, not the personalized target-150 puzzle input. Both
// lane copies are byte-identical to the reference inputs, sha256
// 38d2b00fbe6308487f76b134360ae49939b0f7e41488962ed069588f16a31856.
// The reference corpus has n=5, so the bitmask sweep is 2^5=32 masks and the
// flattened mask/bit control is 32*5=160 iterations, inside the measured
// evaluator control slice. No container value or puzzle answer is
// host-hardcoded.
//
// Expected host-visible stdout contains exactly two puzzle output lines: 4
// and 3, each emitted by print-int. PASS lines avoid those decimal substrings.
//~ run
//~ expect: 4
//~ expect: PASS L22-001 native-container-bitmask-part1 complete-no-failure
//~ expect: 3
//~ expect: PASS L22-002 native-container-minimum-part2 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    p2cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/container_ints_part1
import p2cap/container_ints_part2
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day17-l22-part1") {
    p1cap.container_ints_part1:container-ints-part1 -> container-ints-part1
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day17-l22-part2") {
    p2cap.container_ints_part2:container-ints-part2 -> container-ints-part2
    day1cap.print_int:print-int -> print-int
}

tor day17-part1-source { } -> string
day17-part1-source -> "store(cups, capacity: 5) {\n    liters: i64\n    ordinal: i64\n}\n\ncapture(cur) {\n    sum: 0\n    bits: 0\n}\n\ncapture(calc) {\n    mask: 0\n    i: 0\n    first: 0\n    bit: 0\n    diff: 0\n    exact: 0\n    last: 0\n}\n\ncapture(st) {\n    phase: 0\n    ways: 0\n    ingested: 0\n}\n\ncontainer-ints-part1()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [v + 1 == 0] |> captured {\n            st.phase: 1\n        }\n        | [st.phase == 1] |> insert(cups) {\n            ordinal: cups.count\n            liters: v\n        } |> captured {\n            st.ingested: st.ingested + 1\n            st.phase: 0\n        }\n    | done\n| done n |> for(0..(1 << st.ingested) * st.ingested)\n    ! each k |> switch()\n        | default |> captured {\n        calc.mask: k / st.ingested\n        calc.i: k % st.ingested\n    } |> captured {\n        calc.first: 1 / (calc.i * calc.i + 1)\n        calc.bit: (calc.mask >> calc.i) & 1\n    } |> captured {\n        cur.sum: cur.sum * (1 - calc.first) + cups[calc.i].liters * calc.bit\n        cur.bits: cur.bits * (1 - calc.first) + calc.bit\n    } |> captured {\n        calc.diff: cur.sum - 25\n        calc.last: 1 / ((calc.i - st.ingested + 1) * (calc.i - st.ingested + 1) + 1)\n    } |> captured {\n        calc.exact: 1 / (calc.diff * calc.diff + 1)\n    } |> captured {\n        st.ways: st.ways + calc.last * calc.exact\n    }\n    | done |> print-int(value: st.ways)\n| failed f |> print-int(value: f)\n"

tor day17-part2-source { } -> string
day17-part2-source -> "store(cups, capacity: 5) {\n    liters: i64\n    ordinal: i64\n}\n\ncapture(cur) {\n    sum: 0\n    bits: 0\n}\n\ncapture(calc) {\n    mask: 0\n    i: 0\n    first: 0\n    bit: 0\n    diff: 0\n    exact: 0\n    last: 0\n    valid: 0\n    delta: 0\n    less: 0\n    samebits: 0\n    unseen: 0\n    better: 0\n    same: 0\n}\n\ncapture(st) {\n    phase: 0\n    ways: 0\n    mn: 0\n    seen: 0\n    ingested: 0\n}\n\ncontainer-ints-part2()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [v + 1 == 0] |> captured {\n            st.phase: 1\n        }\n        | [st.phase == 1] |> insert(cups) {\n            ordinal: cups.count\n            liters: v\n        } |> captured {\n            st.ingested: st.ingested + 1\n            st.phase: 0\n        }\n    | done\n| done n |> for(0..(1 << st.ingested) * st.ingested)\n    ! each k |> switch()\n        | default |> captured {\n        calc.mask: k / st.ingested\n        calc.i: k % st.ingested\n    } |> captured {\n        calc.first: 1 / (calc.i * calc.i + 1)\n        calc.bit: (calc.mask >> calc.i) & 1\n    } |> captured {\n        cur.sum: cur.sum * (1 - calc.first) + cups[calc.i].liters * calc.bit\n        cur.bits: cur.bits * (1 - calc.first) + calc.bit\n    } |> captured {\n        calc.diff: cur.sum - 25\n        calc.last: 1 / ((calc.i - st.ingested + 1) * (calc.i - st.ingested + 1) + 1)\n    } |> captured {\n        calc.exact: 1 / (calc.diff * calc.diff + 1)\n    } |> captured {\n        calc.valid: calc.last * calc.exact\n        calc.delta: cur.bits - st.mn\n        calc.unseen: 1 - st.seen\n    } |> captured {\n        calc.less: calc.delta >> 63\n        calc.samebits: 1 / (calc.delta * calc.delta + 1)\n    } |> captured {\n        calc.better: calc.valid * (calc.unseen + st.seen * calc.less)\n        calc.same: calc.valid * calc.samebits\n    } |> captured {\n        st.seen: st.seen + calc.better\n        st.mn: cur.bits * calc.better + st.mn * (1 - calc.better)\n        st.ways: calc.better + (st.ways + 1) * calc.same + st.ways * (1 - calc.better - calc.same)\n    }\n    | done |> print-int(value: st.ways)\n| failed f |> print-int(value: f)\n"

day17-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day17-l22-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L22-001 native-container-bitmask-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L22-001 c={{ r.complete:d }} p={{ r.parseverdict:d }} ef={{ r.evalfailurecount:d }} ec={{ r.evalfailureclasses[0]:d }} df={{ r.driverfailurecount:d }} dc={{ r.driverfailureclasses[0]:d }} da={{ r.driverfailureactivations[0]:d }} in0={{ r.invocationnodes[0]:d }} ic0={{ r.invocationcaps[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} cw={{ l.writecount:d }} fc={{ l.forcount:d }} v0={{ l.nodeverbstarts[0]:d }},{{ l.nodeverbends[0]:d }} v1={{ l.nodeverbstarts[1]:d }},{{ l.nodeverbends[1]:d }} v2={{ l.nodeverbstarts[2]:d }},{{ l.nodeverbends[2]:d }} v3={{ l.nodeverbstarts[3]:d }},{{ l.nodeverbends[3]:d }} v4={{ l.nodeverbstarts[4]:d }},{{ l.nodeverbends[4]:d }}")

day17-part2-source(): src2
|> aburo/lowering:lower(source: src2, mode: 0): l2
|> aburo/driver:run(source: src2, scope: "aoc-day17-l22-part2"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L22-002 native-container-minimum-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L22-002 c={{ r2.complete:d }} p={{ r2.parseverdict:d }} ef={{ r2.evalfailurecount:d }} ec={{ r2.evalfailureclasses[0]:d }} df={{ r2.driverfailurecount:d }} dc={{ r2.driverfailureclasses[0]:d }} da={{ r2.driverfailureactivations[0]:d }} in0={{ r2.invocationnodes[0]:d }} ic0={{ r2.invocationcaps[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }} exprs={{ l2.exprcount:d }} refs={{ l2.refusalcount:d }} arms={{ l2.armcount:d }} cw={{ l2.writecount:d }} fc={{ l2.forcount:d }} v0={{ l2.nodeverbstarts[0]:d }},{{ l2.nodeverbends[0]:d }} v1={{ l2.nodeverbstarts[1]:d }},{{ l2.nodeverbends[1]:d }} v2={{ l2.nodeverbstarts[2]:d }},{{ l2.nodeverbends[2]:d }} v3={{ l2.nodeverbstarts[3]:d }},{{ l2.nodeverbends[3]:d }} v4={{ l2.nodeverbstarts[4]:d }},{{ l2.nodeverbends[4]:d }}")
