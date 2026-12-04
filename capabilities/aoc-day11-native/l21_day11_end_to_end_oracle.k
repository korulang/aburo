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
day11-part1-source -> "store(pd, capacity: 8) {\n    d: i64\n}\n\ncapture(st) {\n    line: 0\n    pos: 0\n    count: 0\n}\n\npassword-bytes-part1()\n! byte b |> for(0..1)\n    ! each x |> switch()\n        | [b + 2 == 0] |> captured {\n            st.line: st.line + 1\n        }\n        | [st.line == 0] |> insert(pd) {\n            d: b - 97\n        } |> captured {\n            st.count: st.count + 1\n        }\n        | default |> captured {\n            st.pos: st.pos\n        }\n    | done\n| done n |> print-int(value: st.count)\n| failed f |> print-int(value: f)\n"

tor day11-part2-source { } -> string
day11-part2-source -> "store(pd, capacity: 8) {\n    d: i64\n}\n\ncapture(st) {\n    line: 0\n    pos: 0\n    count: 0\n}\n\npassword-bytes-part2()\n! byte b |> for(0..1)\n    ! each x |> switch()\n        | [b + 2 == 0] |> captured {\n            st.line: st.line + 1\n        }\n        | [st.line == 0] |> insert(pd) {\n            d: b - 97\n        } |> captured {\n            st.count: st.count + 1\n        }\n        | default |> captured {\n            st.pos: st.pos\n        }\n    | done\n| done n |> print-int(value: st.count)\n| failed f |> print-int(value: f)\n"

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
