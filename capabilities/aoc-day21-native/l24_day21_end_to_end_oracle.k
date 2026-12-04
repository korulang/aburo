// AOC-DAY21-L24 — end-to-end native vertical oracle, both parts. The
// checked-in Koru regression statement input streams through lane-local host
// fixtures as three positive decimal integer cells: boss hit points, boss
// damage, boss armor. The fixtures own only file reading, single-line
// three-decimal shape validation, integer conversion, cell framing, and loud
// malformed-input failure. Aburo source owns shop-table interpretation,
// equipment enumeration, closed-form turn arithmetic, win/loss selection,
// minimum/maximum gold scan, and final output. print-int owns only decimal
// host-visible output.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_211 input.k reads `bh bd ba` and searches weapon w(0..4), armor
// a(0=none..5), and valid ring selections; player hit points are 100, damage
// per turn is max(1, attack - defense), victory is ceil(boss-hp/player-effect)
// <= ceil(100/boss-effect), and actual.txt pins cheapest win 78. 810_212 uses
// the byte-identical input and actual.txt pins priciest loss 148. Both lane
// inputs are byte-identical copies of the reference `104 8 1\n`, sha256
// f1e71d7238a8c7e67540c69dd9234a65ca520754b574f8d37a65adde1f3d8d1b. These
// are statement-scale constructed oracles, not personalized puzzle inputs.
//
// Capacity measurement for this exact contract: valid ring selections are
// exactly 1 empty + 6 single + 15 unordered pairs = 22. The flattened sweep
// is therefore 5 weapons * 6 armor states * 22 ring selections = 660 bounded
// control iterations, inside the evaluator's 1024 iteration bound. No battle
// is iteratively simulated: each uses closed-form ceil division. The fixed
// shop tables are bit-packed positive i64 constants inside Aburo source and
// unpacked by shifts/masks; no puzzle answer or boss stat is host-hardcoded.
// Maximum possible cost is 356, so the part-one sentinel 999 cannot become a
// winning answer. All intermediate values are small positive i64 except the
// transient negative differences used only for sign-bit branchless selection.
// Capture-seed surface note: the current evaluator seed slice evaluates only
// the ordinal-zero seed field of each capture root (documented lowering
// boundary). Part one therefore declares `best` first so 999 is that seed;
// every other capture seed in both programs is zero, the initial cell state.
// Scan-update dependencies are split across chained captured blocks because
// writes inside one block read the pre-update snapshot.
//
// Expected host-visible stdout contains exactly two puzzle output lines: 78
// and 148, each emitted by print-int. PASS lines avoid those decimal
// substrings.
//~ run
//~ expect: 78
//~ expect: PASS L24-001 native-rpg-shop-cheapest-part1 complete-no-failure
//~ expect: 148
//~ expect: PASS L24-002 native-rpg-shop-priciest-loss-part2 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    p2cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/boss_ints_part1
import p2cap/boss_ints_part2
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day21-l24-part1") {
    p1cap.boss_ints_part1:boss-ints-part1 -> boss-ints-part1
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day21-l24-part2") {
    p2cap.boss_ints_part2:boss-ints-part2 -> boss-ints-part2
    day1cap.print_int:print-int -> print-int
}

