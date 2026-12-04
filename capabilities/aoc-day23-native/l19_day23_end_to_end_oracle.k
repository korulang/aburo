// AOC-DAY23-L19 — end-to-end native vertical oracle, both parts. The
// checked-in Koru regression instruction corpora stream through lane-local
// host fixtures as packed tagged integers. The fixtures own only file reading,
// line framing, mnemonic/register interning, signed decimal offset decoding,
// and loud malformed-input failure. Aburo source owns program-row decoding,
// insertion order, direct-indexed program-row fetch, the flat bounded dispatch
// state machine, register arithmetic, jump arithmetic, termination detection,
// and step accounting.
// print-ab/print-int own only host-visible decimal output.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_231 input.txt is the four-statement sample inc a; jio a,+2; tpl a;
// inc a, and actual.txt pins `a=2 b=0` verbatim. 810_232 input.txt is the
// 47-line sample corpus and actual.txt pins 160. These are statement corpora,
// not personalized puzzle inputs. Reference input.k encodes hlf/tpl/inc/jmp/
// jie/jio as opcodes 0..5 and a/b as registers 0/1; part 1 starts a=0 and
// part 2 starts a=1. Measured oracle-independent simulation of the pinned
// corpora terminates in 3 instructions for part 1 and 935 for part 2, so the
// deliberately coarse bound is 1000 machine steps. Each bounded iteration is one
// direct-indexed fetch/dispatch quantum, so part 2 uses at most 1000 iterations
// for 935 measured steps. Only the first capture seed field is executable in
// the measured evaluator slice; boot is therefore the first field and the
// machine explicitly initializes the remaining control/register fields in its
// first iteration.
//
// Expected host-visible stdout contains exactly the two pinned answer lines,
// emitted by the output fixtures. PASS lines avoid those decimal payloads.
//~ run
//~ expect: a=2 b=0
//~ expect: PASS L19-001 native-instructions-turing-lock-part1 complete-no-failure
//~ expect: 160
//~ expect: PASS L19-002 native-instructions-turing-lock-part2 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    lane: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import lane/instructions_part1
import lane/instructions_part2
import lane/print_ab
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day23-l19-part1") {
    lane.instructions_part1:program-instructions-part1 -> program-instructions-part1
    lane.print_ab:print-ab -> print-ab
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day23-l19-part2") {
    lane.instructions_part2:program-instructions-part2 -> program-instructions-part2
    day1cap.print_int:print-int -> print-int
}

tor day23-part1-source { } -> string
day23-part1-source -> "store(prog, capacity: 64) {\n    pc: i64\n    op: i64\n    reg: i64\n    off: i64\n}\n\ncapture(st) {\n    boot: 1\n    pc: 0\n    a: 0\n    b: 0\n    active: 0\n    steps: 0\n    valid: 0\n}\n\ncapture(cur) {\n    op: 0\n    reg: 0\n    off: 0\n    rv: 0\n    even: 0\n    one: 0\n}\n\ncapture(d) {\n    eq0: 0\n    eq1: 0\n    eq2: 0\n    eq3: 0\n    eq4: 0\n    eq5: 0\n    arith: 0\n    jump: 0\n    newrv: 0\n}\n\nprogram-instructions-part1()\n! instr packed |> insert(prog) {\n    pc: prog.count\n    op: packed >> 16\n    reg: (packed >> 15) & 1\n    off: (packed & 32767) - 256\n}\n| done n |> for(0..1000)\n    ! each k |> switch()\n        | [st.boot == 1] |> captured {\n            st.boot: 0\n            st.a: 0\n            st.active: 1\n            st.valid: 1\n        }\n        | [st.active * (1 - st.valid) == 1] |> captured {\n            st.active: 0\n        }\n        | [st.active * st.valid == 1] |> captured {\n            cur.op: prog[st.pc].op\n            cur.reg: prog[st.pc].reg\n            cur.off: prog[st.pc].off\n            cur.rv: st.a * (1 - prog[st.pc].reg) + st.b * prog[st.pc].reg\n        } |> captured {\n            cur.even: 1 - (cur.rv % 2)\n            cur.one: 1 / ((cur.rv - 1) * (cur.rv - 1) + 1)\n            d.eq0: 1 / (cur.op * cur.op + 1)\n            d.eq1: 1 / ((cur.op - 1) * (cur.op - 1) + 1)\n            d.eq2: 1 / ((cur.op - 2) * (cur.op - 2) + 1)\n            d.eq3: 1 / ((cur.op - 3) * (cur.op - 3) + 1)\n            d.eq4: 1 / ((cur.op - 4) * (cur.op - 4) + 1)\n            d.eq5: 1 / ((cur.op - 5) * (cur.op - 5) + 1)\n        } |> captured {\n            d.arith: d.eq0 + d.eq1 + d.eq2\n            d.jump: d.eq3 + (d.eq4 * cur.even) + (d.eq5 * cur.one)\n            d.newrv: (cur.rv / 2) * d.eq0 + (cur.rv * 3) * d.eq1 + (cur.rv + 1) * d.eq2 + cur.rv * (1 - d.eq0 - d.eq1 - d.eq2)\n        } |> captured {\n            st.a: d.newrv * (1 - cur.reg) * d.arith + st.a * (1 - ((1 - cur.reg) * d.arith))\n            st.b: d.newrv * cur.reg * d.arith + st.b * (1 - (cur.reg * d.arith))\n            st.pc: st.pc + (cur.off * d.jump) + (1 - d.jump)\n            st.steps: st.steps + 1\n        } |> captured {\n            st.valid: ((st.pc + 4096) / 4096) * (1 - ((st.pc - prog.count + 4096) / 4096))\n        }\n    | done |> print-ab(a: st.a, b: st.b)\n| failed f |> print-int(value: f)"

