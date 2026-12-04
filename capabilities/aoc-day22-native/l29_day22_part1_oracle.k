// AOC-DAY22-L29 — native vertical oracle, part 1, both scripted fights.
// Lane-local host fixtures own only checked-in file transport: line
// selection by ordinal (one fixture per fight, mirroring the day24 lane's
// per-part input fixtures), exact spell-name spelling validation, decimal
// conversion, stat cells as value + 1000, raw spell-token byte cells, -1
// token-start framing, -2 line-end framing, loud malformed-input failure.
// Aburo source owns spell recognition (first-byte modular-hash decode of
// raw streamed bytes), script packing, positional stat formation, the
// complete turn-machine, outcome latching, and output ordering. print-int
// owns only decimal host-visible output.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_221 input.k replays the two SCRIPTED statement fights with player
// hp 10 and mana 250 fixed by the statement: fight 1 is boss 13hp/8dmg
// with script poison,magic-missile pinned win hp=2 mana=24; fight 2 is
// boss 14hp/8dmg with script recharge,shield,drain,poison,magic-missile
// pinned win hp=1 mana=114. Lane inputs are the two lines of the
// byte-identical reference copy input/day22-part1.txt (sha256
// 3dc34a7fcddcdf79e2a69c4c5de1c21c12246c96761b225ce5c4b7ae455ef31c),
// one line per per-fight fixture file. Turn rules verified this session
// against the reference header narration and an independent Python
// simulation: both pinned outcomes reproduce exactly (fight 1 win in 2
// rounds, fight 2 win in 5 rounds).
//
// Capacity measurement for this exact contract: one fight per program.
// The scan accumulators double as the fight state — the corpus is one
// line per fixture, so no copy layer exists. The rounds loop is a
// seven-phase state machine (shared effect-tick arm for both turn-start
// ticks, decode, cast application, two win-check junctions, attack) in
// fully unrolled branchless arithmetic; 120 fuel iterations cover 17
// rounds against a maximum measured fight length of 5. No boss stat,
// spell script, outcome hit points, mana remainder, or win/loss verdict
// is host-hardcoded; player hp 10 and mana 250 are statement rules
// constants written by the line-end initialisation arm.
//
// Expected host-visible stdout contains exactly six puzzle output lines:
// fight 1 outcome 1 (win), hp 2, mana 24; fight 2 outcome 1 (win), hp 1,
// mana 114 — each emitted by print-int. PASS lines avoid those decimal
// substrings.
//~ run
//~ expect: 24
//~ expect: 114
//~ expect: PASS L29-001 native-wizard-scripted-fight-one complete-no-failure
//~ expect: PASS L29-002 native-wizard-scripted-fight-two complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    cap: {{ ENTRY }}
}

import aburo/driver
import aburo/lowering
import cap/wizard_rows_fight1
import cap/wizard_rows_fight2
import cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day22-l29-fight1") {
    cap.wizard_rows_fight1:wizard-rows-fight1 -> wizard-rows-fight1
    cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day22-l29-fight2") {
    cap.wizard_rows_fight2:wizard-rows-fight2 -> wizard-rows-fight2
    cap.print_int:print-int -> print-int
}

