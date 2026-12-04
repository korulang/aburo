// AOC-DAY8-L18 — end-to-end native vertical oracle, both parts. The
// checked-in reference statement corpus streams through generic line-bytes
// host fixtures as positive integer byte values; -2 is line-boundary framing
// over the same integer effect branch. Every string-literal state transition,
// escape decision, hex-digit value, memory count, re-encoding count, and
// arithmetic step below is Aburo source text. print-int owns only decimal
// host-visible output.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_081 input.txt is the four statement literals "", "abc", "aaa\"aaa",
// and "\x27" (raw line lengths 2, 5, 10, 6; code 23, memory 11) and
// actual.txt pins 12; 810_082 uses the byte-identical corpus and actual.txt
// pins 19 (re-encoded 42 minus code 23). These are small per-line sample
// corpora, not the full personalized puzzle input.
//
// Part 1 state evidence: 0 before the opening quote, 1 in-string, 2 after
// backslash, 3 after \x, 4 after the high hex digit, 5 closed. Hex digit
// values are computed in Aburo arithmetic with bounded subtraction/division
// range comparisons; the high digit is previous-byte capture memory and the
// low digit completes the decoded value while memory count increments once.
// Part 2 uses the per-byte re-encoding rule directly: quote and backslash
// cost one extra beyond their code byte, and each line boundary contributes
// the two new surrounding quotes.
//
// Expected host-visible stdout contains exactly two puzzle output lines, 12
// then 19, emitted by print-int. PASS lines avoid those decimal substrings.
//~ run
//~ expect: 12
//~ expect: PASS L18-001 native-line-bytes-matchsticks-part1 complete-no-failure
//~ expect: 19
//~ expect: PASS L18-002 native-line-bytes-matchsticks-part2 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    p2cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/line_bytes_part1
import p2cap/line_bytes_part2
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day8-l18-part1") {
    p1cap.line_bytes_part1:line-bytes-part1 -> line-bytes-part1
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day8-l18-part2") {
    p2cap.line_bytes_part2:line-bytes-part2 -> line-bytes-part2
    day1cap.print_int:print-int -> print-int
}

tor day8-part1-source { } -> string
day8-part1-source -> "capture(st) {\n    diff: 0\n    code: 0\n    mem: 0\n    state: 0\n    hexhigh: 0\n    hexvalue: 0\n}\n\ncapture(calc) {\n    end: 0\n    byte: 0\n    eb: 0\n    quote: 0\n    backslash: 0\n    xchar: 0\n    digit: 0\n    on0: 0\n    on1: 0\n    on2: 0\n    on3: 0\n    on4: 0\n    on5: 0\n    memin: 0\n    nextstate: 0\n}\n\nline-bytes-part1()\n! byte b |> for(0..1)\n    ! each x |> switch()\n        | [b == b] |> captured {\n            calc.end: 1 / ((b + 2) * (b + 2) + 1)\n            calc.byte: 1 - 1 / ((b + 2) * (b + 2) + 1)\n        } |> captured {\n            calc.eb: b * calc.byte + 48 * calc.end\n        } |> captured {\n            calc.quote: 1 / ((calc.eb - 34) * (calc.eb - 34) + 1)\n            calc.backslash: 1 / ((calc.eb - 92) * (calc.eb - 92) + 1)\n            calc.xchar: 1 / ((calc.eb - 120) * (calc.eb - 120) + 1)\n        } |> captured {\n            calc.digit: ((calc.eb - 48 + 4096) / 4096) * (1 - ((calc.eb - 58 + 4096) / 4096)) * (calc.eb - 48) + ((calc.eb - 97 + 4096) / 4096) * (1 - ((calc.eb - 103 + 4096) / 4096)) * (calc.eb - 87) + ((calc.eb - 65 + 4096) / 4096) * (1 - ((calc.eb - 71 + 4096) / 4096)) * (calc.eb - 55)\n            calc.on0: calc.byte * (1 / (st.state * st.state + 1))\n            calc.on1: calc.byte * (1 / ((st.state - 1) * (st.state - 1) + 1))\n            calc.on2: calc.byte * (1 / ((st.state - 2) * (st.state - 2) + 1))\n            calc.on3: calc.byte * (1 / ((st.state - 3) * (st.state - 3) + 1))\n            calc.on4: calc.byte * (1 / ((st.state - 4) * (st.state - 4) + 1))\n            calc.on5: calc.byte * (1 / ((st.state - 5) * (st.state - 5) + 1))\n        } |> captured {\n            calc.memin: calc.on1 * (1 - calc.backslash) * (1 - calc.quote) + calc.on2 * (1 - calc.xchar) + calc.on4\n            calc.nextstate: calc.on0 * calc.quote + calc.on1 * (calc.backslash * 2 + calc.quote * 5 + (1 - calc.backslash) * (1 - calc.quote)) + calc.on2 * (calc.xchar * 3 + (1 - calc.xchar)) + calc.on3 * 4 + calc.on4 + calc.on5 * 5\n        }\n    | done |> switch()\n        | default |> captured {\n            st.diff: st.diff + calc.byte - calc.memin\n            st.code: st.code + calc.byte\n            st.mem: st.mem + calc.memin\n            st.state: calc.nextstate\n            st.hexhigh: calc.digit * calc.on3 + st.hexhigh * (1 - calc.on3)\n            st.hexvalue: (st.hexhigh * 16 + calc.digit) * calc.on4 + st.hexvalue * (1 - calc.on4)\n        }\n| done n |> print-int(value: st.diff)\n| failed f |> print-int(value: f)\n"

tor day8-part2-source { } -> string
day8-part2-source -> "capture(st) {\n    diff: 0\n    lines: 0\n}\n\ncapture(calc) {\n    end: 0\n    byte: 0\n    eb: 0\n    quote: 0\n    backslash: 0\n}\n\nline-bytes-part2()\n! byte b |> for(0..1)\n    ! each x |> switch()\n        | [b == b] |> captured {\n            calc.end: 1 / ((b + 2) * (b + 2) + 1)\n            calc.byte: 1 - 1 / ((b + 2) * (b + 2) + 1)\n        } |> captured {\n            calc.eb: b * calc.byte + 48 * calc.end\n        } |> captured {\n            calc.quote: 1 / ((calc.eb - 34) * (calc.eb - 34) + 1)\n            calc.backslash: 1 / ((calc.eb - 92) * (calc.eb - 92) + 1)\n        }\n    | done |> switch()\n        | default |> captured {\n            st.diff: st.diff + calc.byte * (calc.quote + calc.backslash) + calc.end * 2\n            st.lines: st.lines + calc.end\n        }\n| done n |> print-int(value: st.diff)\n| failed f |> print-int(value: f)\n"

day8-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day8-l18-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L18-001 native-line-bytes-matchsticks-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L18-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }}")

day8-part2-source(): src2
|> aburo/lowering:lower(source: src2, mode: 0): l2
|> aburo/driver:run(source: src2, scope: "aoc-day8-l18-part2"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L18-002 native-line-bytes-matchsticks-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L18-002 driver complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evaln0={{ r2.evalfailurenodes[0]:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} drivern0={{ r2.driverfailurenodes[0]:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }} exprs={{ l2.exprcount:d }} refs={{ l2.refusalcount:d }} arms={{ l2.armcount:d }}")
