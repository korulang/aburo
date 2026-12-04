// AOC-DAY9-L24 — end-to-end native vertical oracle, both parts. The
// checked-in Koru regression statement corpora stream through lane-local host
// fixtures as tagged integer tuples: -2 then distinct-city count, then one
// -1, canonical-low-city, canonical-high-city, distance tuple per input row. The fixtures own only file
// reading, line/token shape validation, decimal conversion, dynamic city-name
// interning, unique-complete-pair input validation, tuple framing, source-order
// delivery, and loud malformed-input failure. Aburo source owns tuple decode,
// canonical packed city-pair keys, store insertion, factorial computation,
// factoradic permutation decode, unused-city selection, distance lookup by key,
// route cost accumulation, min/max scan, and final output. Because the measured
// evaluator surface executes only each capture's first seed field, the program
// uses that field as a boot flag and explicitly initializes the remaining state
// in the first control iteration, the same shape pinned by the day20 vertical.
// print-int owns only
// decimal host-visible output.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_091 input.k reads `A to B = D` rows, interns names, keys symmetric
// distances by packed city-pair integers, sweeps k in 0..N! through Lehmer
// digits, and actual.txt pins 605; 810_092 uses the byte-identical corpus and
// the same sweep with maximum scan, and actual.txt pins 982. input.txt is
// exactly the 71-byte London/Dublin/Belfast statement corpus, sha256
// 1d25303c24625981b95d95d1c30e51a41723d65fe527afb336ee79dfcd4ceeaa in both
// lane copies. This is a statement-scale oracle, not a personalized puzzle
// input. The corpus has n=3 and m=3. The exact factorial sweep is 3!=6
// permutations. This lane's flattened factoradic/key-scan control uses exactly
// 171 micro-iterations for that shape, inside the evaluator's 1024-iteration
// bound; the same shape at n=4 would need 1276 micro-iterations before
// factorial overhead, so the cap honestly admits the statement corpus but not
// one city more. No distance, city count, permutation, or puzzle answer is
// host-hardcoded.
//
// Expected host-visible stdout contains exactly two puzzle output lines: 605
// and 982, each emitted by print-int. PASS lines avoid those decimal substrings.
//~ run
//~ expect: 605
//~ expect: PASS L24-001 native-single-night-shortest-part1 complete-no-failure
//~ expect: 982
//~ expect: PASS L24-002 native-single-night-longest-part2 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    p2cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/distance_rows_part1
import p2cap/distance_rows_part2
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day9-l24-part1") {
    p1cap.distance_rows_part1:distance-rows-part1 -> distance-rows-part1
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day9-l24-part2") {
    p2cap.distance_rows_part2:distance-rows-part2 -> distance-rows-part2
    day1cap.print_int:print-int -> print-int
}