tor day22-fight1-source { } -> string
day22-fight1-source -> "capture(f) {\n    bb: 0\n    cd: 0\n    sc: 0\n    ns: 0\n    over: 0\n    php: 0\n    pm: 0\n    bhp: 0\n    bd: 0\n    pt: 0\n    st: 0\n    rt: 0\n    si: 0\n    phase: 0\n}\n\ncapture(calc) {\n    cd: 0\n    cost: 0\n    dmg: 0\n    heal: 0\n    cast: 0\n    e3: 0\n    e4: 0\n    e5: 0\n    raw: 0\n}\n\nwizard-rows-fight1()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [999 < v] |> captured {\n            f.bb: (f.bb * 4096) + (v - 1000)\n        }\n        | [v + 1 == 0] |> captured {\n            f.cd: 0\n        }\n        | [v + 2 == 0] |> captured {\n            f.php: 10\n            f.pm: 250\n            f.bhp: f.bb / 4096\n            f.bd: f.bb % 4096\n        }\n        | default |> captured {\n            f.sc: f.sc + (((1099515102240 >> (4 * (v % 11))) & 15) * (1 << (3 * f.ns)))\n            f.ns: f.ns + 1\n        }\n    | done\n| done n |> for(0..120)\n    ! each r |> switch()\n        | [f.phase * (f.phase - 3) == 0] |> captured {\n            f.bhp: f.bhp - (3 * (1 - ((f.pt - 1) >> 63)))\n            f.pm: f.pm + ((101 * (1 - ((f.rt - 1) >> 63))) * (((f.over - 1) >> 63) * (1 - ((f.bhp - 1) >> 63))))\n            f.pt: (f.pt - 1) + ((f.pt - 1) >> 63)\n            f.st: (f.st - 1) + ((f.st - 1) >> 63)\n            f.rt: (f.rt - 1) + ((f.rt - 1) >> 63)\n            f.phase: 4 - (3 * ((f.phase - 1) >> 63))\n        } |> captured {\n            f.over: f.over + (((f.over - 1) >> 63) * ((f.bhp - 1) >> 63))\n        } |> captured {\n            calc.raw: f.bd - (7 * (1 - ((f.st - 1) >> 63)))\n        }\n        | [f.phase == 1] |> captured {\n            calc.cd: (f.sc >> (3 * f.si)) & 7\n        } |> captured {\n            calc.cost: (8069124863584768 >> (9 * calc.cd)) & 511\n            calc.dmg: ((10752 >> (5 * calc.cd)) >> 2) & 7\n            calc.heal: (10752 >> (5 * calc.cd)) & 3\n            calc.e3: (139776 >> (3 * calc.cd)) & 7\n        } |> captured {\n            calc.cast: (((f.si - f.ns) >> 63) * ((calc.cost - (f.pm + 1)) >> 63)) * ((1 - ((f.bhp - 1) >> 63)) * ((f.over - 1) >> 63))\n            f.phase: 2\n        }\n        | [f.phase == 2] |> captured {\n            f.pm: f.pm - (calc.cost * calc.cast)\n            f.bhp: f.bhp - (calc.dmg * calc.cast)\n            f.php: f.php + (calc.heal * calc.cast)\n            f.st: f.st + ((6 - f.st) * ((calc.e3 & 1) * calc.cast))\n            f.pt: f.pt + ((6 - f.pt) * (((calc.e3 >> 1) & 1) * calc.cast))\n            f.rt: f.rt + ((5 - f.rt) * (((calc.e3 >> 2) & 1) * calc.cast))\n            f.si: f.si + calc.cast\n            f.over: f.over + ((((f.over - 1) >> 63) * 2) * ((1 - calc.cast) * (1 - ((f.bhp - 1) >> 63))))\n            f.phase: 3\n        }\n        | [f.phase == 4] |> captured {\n            f.php: f.php - ((calc.raw + ((1 - calc.raw) * ((calc.raw - 1) >> 63))) * ((f.over - 1) >> 63))\n        } |> captured {\n            f.over: f.over + ((((f.over - 1) >> 63) * 2) * ((f.php - 1) >> 63))\n            f.phase: 0\n        }\n    | done m |> print-int(value: f.over): p0 |> print-int(value: f.php): p1 |> print-int(value: f.pm)\n| failed z |> print-int(value: z)"

