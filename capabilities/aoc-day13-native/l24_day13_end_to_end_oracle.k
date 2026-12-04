// AOC-DAY13-L24 — end-to-end native vertical oracle, both parts. The
// checked-in Koru regression statement corpora stream through lane-local host
// fixtures as tagged integer tuples: -2 then original-person count, then one
// -1, source-person, neighbor-person, signed-delta tuple per input row. The
// fixtures own only file reading, sentence/token shape validation, decimal
// conversion, gain/lose sign decoding, dynamic person-name interning,
// duplicate/complete directed-pair input validation, tuple framing,
// source-order delivery, and loud malformed-input failure. Because signed
// delta is host-biased by +1000000 for nonnegative transport and Aburo
// subtracts exactly that bias before storing it; the ingest guard order still
// checks in-tuple phases before framing tags. Aburo source owns
// packed person-pair keys, sparse row ingestion, dense zero-filled table
// construction, factorial computation, factoradic permutation decode,
// unused-person selection, circular adjacency scoring including the closing
// edge, max scan, and final output. print-int owns only decimal host-visible
// output.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_131 input.k reads `A would gain|lose N happiness units by sitting next
// to B.` rows, interns names, keys directed happiness by packed person-pair
// integers, sweeps factorial permutations, and actual.txt pins 330. 810_132
// uses the byte-identical corpus and raises the seat count by one for the
// narrator with absent lookups contributing zero; actual.txt pins 286. Both
// lane inputs are byte-identical copies of the 729-byte statement corpus,
// sha256 9f2d1723c09243aeb7d7a3729ce3d87f687c8beca8f2107622480ab74efa2a94.
// These are statement-scale oracles, not personalized puzzle inputs.
//
// Capacity measurement for this exact contract: part one has n=4 people, fixes
// person 0 to break rotational symmetry, and sweeps (n-1)! = 6 arrangements.
// Part two has five seats including the narrator and sweeps (5-1)! = 24
// arrangements. The flattened state machine's measured worst transition count
// for part one is 1 boot + 3 factorial + 69 dense-fill + 12 copy +
// 6*(1 permutation init + 3*(1 digit + 3 selection scans + 1 edge) + 1 close)
// = 187 control iterations. Part two is 1 + 4 + 69 + 12 +
// 24*(1 + 4*(1 + 4 + 1) + 1) = 710 control iterations. Both are inside the
// evaluator's 1024 iterations-per-control bound; an unoptimized 5! scan would
// not be the honest circular contract because rotational symmetry is exact.
// No happiness delta, person count, permutation, or puzzle answer is
// host-hardcoded.
//
// Expected host-visible stdout contains exactly two puzzle output lines: 330
// and 286, each emitted by print-int. PASS lines avoid those decimal
// substrings.
//~ run
//~ expect: 330
//~ expect: PASS L24-001 native-dinner-table-optimal-part1 complete-no-failure
//~ expect: 286
//~ expect: PASS L24-002 native-dinner-table-with-self-part2 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    p2cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/happiness_rows_part1
import p2cap/happiness_rows_part2
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day13-l24-part1") {
    p1cap.happiness_rows_part1:happiness-rows-part1 -> happiness-rows-part1
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day13-l24-part2") {
    p2cap.happiness_rows_part2:happiness-rows-part2 -> happiness-rows-part2
    day1cap.print_int:print-int -> print-int
}