tor day23-part2-source { } -> string
day23-part2-source -> "store(prog, capacity: 64) {\n    pc: i64\n    op: i64\n    reg: i64\n    off: i64\n}\n\ncapture(st) {\n    boot: 1\n    pc: 0\n    a: 0\n    b: 0\n    active: 0\n    steps: 0\n    valid: 0\n}\n\ncapture(cur) {\n    op: 0\n    reg: 0\n    off: 0\n    rv: 0\n    even: 0\n    one: 0\n}\n\ncapture(d) {\n    eq0: 0\n    eq1: 0\n    eq2: 0\n    eq3: 0\n    eq4: 0\n    eq5: 0\n    arith: 0\n    jump: 0\n    newrv: 0\n}\n\nprogram-instructions-part2()\n! instr packed |> insert(prog) {\n    pc: prog.count\n    op: packed >> 16\n    reg: (packed >> 15) & 1\n    off: (packed & 32767) - 256\n}\n| done n |> for(0..1000)\n    ! each k |> switch()\n        | [st.boot == 1] |> captured {\n            st.boot: 0\n            st.a: 1\n            st.active: 1\n            st.valid: 1\n        }\n        | [st.active * (1 - st.valid) == 1] |> captured {\n            st.active: 0\n        }\n        | [st.active * st.valid == 1] |> captured {\n            cur.op: prog[st.pc].op\n            cur.reg: prog[st.pc].reg\n            cur.off: prog[st.pc].off\n            cur.rv: st.a * (1 - prog[st.pc].reg) + st.b * prog[st.pc].reg\n        } |> captured {\n            cur.even: 1 - (cur.rv % 2)\n            cur.one: 1 / ((cur.rv - 1) * (cur.rv - 1) + 1)\n            d.eq0: 1 / (cur.op * cur.op + 1)\n            d.eq1: 1 / ((cur.op - 1) * (cur.op - 1) + 1)\n            d.eq2: 1 / ((cur.op - 2) * (cur.op - 2) + 1)\n            d.eq3: 1 / ((cur.op - 3) * (cur.op - 3) + 1)\n            d.eq4: 1 / ((cur.op - 4) * (cur.op - 4) + 1)\n            d.eq5: 1 / ((cur.op - 5) * (cur.op - 5) + 1)\n        } |> captured {\n            d.arith: d.eq0 + d.eq1 + d.eq2\n            d.jump: d.eq3 + (d.eq4 * cur.even) + (d.eq5 * cur.one)\n            d.newrv: (cur.rv / 2) * d.eq0 + (cur.rv * 3) * d.eq1 + (cur.rv + 1) * d.eq2 + cur.rv * (1 - d.eq0 - d.eq1 - d.eq2)\n        } |> captured {\n            st.a: d.newrv * (1 - cur.reg) * d.arith + st.a * (1 - ((1 - cur.reg) * d.arith))\n            st.b: d.newrv * cur.reg * d.arith + st.b * (1 - (cur.reg * d.arith))\n            st.pc: st.pc + (cur.off * d.jump) + (1 - d.jump)\n            st.steps: st.steps + 1\n        } |> captured {\n            st.valid: ((st.pc + 4096) / 4096) * (1 - ((st.pc - prog.count + 4096) / 4096))\n        }\n    | done |> print-int(value: st.b)\n| failed f |> print-int(value: f)"

day23-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day23-l19-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L19-001 native-instructions-turing-lock-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L19-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} ns0={{ l.namestarts[0]:d }} ne0={{ l.nameends[0]:d }} ns1={{ l.namestarts[1]:d }} ne1={{ l.nameends[1]:d }} ns7={{ l.namestarts[7]:d }} ne7={{ l.nameends[7]:d }} na0={{ l.nodearms[0]:d }} na1={{ l.nodearms[1]:d }} na2={{ l.nodearms[2]:d }} na3={{ l.nodearms[3]:d }} vs0={{ l.nodeverbstarts[0]:d }} ve0={{ l.nodeverbends[0]:d }} vs1={{ l.nodeverbstarts[1]:d }} ve1={{ l.nodeverbends[1]:d }}")

day23-part2-source(): src2
|> aburo/lowering:lower(source: src2, mode: 0): l2
|> aburo/driver:run(source: src2, scope: "aoc-day23-l19-part2"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L19-002 native-instructions-turing-lock-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L19-002 driver complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evaln0={{ r2.evalfailurenodes[0]:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} drivern0={{ r2.driverfailurenodes[0]:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }} exprs={{ l2.exprcount:d }} refs={{ l2.refusalcount:d }} arms={{ l2.armcount:d }} ns0={{ l2.namestarts[0]:d }} ne0={{ l2.nameends[0]:d }} ns1={{ l2.namestarts[1]:d }} ne1={{ l2.nameends[1]:d }} ns7={{ l2.namestarts[7]:d }} ne7={{ l2.nameends[7]:d }} na0={{ l2.nodearms[0]:d }} na1={{ l2.nodearms[1]:d }} na2={{ l2.nodearms[2]:d }} na3={{ l2.nodearms[3]:d }} vs0={{ l2.nodeverbstarts[0]:d }} ve0={{ l2.nodeverbends[0]:d }} vs1={{ l2.nodeverbstarts[1]:d }} ve1={{ l2.nodeverbends[1]:d }}")