tor day21-part1-source { } -> string
day21-part1-source -> "capture(st) {\n    best: 999\n    phase: 0\n    bh: 0\n    bd: 0\n    ba: 0\n}\n\ncapture(calc) {\n    w: 0\n    rem: 0\n    a: 0\n    ring: 0\n    wshift: 0\n    ashift: 0\n    high: 0\n    low: 0\n    base: 0\n    pshift: 0\n    wrow: 0\n    arow: 0\n    wcost: 0\n    wdmg: 0\n    acost: 0\n    aarmor: 0\n    r1lo: 0\n    r1hi: 0\n    r2lo: 0\n    r2hi: 0\n    r1: 0\n    r2: 0\n    r1cshift: 0\n    r2cshift: 0\n    r1bshift: 0\n    r2bshift: 0\n    r1cost: 0\n    r2cost: 0\n    r1dmg: 0\n    r2dmg: 0\n    r1arm: 0\n    r2arm: 0\n    ringcost: 0\n    ringdmg: 0\n    ringarmor: 0\n    cost: 0\n    attack: 0\n    armor: 0\n    pdiff: 0\n    bdiff: 0\n    ppos: 0\n    bpos: 0\n    pe: 0\n    be: 0\n    pturns: 0\n    bturns: 0\n    win: 0\n    loss: 0\n    candidate: 0\n    delta: 0\n    take: 0\n}\n\nboss-ints-part1()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [st.phase == 0] |> captured {\n            st.bh: v\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            st.bd: v\n            st.phase: 2\n        }\n        | default |> captured {\n            st.ba: v\n            st.phase: 3\n        }\n    | done\n| done n |> for(0..660)\n    ! each k |> switch()\n        | default |> captured {\n            calc.w: k / 132\n            calc.rem: k % 132\n        } |> captured {\n            calc.a: calc.rem / 22\n            calc.ring: calc.rem % 22\n        } |> captured {\n            calc.wshift: calc.w * 11\n            calc.ashift: calc.a * 10\n            calc.high: (10 - calc.ring) >> 63\n        } |> captured {\n            calc.wrow: (19324263782961672 >> calc.wshift) & 2047\n            calc.arow: (836063613728994304 >> calc.ashift) & 1023\n            calc.low: 1 - calc.high\n            calc.base: calc.ring - 11 * calc.high\n        } |> captured {\n            calc.pshift: calc.base * 3\n            calc.wcost: calc.wrow & 127\n            calc.wdmg: (calc.wrow >> 7) & 15\n            calc.acost: calc.arow & 127\n            calc.aarmor: (calc.arow >> 7) & 7\n        } |> captured {\n            calc.r1lo: (1228588680 >> calc.pshift) & 7\n            calc.r1hi: (5979874449 >> calc.pshift) & 7\n            calc.r2lo: (5960105984 >> calc.pshift) & 7\n            calc.r2hi: (7345695518 >> calc.pshift) & 7\n        } |> captured {\n            calc.r1: calc.r1lo * calc.low + calc.r1hi * calc.high\n            calc.r2: calc.r2lo * calc.low + calc.r2hi * calc.high\n        } |> captured {\n            calc.r1cshift: calc.r1 * 7\n            calc.r2cshift: calc.r2 * 7\n            calc.r1bshift: calc.r1 * 2\n            calc.r2bshift: calc.r2 * 2\n        } |> captured {\n            calc.r1cost: (353223689669760 >> calc.r1cshift) & 127\n            calc.r2cost: (353223689669760 >> calc.r2cshift) & 127\n            calc.r1dmg: (228 >> calc.r1bshift) & 3\n            calc.r2dmg: (228 >> calc.r2bshift) & 3\n            calc.r1arm: (14592 >> calc.r1bshift) & 3\n            calc.r2arm: (14592 >> calc.r2bshift) & 3\n        } |> captured {\n            calc.ringcost: calc.r1cost + calc.r2cost\n            calc.ringdmg: calc.r1dmg + calc.r2dmg\n            calc.ringarmor: calc.r1arm + calc.r2arm\n        } |> captured {\n            calc.cost: calc.wcost + calc.acost + calc.ringcost\n            calc.attack: calc.wdmg + calc.ringdmg\n            calc.armor: calc.aarmor + calc.ringarmor\n        } |> captured {\n            calc.pdiff: calc.attack - st.ba\n            calc.bdiff: st.bd - calc.armor\n        } |> captured {\n            calc.ppos: 1 - ((calc.pdiff - 1) >> 63)\n            calc.bpos: 1 - ((calc.bdiff - 1) >> 63)\n        } |> captured {\n            calc.pe: calc.pdiff * calc.ppos + (1 - calc.ppos)\n            calc.be: calc.bdiff * calc.bpos + (1 - calc.bpos)\n        } |> captured {\n            calc.pturns: (st.bh + calc.pe - 1) / calc.pe\n            calc.bturns: (100 + calc.be - 1) / calc.be\n        } |> captured {\n            calc.win: (calc.pturns - calc.bturns - 1) >> 63\n        } |> captured {\n            calc.candidate: calc.cost * calc.win + 999 * (1 - calc.win)\n        } |> captured {\n            calc.delta: calc.candidate - st.best\n        } |> captured {\n            calc.take: calc.delta >> 63\n        } |> captured {\n            st.best: calc.candidate * calc.take + st.best * (1 - calc.take)\n        }\n    | done |> print-int(value: st.best)\n| failed f |> print-int(value: f)\n"