tor day22-fight2-source { } -> string
day22-fight2-source -> "capture(f) {\n    bb: 0\n    cd: 0\n    sc: 0\n    ns: 0\n    over: 0\n    php: 0\n    pm: 0\n    bhp: 0\n    bd: 0\n    pt: 0\n    st: 0\n    rt: 0\n    si: 0\n    phase: 0\n}\n\ncapture(calc) {\n    cd: 0\n    cost: 0\n    dmg: 0\n    heal: 0\n    cast: 0\n    e3: 0\n    e4: 0\n    e5: 0\n    raw: 0\n}\n\nwizard-rows-fight2()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [999 < v] |> captured {\n            f.bb: (f.bb * 4096) + (v - 1000)\n        }\n        | [v + 1 == 0] |> captured {\n            f.cd: 0\n        }\n        | [v + 2 == 0] |> captured {\n            f.php: 10\n            f.pm: 250\n            f.bhp: f.bb / 4096\n            f.bd: f.bb % 4096\n        }\n        | default |> captured {\n            f.sc: f.sc + (((1099515102240 >> (4 * (v % 11))) & 15) * (1 << (3 * f.ns)))\n            f.ns: f.ns + 1\n        }\n    | done\n| done n |> for(0..120)\n    ! each r |> switch()\n        | [f.phase * (f.phase - 3) == 0] |> captured {\n            f.bhp: f.bhp - (3 * (1 - ((f.pt - 1) >> 63)))\n            f.pm: f.pm + ((101 * (1 - ((f.rt - 1) >> 63))) * (((f.over - 1) >> 63) * (1 - ((f.bhp - 1) >> 63))))\n            f.pt: (f.pt - 1) + ((f.pt - 1) >> 63)\n            f.st: (f.st - 1) + ((f.st - 1) >> 63)\n            f.rt: (f.rt - 1) + ((f.rt - 1) >> 63)\n            f.phase: 4 - (3 * ((f.phase - 1) >> 63))\n        } |> captured {\n            f.over: f.over + (((f.over - 1) >> 63) * ((f.bhp - 1) >> 63))\n        } |> captured {\n            calc.raw: f.bd - (7 * (1 - ((f.st - 1) >> 63)))\n        }\n        | [f.phase == 1] |> captured {\n            calc.cd: (f.sc >> (3 * f.si)) & 7\n        } |> captured {\n            calc.cost: (8069124863584768 >> (9 * calc.cd)) & 511\n            calc.dmg: ((10752 >> (5 * calc.cd)) >> 2) & 7\n            calc.heal: (10752 >> (5 * calc.cd)) & 3\n            calc.e3: (139776 >> (3 * calc.cd)) & 7\n        } |> captured {\n            calc.cast: (((f.si - f.ns) >> 63) * ((calc.cost - (f.pm + 1)) >> 63)) * ((1 - ((f.bhp - 1) >> 63)) * ((f.over - 1) >> 63))\n            f.phase: 2\n        }\n        | [f.phase == 2] |> captured {\n            f.pm: f.pm - (calc.cost * calc.cast)\n            f.bhp: f.bhp - (calc.dmg * calc.cast)\n            f.php: f.php + (calc.heal * calc.cast)\n            f.st: f.st + ((6 - f.st) * ((calc.e3 & 1) * calc.cast))\n            f.pt: f.pt + ((6 - f.pt) * (((calc.e3 >> 1) & 1) * calc.cast))\n            f.rt: f.rt + ((5 - f.rt) * (((calc.e3 >> 2) & 1) * calc.cast))\n            f.si: f.si + calc.cast\n            f.over: f.over + ((((f.over - 1) >> 63) * 2) * ((1 - calc.cast) * (1 - ((f.bhp - 1) >> 63))))\n            f.phase: 3\n        }\n        | [f.phase == 4] |> captured {\n            f.php: f.php - ((calc.raw + ((1 - calc.raw) * ((calc.raw - 1) >> 63))) * ((f.over - 1) >> 63))\n        } |> captured {\n            f.over: f.over + ((((f.over - 1) >> 63) * 2) * ((f.php - 1) >> 63))\n            f.phase: 0\n        }\n    | done m |> print-int(value: f.over): p0 |> print-int(value: f.php): p1 |> print-int(value: f.pm)\n| failed z |> print-int(value: z)"

day22-fight1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day22-l29-fight1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.receiptplainints[1] == 1 and r.receiptplainints[2] == 2 and r.receiptplainints[3] == 24)
    | then |> std/io:print.ln("PASS L29-001 native-wizard-scripted-fight-one complete-no-failure")
    | else |> std/io:print.ln("RED L29-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} ln={{ l.nodecount:d }} cw={{ l.writecount:d }} ins={{ l.insertcount:d }} sw={{ l.storewritecount:d }} fc={{ l.forcount:d }} r1={{ r.receiptplainints[1]:d }} r2={{ r.receiptplainints[2]:d }} r3={{ r.receiptplainints[3]:d }}")

day22-fight2-source(): src2
|> aburo/lowering:lower(source: src2, mode: 0): l2
|> aburo/driver:run(source: src2, scope: "aoc-day22-l29-fight2"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0 and r2.receiptplainints[1] == 1 and r2.receiptplainints[2] == 1 and r2.receiptplainints[3] == 114)
    | then |> std/io:print.ln("PASS L29-002 native-wizard-scripted-fight-two complete-no-failure")
    | else |> std/io:print.ln("RED L29-002 driver complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evaln0={{ r2.evalfailurenodes[0]:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} drivern0={{ r2.driverfailurenodes[0]:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }} exprs={{ l2.exprcount:d }} refs={{ l2.refusalcount:d }} arms={{ l2.armcount:d }} ln={{ l2.nodecount:d }} cw={{ l2.writecount:d }} ins={{ l2.insertcount:d }} sw={{ l2.storewritecount:d }} fc={{ l2.forcount:d }} r1={{ r2.receiptplainints[1]:d }} r2={{ r2.receiptplainints[2]:d }} r3={{ r2.receiptplainints[3]:d }}")
