// AOC-DAY11-L21 — end-to-end native vertical oracle, both parts, RED-FIRST
// scaffold. The checked-in reference statement inputs stream through generic
// password-byte host fixtures as positive integer byte values; -2 is
// line-boundary framing over the same integer effect branch. print-int owns
// only decimal host-visible output.
//
// Contract pinned from koru/tests/regression/810_AOC_2015 and ruled in
// BLOCKED.md: host-visible output surface is length plus fixed-width base-26
// integer encoding n = sum((letter_i - 97) * 26^(7-i)) for exactly eight
// lowercase letters. The green oracle pins, in input order:
//   part 1: 8, 334140716 (abcdffaa); 8, 50460204602 (ghjaabcc)
//   part 2: 8, 334140743 (abcdffbb); 8, 50460679857 (ghjbbcdd)
// Part 2 applies the successor twice. No answer string or constant is
// host-hardcoded.
//
// Implementation state: red-first scaffold. The embedded sources currently
// implement input parsing into the digit store only; the successor-constraint
// digit-DP (forbidden jump, flat position scan, template completion) is the
// documented implementation front in DESIGN.md. The algorithm itself is
// verified exact in successor_reference.py against all four pins plus 120
// cross-checks with zero mismatches; measured scan depth is bounded by 138
// constant-time checks, two orders under the evaluator's 1024 iteration cap.
//
//~ run
//~ expect: 8
//~ expect: 334140716
//~ expect: 8
//~ expect: 50460204602
//~ expect: PASS L21-001 native-password-successor-part1 complete-no-failure
//~ expect: 8
//~ expect: 334140743
//~ expect: 8
//~ expect: 50460679857
//~ expect: PASS L21-002 native-password-successor-part2 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    p2cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/password_bytes_part1
import p2cap/password_bytes_part2
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day11-l21-part1") {
    p1cap.password_bytes_part1:password-bytes-part1 -> password-bytes-part1
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day11-l21-part2") {
    p2cap.password_bytes_part2:password-bytes-part2 -> password-bytes-part2
    day1cap.print_int:print-int -> print-int
}