tor day9-part1-source { } -> string
day9-part1-source -> "store(edges, capacity: 120) {\n    key: i64\n    a: i64\n    b: i64\n    d: i64\n}\n\ncapture(inp) {\n    phase: 0\n    a: 0\n    b: 0\n}\n\ncapture(st) {\n    boot: 1\n    n: 0\n    m: 0\n    fact: 0\n    fi: 0\n    phase: 0\n    k: 0\n    pos: 0\n    j: 0\n    used: 0\n    prev: -1\n    cost: 0\n    rem: 0\n    denom: 0\n    dig: 0\n    seen: 0\n    pick: -1\n    key: 0\n    q: 0\n    edge: 0\n    found: 0\n    best: 999999999\n}\n\ncapture(calc) {\n    ablt: 0\n    fdone: 0\n    last: 0\n    unused: 0\n    seeneq: 0\n    notpick: 0\n    take: 0\n    diff: 0\n    lt: 0\n    keyeq: 0\n    qlast: 0\n    firstpos: 0\n    lastpos: 0\n    lpermraw: 0\n    lastperm: 0\n    better: 0\n}\n\ndistance-rows-part1()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [v + 2 == 0] |> captured {\n            inp.phase: 9\n        }\n        | [v + 1 == 0] |> captured {\n            inp.phase: 1\n        }\n        | [inp.phase == 9] |> captured {\n            st.n: v\n            inp.phase: 0\n        }\n        | [inp.phase == 1] |> captured {\n            inp.a: v\n            inp.phase: 2\n        }\n        | [inp.phase == 2] |> captured {\n            inp.b: v\n            inp.phase: 3\n        }\n        | [inp.phase == 3] |> insert(edges) {\n            key: inp.a * 16 + inp.b\n            a: inp.a\n            b: inp.b\n            d: v\n        } |> captured {\n            inp.phase: 0\n        }\n    | done\n| done n |> for(0..1024)\n    ! each step |> switch()\n        | [st.boot == 1] |> captured {\n            st.boot: 0\n            st.fact: 1\n            st.fi: 1\n            st.phase: 1\n            st.best: 999999999\n        }\n        | [st.phase == 1] |> captured {\n            st.fact: st.fact * st.fi\n            st.fi: st.fi + 1\n            st.phase: 1 + 1 / ((st.fi - st.n) * (st.fi - st.n) + 1)\n        }\n        | [st.phase == 2] |> captured {\n            st.used: 0\n            st.prev: -1\n            st.cost: 0\n            st.rem: st.fact\n            st.pos: 0\n            st.phase: 3\n        }\n        | [st.phase == 3] |> captured {\n            st.denom: st.rem / (st.n - st.pos)\n        } |> captured {\n            st.dig: (st.k / st.denom) % (st.n - st.pos)\n            st.seen: 0\n            st.pick: -1\n            st.j: 0\n            st.phase: 4\n        }\n        | [st.phase == 4] |> captured {\n            calc.unused: 1 - ((st.used >> st.j) & 1)\n            calc.seeneq: 1 / ((st.seen - st.dig) * (st.seen - st.dig) + 1)\n            calc.notpick: 1 / ((st.pick + 1) * (st.pick + 1) + 1)\n            calc.last: 1 / ((st.j - (st.n - 1)) * (st.j - (st.n - 1)) + 1)\n        } |> captured {\n            st.pick: st.pick + calc.unused * calc.seeneq * calc.notpick * (st.j - st.pick)\n            st.seen: st.seen + calc.unused\n            st.j: st.j + 1\n            st.phase: 4 + calc.last\n        }\n        | [st.phase == 5] |> captured {\n            st.key: ((st.prev - st.pick) >> 63) * (st.prev * 16 + st.pick) + (1 - ((st.prev - st.pick) >> 63)) * (st.pick * 16 + st.prev)\n            st.q: 0\n            st.edge: 0\n            st.phase: 6\n        }\n        | [st.phase == 6] |> captured {\n            calc.keyeq: 1 / ((edges[st.q].key - st.key) * (edges[st.q].key - st.key) + 1)\n            calc.qlast: 1 / ((st.q - (edges.count - 1)) * (st.q - (edges.count - 1)) + 1)\n        } |> captured {\n            st.edge: edges[st.q].d * calc.keyeq + st.edge * (1 - calc.keyeq)\n            st.q: st.q + 1\n            st.phase: 6 + calc.qlast\n        }\n        | [st.phase == 7] |> captured {\n            calc.firstpos: 1 / ((st.prev + 1) * (st.prev + 1) + 1)\n            calc.lastpos: 1 / ((st.pos - (st.n - 1)) * (st.pos - (st.n - 1)) + 1)\n            calc.lpermraw: 1 / ((st.k - (st.fact - 1)) * (st.k - (st.fact - 1)) + 1)\n        } |> captured {\n            st.cost: st.cost + st.edge * (1 - calc.firstpos)\n            st.used: st.used | (1 << st.pick)\n            st.prev: st.pick\n            st.rem: st.denom\n            st.pos: st.pos + 1\n        } |> captured {\n            calc.better: calc.lastpos * ((st.cost - st.best) >> 63)\n        } |> captured {\n            st.best: st.cost * calc.better + st.best * (1 - calc.better)\n            st.k: st.k + calc.lastpos\n            st.phase: 3 - calc.lastpos + 6 * calc.lpermraw * calc.lastpos\n        }\n    | done |> print-int(value: st.best)\n| failed f |> print-int(value: f)\n"