tor day13-part1-source { } -> string
day13-part1-source -> "store(rows, capacity: 16) {\n    key: i64\n    d: i64\n}\n\nstore(dense, capacity: 69) {\n    d: i64\n}\n\ncapture(inp) {\n    phase: 0\n    a: 0\n    b: 0\n}\n\ncapture(st) {\n    boot: 1\n    n: 0\n    r: 0\n    fill: 0\n    q: 0\n    fact: 0\n    fi: 0\n    phase: 0\n    k: 0\n    pos: 0\n    j: 0\n    used: 0\n    prev: 0\n    cost: 0\n    rem: 0\n    denom: 0\n    dig: 0\n    seen: 0\n    pick: 0\n    copykey: 0\n    copyval: 0\n    edge: 0\n    close: 0\n    total: 0\n    better: 0\n    best: 0\n}\n\nhappiness-rows-part1()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [inp.phase == 9] |> captured {\n            st.n: v\n            inp.phase: 0\n        }\n        | [inp.phase == 1] |> captured {\n            inp.a: v\n            inp.phase: 2\n        }\n        | [inp.phase == 2] |> captured {\n            inp.b: v\n            inp.phase: 3\n        }\n        | [inp.phase == 3] |> insert(rows) {\n            key: inp.a * 16 + inp.b\n            d: v - 1000000\n        } |> captured {\n            inp.phase: 0\n        }\n        | [v + 2 == 0] |> captured {\n            inp.phase: 9\n        }\n        | [v + 1 == 0] |> captured {\n            inp.phase: 1\n        }\n    | done\n| done n |> for(0..1024)\n    ! each step |> switch()\n        | [st.boot == 1] |> captured {\n            st.boot: 0\n            st.r: st.n - 1\n            st.fact: 1\n            st.fi: 1\n            st.best: 0 - 999999999\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            st.fact: st.fact * st.fi\n            st.fi: st.fi + 1\n            st.phase: 1 + 1 / ((st.fi - st.r) * (st.fi - st.r) + 1)\n        }\n        | [st.phase == 2] |> insert(dense) {\n            d: 0\n        } |> captured {\n            st.fill: st.fill + 1\n            st.phase: 2 + 1 / ((st.fill - 68) * (st.fill - 68) + 1)\n        }\n        | [st.phase == 3] |> captured {\n            st.copykey: rows[st.q].key\n            st.copyval: rows[st.q].d\n        } |> stored {\n            dense[st.copykey].d: st.copyval\n        } |> captured {\n            st.q: st.q + 1\n            st.phase: 3 + 1 / ((st.q - (rows.count - 1)) * (st.q - (rows.count - 1)) + 1)\n        }\n        | [st.phase == 4] |> captured {\n            st.used: 0\n            st.prev: 0\n            st.cost: 0\n            st.rem: st.fact\n            st.pos: 0\n            st.phase: 5\n        }\n        | [st.phase == 5] |> captured {\n            st.denom: st.rem / (st.r - st.pos)\n        } |> captured {\n            st.dig: (st.k / st.denom) % (st.r - st.pos)\n            st.seen: 0\n            st.pick: 0 - 1\n            st.j: 0\n            st.phase: 6\n        }\n        | [st.phase == 6] |> captured {\n            st.pick: st.pick + (1 - ((st.used >> st.j) & 1)) * (1 / ((st.seen - st.dig) * (st.seen - st.dig) + 1)) * (1 / ((st.pick + 1) * (st.pick + 1) + 1)) * (st.j + 1 - st.pick)\n            st.seen: st.seen + 1 - ((st.used >> st.j) & 1)\n            st.j: st.j + 1\n            st.phase: 6 + 1 / ((st.j - (st.r - 1)) * (st.j - (st.r - 1)) + 1)\n        }\n        | [st.phase == 7] |> captured {\n            st.edge: dense[st.prev * 16 + st.pick].d + dense[st.pick * 16 + st.prev].d\n        } |> captured {\n            st.cost: st.cost + st.edge\n            st.used: st.used | (1 << (st.pick - 1))\n            st.prev: st.pick\n            st.rem: st.denom\n            st.pos: st.pos + 1\n            st.phase: 5 + 3 * (1 / ((st.pos - (st.r - 1)) * (st.pos - (st.r - 1)) + 1))\n        }\n        | [st.phase == 8] |> captured {\n            st.close: dense[st.prev * 16].d + dense[st.prev].d\n        } |> captured {\n            st.total: st.cost + st.close\n        } |> captured {\n            st.better: (st.best - st.total) >> 63\n        } |> captured {\n            st.best: st.total * st.better + st.best * (1 - st.better)\n            st.k: st.k + 1\n            st.phase: 4 + 5 * (1 / ((st.k - (st.fact - 1)) * (st.k - (st.fact - 1)) + 1))\n        }\n    | done |> print-int(value: st.best)\n| failed f |> print-int(value: f)\n"