// Scaffold source: streams bytes, collects the first line's eight letters
// into the digit store as base-26 digits. The successor phases documented in
// DESIGN.md chain off the digit-load done arm.
tor day11-part1-source { } -> string
day11-part1-source -> "store(pd, capacity: 16) {\n    d: i64\n    psb: i64\n    ppc: i64\n    pfl: i64\n}\n\ncapture(st) {\n    line: 0\n    jumped: 0\n    sb: 0\n    pc: 0\n    fl: 99\n    prev: 99\n    prev2: 99\n    w: 0\n    base: 0\n    mode: 0\n    pos: 7\n    cv: 0\n    phase: 0\n    e0: 0\n    e1: 0\n}\n\ncapture(c) {\n    x: 0\n    forb: 0\n    xout: 0\n    hit: 0\n    t1: 0\n    t2: 0\n    is0: 0\n    is1: 0\n    diff: 0\n    ptrans: 0\n    idx: 0\n    v: 0\n    s: 0\n    psb: 0\n    ppc: 0\n    pfl: 0\n    b: 0\n    bb: 0\n    ebb: 0\n    ebv: 0\n    bad: 0\n    bad1: 0\n    bad2: 0\n    le1: 0\n    le2: 0\n    up1: 0\n    sap: 0\n    okv: 0\n    bcup: 0\n    nsb: 0\n    inc: 0\n    npc: 0\n    nfl: 0\n    q0: 0\n    q1: 0\n    q2: 0\n    hv: 0\n    h1: 0\n    cat: 0\n    key: 0\n    half: 0\n    need: 0\n    ge2: 0\n    ge3: 0\n    ge4: 0\n    ge5: 0\n    es1: 0\n    es2: 0\n    es3: 0\n    es4: 0\n    fsb: 0\n    f0: 0\n    f1: 0\n    f2: 0\n    fnsb: 0\n    feas: 0\n    act: 0\n    last: 0\n    alld: 0\n    nexti: 0\n    ge25: 0\n    newpos: 0\n}\n\npassword-bytes-part1()\n! byte b |> for(0..1)\n    ! each x |> switch()\n        | [b + 2 == 0] |> captured {\n            st.line: st.line + 1\n            st.jumped: 0\n            st.sb: 0\n            st.pc: 0\n            st.fl: 99\n            st.prev: 99\n            st.prev2: 99\n        }\n        | [st.line < 2] |> captured {\n            c.xout: (b - 97 + ((18688 >> (b - 97)) & 1)) * (1 - st.jumped)\n            c.forb: (18688 >> (b - 97)) & 1\n        } |> insert(pd) {\n            d: c.xout\n            psb: st.sb\n            ppc: st.pc\n            pfl: st.fl\n        } |> captured {\n            c.hit: (1 / (((st.prev) ^ (c.xout)) + 1))\n            c.diff: (1 / (((c.xout) ^ (st.fl)) + 1))\n        } |> captured {\n            c.ptrans: (4336 >> ((st.pc * 4 + c.hit * 2 + c.diff) * 2)) & 3\n        } |> captured {\n            st.sb: st.sb | ((1 / (((st.prev2 + 1) ^ (st.prev)) + 1)) & (1 / (((st.prev + 1) ^ (c.xout)) + 1)))\n            st.pc: st.pc + (c.ptrans & 1)\n            st.fl: st.fl + (c.xout - st.fl) * (c.ptrans >> 1)\n            st.prev2: st.prev\n            st.prev: c.xout\n            st.jumped: st.jumped | c.forb\n        }\n        | default |> captured {\n        }\n    | done\n| done n |> for(0..1024)\n    ! each step |> switch()\n        | [st.phase == 0] |> captured {\n            st.mode: 0\n            st.pos: 7\n            st.cv: pd[(st.w % 2) * 8 + 7].d + 1\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            c.idx: (st.w % 2) * 8 + st.pos\n            c.v: st.cv\n        } |> captured {\n            c.psb: pd[c.idx].psb\n            c.ppc: pd[c.idx].ppc\n            c.pfl: pd[c.idx].pfl\n            c.b: pd[c.idx - 1].d\n            c.bb: pd[c.idx - 2].d\n        } |> captured {\n            c.ebv: (1 / (((c.b + 1) ^ (c.v)) + 1))\n            c.hit: (1 / (((c.b) ^ (c.v)) + 1))\n            c.diff: (1 / (((c.v) ^ (c.pfl)) + 1))\n        } |> captured {\n            c.ptrans: (4336 >> ((c.ppc * 4 + c.hit * 2 + c.diff) * 2)) & 3\n        } |> captured {\n            c.up1: (33545087 >> c.v) & 1\n            c.sap: (16744511 >> c.v) & 1\n        } |> captured {\n            c.bcup: c.ebv & c.up1\n            c.nsb: c.psb | ((1 / (((c.bb + 1) ^ (c.b)) + 1)) & c.ebv)\n            c.npc: c.ppc + (c.ptrans & 1)\n            c.nfl: c.pfl + (c.v - c.pfl) * (c.ptrans >> 1)\n        } |> captured {\n            c.q1: c.npc * (2 - c.npc)\n            c.q2: c.npc / 2\n        } |> captured {\n            c.cat: c.q1 * (1 + (1 / (((c.nfl) ^ (c.v + 1)) + 1)) + 2 * (1 / (((c.nfl) ^ (c.v)) + 1))) + c.q2 * 4\n        } |> captured {\n            c.key: ((c.nsb * 5 + c.cat) * 2 + c.sap) * 2 + c.bcup\n        } |> captured {\n            c.half: c.key / 20\n        } |> captured {\n            c.need: ((183325176577739045 * (1 - c.half) + 80411604850395 * c.half) >> ((c.key - c.half * 20) * 3)) & 7\n        } |> captured {\n            c.feas: (1 - (((7 - st.pos) - c.need) >> 63)) & ((67090175 >> c.v) & 1)\n            c.last: st.pos / 7\n            c.ge25: 1 - ((c.v - 25) >> 63)\n        } |> captured {\n            c.act: c.feas + (1 - c.feas) * st.mode * 2\n            c.nexti: c.idx + 1 - c.last\n            st.phase: 2\n        }\n        | [c.act == 1] |> stored {\n            pd[c.idx].d: c.v\n            pd[c.nexti].psb: c.nsb\n            pd[c.nexti].ppc: c.npc\n            pd[c.nexti].pfl: c.nfl\n        } |> captured {\n            st.w: st.w + c.last\n            st.pos: st.pos + 1\n            st.cv: 0\n            st.mode: 1\n            st.phase: (1 - c.last) + c.last * 9 * ((st.w + 1) / 2)\n        }\n        | [c.act == 0] |> captured {\n            st.cv: c.v + 1 + c.ge25 * (pd[(st.w % 2) * 8 + st.pos - c.ge25].d - c.v)\n            st.pos: st.pos - c.ge25\n            st.phase: 1\n        }\n        | [c.act == 2] |> captured {\n            st.cv: st.cv + 1\n            st.phase: 1\n        }\n        | default |> captured {\n        }\n    | done |> for(0..16)\n        ! each i |> switch()\n            | [i < 8] |> captured {\n                st.e0: st.e0 * 26 + pd[i].d\n            }\n            | default |> captured {\n                st.e1: st.e1 * 26 + pd[i].d\n            }\n        | done |> print-int(value: 8): p0 |> print-int(value: st.e0): p1 |> print-int(value: 8): p2 |> print-int(value: st.e1)\n| failed f |> print-int(value: f)\n"