tor day9-part2-source { } -> string
day9-part2-source -> "store(edges, capacity: 120) {\n    key: i64\n    a: i64\n    b: i64\n    d: i64\n}\n\ncapture(inp) {\n    phase: 0\n    a: 0\n    b: 0\n}\n\ncapture(st) {\n    boot: 1\n    n: 0\n    m: 0\n    fact: 0\n    fi: 0\n    phase: 0\n    k: 0\n    pos: 0\n    j: 0\n    used: 0\n    prev: -1\n    cost: 0\n    rem: 0\n    denom: 0\n    dig: 0\n    seen: 0\n    pick: -1\n    key: 0\n    q: 0\n    edge: 0\n    found: 0\n    best: -1\n}\n\ncapture(calc) {\n    ablt: 0\n    fdone: 0\n    last: 0\n    unused: 0\n    seeneq: 0\n    notpick: 0\n    take: 0\n    diff: 0\n    lt: 0\n    keyeq: 0\n    qlast: 0\n    firstpos: 0\n    lastpos: 0\n    lpermraw: 0\n    lastperm: 0\n    better: 0\n}\n\ndistance-rows-part2()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [v + 2 == 0] |> captured {\n            inp.phase: 9\n        }\n        | [v + 1 == 0] |> captured {\n            inp.phase: 1\n        }\n        | [inp.phase == 9] |> captured {\n            st.n: v\n            inp.phase: 0\n        }\n        | [inp.phase == 1] |> captured {\n            inp.a: v\n            inp.phase: 2\n        }\n        | [inp.phase == 2] |> captured {\n            inp.b: v\n            inp.phase: 3\n        }\n        | [inp.phase == 3] |> insert(edges) {\n            key: inp.a * 16 + inp.b\n            a: inp.a\n            b: inp.b\n            d: v\n        } |> captured {\n            inp.phase: 0\n        }\n    | done\n| done n |> for(0..1024)\n    ! each step |> switch()\n        | [st.boot == 1] |> captured {\n            st.boot: 0\n            st.fact: 1\n            st.fi: 1\n            st.phase: 1\n            st.best: -1\n        }\n        | [st.phase == 1] |> captured {\n            st.fact: st.fact * st.fi\n            st.fi: st.fi + 1\n            st.phase: 1 + 1 / ((st.fi - st.n) * (st.fi - st.n) + 1)\n        }\n        | [st.phase == 2] |> captured {\n            st.used: 0\n            st.prev: -1\n            st.cost: 0\n            st.rem: st.fact\n            st.pos: 0\n            st.phase: 3\n        }\n        | [st.phase == 3] |> captured {\n            st.denom: st.rem / (st.n - st.pos)\n        } |> captured {\n            st.dig: (st.k / st.denom) % (st.n - st.pos)\n            st.seen: 0\n            st.pick: -1\n            st.j: 0\n            st.phase: 4\n        }\n        | [st.phase == 4] |> captured {\n            calc.unused: 1 - ((st.used >> st.j) & 1)\n            calc.seeneq: 1 / ((st.seen - st.dig) * (st.seen - st.dig) + 1)\n            calc.notpick: 1 / ((st.pick + 1) * (st.pick + 1) + 1)\n            calc.last: 1 / ((st.j - (st.n - 1)) * (st.j - (st.n - 1)) + 1)\n        } |> captured {\n            st.pick: st.pick + calc.unused * calc.seeneq * calc.notpick * (st.j - st.pick)\n            st.seen: st.seen + calc.unused\n            st.j: st.j + 1\n            st.phase: 4 + calc.last\n        }\n        | [st.phase == 5] |> captured {\n            st.key: ((st.prev - st.pick) >> 63) * (st.prev * 16 + st.pick) + (1 - ((st.prev - st.pick) >> 63)) * (st.pick * 16 + st.prev)\n            st.q: 0\n            st.edge: 0\n            st.phase: 6\n        }\n        | [st.phase == 6] |> captured {\n            calc.keyeq: 1 / ((edges[st.q].key - st.key) * (edges[st.q].key - st.key) + 1)\n            calc.qlast: 1 / ((st.q - (edges.count - 1)) * (st.q - (edges.count - 1)) + 1)\n        } |> captured {\n            st.edge: edges[st.q].d * calc.keyeq + st.edge * (1 - calc.keyeq)\n            st.q: st.q + 1\n            st.phase: 6 + calc.qlast\n        }\n        | [st.phase == 7] |> captured {\n            calc.firstpos: 1 / ((st.prev + 1) * (st.prev + 1) + 1)\n            calc.lastpos: 1 / ((st.pos - (st.n - 1)) * (st.pos - (st.n - 1)) + 1)\n            calc.lpermraw: 1 / ((st.k - (st.fact - 1)) * (st.k - (st.fact - 1)) + 1)\n        } |> captured {\n            st.cost: st.cost + st.edge * (1 - calc.firstpos)\n            st.used: st.used | (1 << st.pick)\n            st.prev: st.pick\n            st.rem: st.denom\n            st.pos: st.pos + 1\n        } |> captured {\n            calc.better: calc.lastpos * ((st.best - st.cost) >> 63)\n        } |> captured {\n            st.best: st.cost * calc.better + st.best * (1 - calc.better)\n            st.k: st.k + calc.lastpos\n            st.phase: 3 - calc.lastpos + 6 * calc.lpermraw * calc.lastpos\n        }\n    | done |> print-int(value: st.best)\n| failed f |> print-int(value: f)\n"

day9-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day9-l24-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 2 and r.receiptplainints[1] == 605)
    | then |> std/io:print.ln("PASS L24-001 native-single-night-shortest-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L24-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} exoverflow={{ l.exproverflow:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} ln={{ l.nodecount:d }} cw={{ l.writecount:d }} fc={{ l.forcount:d }}")

day9-part2-source(): src2
|> aburo/lowering:lower(source: src2, mode: 0): l2
|> aburo/driver:run(source: src2, scope: "aoc-day9-l24-part2"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0 and r2.invocationcount == 2 and r2.receiptplainints[1] == 982)
    | then |> std/io:print.ln("PASS L24-002 native-single-night-longest-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L24-002 driver complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evaln0={{ r2.evalfailurenodes[0]:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} drivern0={{ r2.driverfailurenodes[0]:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }} exprs={{ l2.exprcount:d }} exoverflow={{ l2.exproverflow:d }} refs={{ l2.refusalcount:d }} arms={{ l2.armcount:d }} ln={{ l2.nodecount:d }} cw={{ l2.writecount:d }} fc={{ l2.forcount:d }}")