tor day21-part2-source { } -> string
day21-part2-source -> "capture(st) {\n    phase: 0\n    bh: 0\n    bd: 0\n    ba: 0\n    best: 0\n}\n\ncapture(calc) {\n    w: 0\n    rem: 0\n    a: 0\n    ring: 0\n    wshift: 0\n    ashift: 0\n    high: 0\n    low: 0\n    base: 0\n    pshift: 0\n    wrow: 0\n    arow: 0\n    wcost: 0\n    wdmg: 0\n    acost: 0\n    aarmor: 0\n    r1lo: 0\n    r1hi: 0\n    r2lo: 0\n    r2hi: 0\n    r1: 0\n    r2: 0\n    r1cshift: 0\n    r2cshift: 0\n    r1bshift: 0\n    r2bshift: 0\n    r1cost: 0\n    r2cost: 0\n    r1dmg: 0\n    r2dmg: 0\n    r1arm: 0\n    r2arm: 0\n    ringcost: 0\n    ringdmg: 0\n    ringarmor: 0\n    cost: 0\n    attack: 0\n    armor: 0\n    pdiff: 0\n    bdiff: 0\n    ppos: 0\n    bpos: 0\n    pe: 0\n    be: 0\n    pturns: 0\n    bturns: 0\n    win: 0\n    loss: 0\n    candidate: 0\n    delta: 0\n    take: 0\n}\n\nboss-ints-part2()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [st.phase == 0] |> captured {\n            st.bh: v\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            st.bd: v\n            st.phase: 2\n        }\n        | default |> captured {\n            st.ba: v\n            st.phase: 3\n        }\n    | done\n| done n |> for(0..660)\n    ! each k |> switch()\n        | default |> captured {\n            calc.w: k / 132\n            calc.rem: k % 132\n        } |> captured {\n            calc.a: calc.rem / 22\n            calc.ring: calc.rem % 22\n        } |> captured {\n            calc.wshift: calc.w * 11\n            calc.ashift: calc.a * 10\n            calc.high: (10 - calc.ring) >> 63\n        } |> captured {\n            calc.wrow: (19324263782961672 >> calc.wshift) & 2047\n            calc.arow: (836063613728994304 >> calc.ashift) & 1023\n            calc.low: 1 - calc.high\n            calc.base: calc.ring - 11 * calc.high\n        } |> captured {\n            calc.pshift: calc.base * 3\n            calc.wcost: calc.wrow & 127\n            calc.wdmg: (calc.wrow >> 7) & 15\n            calc.acost: calc.arow & 127\n            calc.aarmor: (calc.arow >> 7) & 7\n        } |> captured {\n            calc.r1lo: (1228588680 >> calc.pshift) & 7\n            calc.r1hi: (5979874449 >> calc.pshift) & 7\n            calc.r2lo: (5960105984 >> calc.pshift) & 7\n            calc.r2hi: (7345695518 >> calc.pshift) & 7\n        } |> captured {\n            calc.r1: calc.r1lo * calc.low + calc.r1hi * calc.high\n            calc.r2: calc.r2lo * calc.low + calc.r2hi * calc.high\n        } |> captured {\n            calc.r1cshift: calc.r1 * 7\n            calc.r2cshift: calc.r2 * 7\n            calc.r1bshift: calc.r1 * 2\n            calc.r2bshift: calc.r2 * 2\n        } |> captured {\n            calc.r1cost: (353223689669760 >> calc.r1cshift) & 127\n            calc.r2cost: (353223689669760 >> calc.r2cshift) & 127\n            calc.r1dmg: (228 >> calc.r1bshift) & 3\n            calc.r2dmg: (228 >> calc.r2bshift) & 3\n            calc.r1arm: (14592 >> calc.r1bshift) & 3\n            calc.r2arm: (14592 >> calc.r2bshift) & 3\n        } |> captured {\n            calc.ringcost: calc.r1cost + calc.r2cost\n            calc.ringdmg: calc.r1dmg + calc.r2dmg\n            calc.ringarmor: calc.r1arm + calc.r2arm\n        } |> captured {\n            calc.cost: calc.wcost + calc.acost + calc.ringcost\n            calc.attack: calc.wdmg + calc.ringdmg\n            calc.armor: calc.aarmor + calc.ringarmor\n        } |> captured {\n            calc.pdiff: calc.attack - st.ba\n            calc.bdiff: st.bd - calc.armor\n        } |> captured {\n            calc.ppos: 1 - ((calc.pdiff - 1) >> 63)\n            calc.bpos: 1 - ((calc.bdiff - 1) >> 63)\n        } |> captured {\n            calc.pe: calc.pdiff * calc.ppos + (1 - calc.ppos)\n            calc.be: calc.bdiff * calc.bpos + (1 - calc.bpos)\n        } |> captured {\n            calc.pturns: (st.bh + calc.pe - 1) / calc.pe\n            calc.bturns: (100 + calc.be - 1) / calc.be\n        } |> captured {\n            calc.win: (calc.pturns - calc.bturns - 1) >> 63\n        } |> captured {\n            calc.loss: 1 - calc.win\n        } |> captured {\n            calc.candidate: calc.cost * calc.loss\n        } |> captured {\n            calc.delta: st.best - calc.candidate\n        } |> captured {\n            calc.take: calc.delta >> 63\n        } |> captured {\n            st.best: calc.candidate * calc.take + st.best * (1 - calc.take)\n        }\n    | done |> print-int(value: st.best)\n| failed f |> print-int(value: f)\n"

day21-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day21-l24-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 2 and r.receiptplainints[1] == 78)
    | then |> std/io:print.ln("PASS L24-001 native-rpg-shop-cheapest-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L24-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} ln={{ l.nodecount:d }} cw={{ l.writecount:d }} fc={{ l.forcount:d }}")

day21-part2-source(): src2
|> aburo/lowering:lower(source: src2, mode: 0): l2
|> aburo/driver:run(source: src2, scope: "aoc-day21-l24-part2"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0 and r2.invocationcount == 2 and r2.receiptplainints[1] == 148)
    | then |> std/io:print.ln("PASS L24-002 native-rpg-shop-priciest-loss-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L24-002 driver complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evaln0={{ r2.evalfailurenodes[0]:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} drivern0={{ r2.driverfailurenodes[0]:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }} exprs={{ l2.exprcount:d }} refs={{ l2.refusalcount:d }} arms={{ l2.armcount:d }} ln={{ l2.nodecount:d }} cw={{ l2.writecount:d }} fc={{ l2.forcount:d }}")