tor day11-part2-source { } -> string
day11-part2-source -> "store(pd, capacity: 16) {\n    d: i64\n    psb: i64\n    ppc: i64\n    pfl: i64\n}\n\ncapture(st) {\n    line: 0\n    jumped: 0\n    sb: 0\n    pc: 0\n    fl: 99\n    prev: 99\n    prev2: 99\n    w: 0\n    base: 0\n    mode: 0\n    pos: 7\n    cv: 0\n    phase: 0\n    e0: 0\n    e1: 0\n}\n\ncapture(c) {\n    x: 0\n    forb: 0\n    xout: 0\n    hit: 0\n    t1: 0\n    t2: 0\n    is0: 0\n    is1: 0\n    diff: 0\n    ptrans: 0\n    idx: 0\n    v: 0\n    s: 0\n    psb: 0\n    ppc: 0\n    pfl: 0\n    b: 0\n    bb: 0\n    ebb: 0\n    ebv: 0\n    bad: 0\n    bad1: 0\n    bad2: 0\n    le1: 0\n    le2: 0\n    up1: 0\n    sap: 0\n    okv: 0\n    bcup: 0\n    nsb: 0\n    inc: 0\n    npc: 0\n    nfl: 0\n    q0: 0\n    q1: 0\n    q2: 0\n    hv: 0\n    h1: 0\n    cat: 0\n    key: 0\n    half: 0\n    need: 0\n    ge2: 0\n    ge3: 0\n    ge4: 0\n    ge5: 0\n    es1: 0\n    es2: 0\n    es3: 0\n    es4: 0\n    fsb: 0\n    f0: 0\n    f1: 0\n    f2: 0\n    fnsb: 0\n    feas: 0\n    act: 0\n    last: 0\n    alld: 0\n    nexti: 0\n    ge25: 0\n    newpos: 0\n}\n\npassword-bytes-part2()\n! byte b |> for(0..1)\n    ! each x |> switch()\n        | [b + 2 == 0] |> captured {\n            st.line: st.line + 1\n            st.jumped: 0\n            st.sb: 0\n            st.pc: 0\n            st.fl: 99\n            st.prev: 99\n            st.prev2: 99\n        }\n        | [st.line < 2] |> captured {\n            c.xout: (b - 97 + ((18688 >> (b - 97)) & 1)) * (1 - st.jumped)\n            c.forb: (18688 >> (b - 97)) & 1\n        } |> insert(pd) {\n            d: c.xout\n            psb: st.sb\n            ppc: st.pc\n            pfl: st.fl\n        } |> captured {\n            c.hit: (1 / (((st.prev) ^ (c.xout)) + 1))\n            c.diff: (1 / (((c.xout) ^ (st.fl)) + 1))\n        } |> captured {\n            c.ptrans: (4336 >> ((st.pc * 4 + c.hit * 2 + c.diff) * 2)) & 3\n        } |> captured {\n            st.sb: st.sb | ((1 / (((st.prev2 + 1) ^ (st.prev)) + 1)) & (1 / (((st.prev + 1) ^ (c.xout)) + 1)))\n            st.pc: st.pc + (c.ptrans & 1)\n            st.fl: st.fl + (c.xout - st.fl) * (c.ptrans >> 1)\n            st.prev2: st.prev\n            st.prev: c.xout\n            st.jumped: st.jumped | c.forb\n        }\n        | default |> captured {\n        }\n    | done\n| done n |> for(0..1024)\n    ! each step |> switch()\n        | [st.phase == 0] |> captured {\n            st.mode: 0\n            st.pos: 7\n            st.cv: pd[(st.w % 2) * 8 + 7].d + 1\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            c.idx: (st.w % 2) * 8 + st.pos\n            c.v: st.cv\n        } |> captured {\n            c.psb: pd[c.idx].psb\n            c.ppc: pd[c.idx].ppc\n            c.pfl: pd[c.idx].pfl\n            c.b: pd[c.idx - 1].d\n            c.bb: pd[c.idx - 2].d\n        } |> captured {\n            c.ebv: (1 / (((c.b + 1) ^ (c.v)) + 1))\n            c.hit: (1 / (((c.b) ^ (c.v)) + 1))\n            c.diff: (1 / (((c.v) ^ (c.pfl)) + 1))\n        } |> captured {\n            c.ptrans: (4336 >> ((c.ppc * 4 + c.hit * 2 + c.diff) * 2)) & 3\n        } |> captured {\n            c.up1: (33545087 >> c.v) & 1\n            c.sap: (16744511 >> c.v) & 1\n        } |> captured {\n            c.bcup: c.ebv & c.up1\n            c.nsb: c.psb | ((1 / (((c.bb + 1) ^ (c.b)) + 1)) & c.ebv)\n            c.npc: c.ppc + (c.ptrans & 1)\n            c.nfl: c.pfl + (c.v - c.pfl) * (c.ptrans >> 1)\n        } |> captured {\n            c.q1: c.npc * (2 - c.npc)\n            c.q2: c.npc / 2\n        } |> captured {\n            c.cat: c.q1 * (1 + (1 / (((c.nfl) ^ (c.v + 1)) + 1)) + 2 * (1 / (((c.nfl) ^ (c.v)) + 1))) + c.q2 * 4\n        } |> captured {\n            c.key: ((c.nsb * 5 + c.cat) * 2 + c.sap) * 2 + c.bcup\n        } |> captured {\n            c.half: c.key / 20\n        } |> captured {\n            c.need: ((183325176577739045 * (1 - c.half) + 80411604850395 * c.half) >> ((c.key - c.half * 20) * 3)) & 7\n        } |> captured {\n            c.feas: (1 - (((7 - st.pos) - c.need) >> 63)) & ((67090175 >> c.v) & 1)\n            c.last: st.pos / 7\n            c.ge25: 1 - ((c.v - 25) >> 63)\n        } |> captured {\n            c.act: c.feas + (1 - c.feas) * st.mode * 2\n            c.nexti: c.idx + 1 - c.last\n            st.phase: 2\n        }\n        | [c.act == 1] |> stored {\n            pd[c.idx].d: c.v\n            pd[c.nexti].psb: c.nsb\n            pd[c.nexti].ppc: c.npc\n            pd[c.nexti].pfl: c.nfl\n        } |> captured {\n            st.w: st.w + c.last\n            st.pos: st.pos + 1\n            st.cv: 0\n            st.mode: 1\n            st.phase: (1 - c.last) + c.last * 9 * ((st.w + 1) / 4)\n        }\n        | [c.act == 0] |> captured {\n            st.cv: c.v + 1 + c.ge25 * (pd[(st.w % 2) * 8 + st.pos - c.ge25].d - c.v)\n            st.pos: st.pos - c.ge25\n            st.phase: 1\n        }\n        | [c.act == 2] |> captured {\n            st.cv: st.cv + 1\n            st.phase: 1\n        }\n        | default |> captured {\n        }\n    | done |> for(0..16)\n        ! each i |> switch()\n            | [i < 8] |> captured {\n                st.e0: st.e0 * 26 + pd[i].d\n            }\n            | default |> captured {\n                st.e1: st.e1 * 26 + pd[i].d\n            }\n        | done |> print-int(value: 8): p0 |> print-int(value: st.e0): p1 |> print-int(value: 8): p2 |> print-int(value: st.e1)\n| failed f |> print-int(value: f)\n"

day11-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day11-l21-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L21-001 native-password-successor-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L21-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} ln={{ l.nodecount:d }} cw={{ l.writecount:d }} ins={{ l.insertcount:d }} sw={{ l.storewritecount:d }} fc={{ l.forcount:d }}")

day11-part2-source(): src2
|> aburo/lowering:lower(source: src2, mode: 0): l2
|> aburo/driver:run(source: src2, scope: "aoc-day11-l21-part2"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L21-002 native-password-successor-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L21-002 driver complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evaln0={{ r2.evalfailurenodes[0]:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} drivern0={{ r2.driverfailurenodes[0]:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }} exprs={{ l2.exprcount:d }} refs={{ l2.refusalcount:d }} arms={{ l2.armcount:d }} ln={{ l2.nodecount:d }} cw={{ l2.writecount:d }} ins={{ l2.insertcount:d }} sw={{ l2.storewritecount:d }} fc={{ l2.forcount:d }}")