tor day13-part2-source { } -> string
day13-part2-source -> "store(rows, capacity: 16) {\n    key: i64\n    d: i64\n}\n\nstore(dense, capacity: 69) {\n    d: i64\n}\n\ncapture(inp) {\n    phase: 0\n    a: 0\n    b: 0\n}\n\ncapture(st) {\n    boot: 1\n    n: 0\n    r: 0\n    fill: 0\n    q: 0\n    fact: 0\n    fi: 0\n    phase: 0\n    k: 0\n    pos: 0\n    j: 0\n    used: 0\n    prev: 0\n    cost: 0\n    rem: 0\n    denom: 0\n    dig: 0\n    seen: 0\n    pick: 0\n    copykey: 0\n    copyval: 0\n    edge: 0\n    close: 0\n    total: 0\n    better: 0\n    best: 0\n}\n\nhappiness-rows-part2()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [inp.phase == 9] |> captured {\n            st.n: v\n            inp.phase: 0\n        }\n        | [inp.phase == 1] |> captured {\n            inp.a: v\n            inp.phase: 2\n        }\n        | [inp.phase == 2] |> captured {\n            inp.b: v\n            inp.phase: 3\n        }\n        | [inp.phase == 3] |> insert(rows) {\n            key: inp.a * 16 + inp.b\n            d: v - 1000000\n        } |> captured {\n            inp.phase: 0\n        }\n        | [v + 2 == 0] |> captured {\n            inp.phase: 9\n        }\n        | [v + 1 == 0] |> captured {\n            inp.phase: 1\n        }\n    | done\n| done n |> for(0..1024)\n    ! each step |> switch()\n        | [st.boot == 1] |> captured {\n            st.boot: 0\n            st.r: st.n\n            st.fact: 1\n            st.fi: 1\n            st.best: 0 - 999999999\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            st.fact: st.fact * st.fi\n            st.fi: st.fi + 1\n            st.phase: 1 + 1 / ((st.fi - st.r) * (st.fi - st.r) + 1)\n        }\n        | [st.phase == 2] |> insert(dense) {\n            d: 0\n        } |> captured {\n            st.fill: st.fill + 1\n            st.phase: 2 + 1 / ((st.fill - 68) * (st.fill - 68) + 1)\n        }\n        | [st.phase == 3] |> captured {\n            st.copykey: rows[st.q].key\n            st.copyval: rows[st.q].d\n        } |> stored {\n            dense[st.copykey].d: st.copyval\n        } |> captured {\n            st.q: st.q + 1\n            st.phase: 3 + 1 / ((st.q - (rows.count - 1)) * (st.q - (rows.count - 1)) + 1)\n        }\n        | [st.phase == 4] |> captured {\n            st.used: 0\n            st.prev: 0\n            st.cost: 0\n            st.rem: st.fact\n            st.pos: 0\n            st.phase: 5\n        }\n        | [st.phase == 5] |> captured {\n            st.denom: st.rem / (st.r - st.pos)\n        } |> captured {\n            st.dig: (st.k / st.denom) % (st.r - st.pos)\n            st.seen: 0\n            st.pick: 0 - 1\n            st.j: 0\n            st.phase: 6\n        }\n        | [st.phase == 6] |> captured {\n            st.pick: st.pick + (1 - ((st.used >> st.j) & 1)) * (1 / ((st.seen - st.dig) * (st.seen - st.dig) + 1)) * (1 / ((st.pick + 1) * (st.pick + 1) + 1)) * (st.j + 1 - st.pick)\n            st.seen: st.seen + 1 - ((st.used >> st.j) & 1)\n            st.j: st.j + 1\n            st.phase: 6 + 1 / ((st.j - (st.r - 1)) * (st.j - (st.r - 1)) + 1)\n        }\n        | [st.phase == 7] |> captured {\n            st.edge: dense[st.prev * 16 + st.pick].d + dense[st.pick * 16 + st.prev].d\n        } |> captured {\n            st.cost: st.cost + st.edge\n            st.used: st.used | (1 << (st.pick - 1))\n            st.prev: st.pick\n            st.rem: st.denom\n            st.pos: st.pos + 1\n            st.phase: 5 + 3 * (1 / ((st.pos - (st.r - 1)) * (st.pos - (st.r - 1)) + 1))\n        }\n        | [st.phase == 8] |> captured {\n            st.close: dense[st.prev * 16].d + dense[st.prev].d\n        } |> captured {\n            st.total: st.cost + st.close\n        } |> captured {\n            st.better: (st.best - st.total) >> 63\n        } |> captured {\n            st.best: st.total * st.better + st.best * (1 - st.better)\n            st.k: st.k + 1\n            st.phase: 4 + 5 * (1 / ((st.k - (st.fact - 1)) * (st.k - (st.fact - 1)) + 1))\n        }\n    | done |> print-int(value: st.best)\n| failed f |> print-int(value: f)\n"

day13-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day13-l24-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 2 and r.receiptplainints[1] == 330)
    | then |> std/io:print.ln("PASS L24-001 native-dinner-table-optimal-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L24-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} exoverflow={{ l.exproverflow:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} ln={{ l.nodecount:d }} cw={{ l.writecount:d }} fc={{ l.forcount:d }}")

day13-part2-source(): src2
|> aburo/lowering:lower(source: src2, mode: 0): l2
|> aburo/driver:run(source: src2, scope: "aoc-day13-l24-part2"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0 and r2.invocationcount == 2 and r2.receiptplainints[1] == 286)
    | then |> std/io:print.ln("PASS L24-002 native-dinner-table-with-self-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L24-002 driver complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evaln0={{ r2.evalfailurenodes[0]:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} drivern0={{ r2.driverfailurenodes[0]:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }} exprs={{ l2.exprcount:d }} exoverflow={{ l2.exproverflow:d }} refs={{ l2.refusalcount:d }} arms={{ l2.armcount:d }} ln={{ l2.nodecount:d }} cw={{ l2.writecount:d }} fc={{ l2.forcount:d }}")
