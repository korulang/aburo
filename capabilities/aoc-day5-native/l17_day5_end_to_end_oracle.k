// AOC-DAY5-L17 — end-to-end native vertical oracle, both parts. The
// checked-in reference statement corpora stream through generic line-bytes
// host fixtures as positive integer byte values; -2 is line-boundary framing
// over the same integer effect branch. Every vowel, double-letter, forbidden
// substring, repeated-pair, sandwich-letter, line-reset, and count step below
// is Aburo source text. print-int owns only decimal host-visible output.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_051 input.txt is the five statement strings ugknbfddgicrmopn, aaa,
// jchzalrnumimnmhp, haegwjzuvuyypxyu, dvszwmarrgswjxmb and actual.txt pins 2;
// 810_052 input.txt is qjhvhtzxzqqjkmpb, xxyxx, uurcxstgmygtbstg,
// ieodomkazucvgmuy and actual.txt pins 2. These are small per-line sample
// corpora, not the full personalized puzzle input.
//
// Arithmetic evidence encoding: division by a nonzero square-plus-one is the
// pinned i64 equality primitive on bounded byte data (equal => 1, unequal =>
// 0); the bounded positive-offset division shape already pinned by Day 3 is
// the >= primitive. Part 1 therefore keeps vowel/double/bad flags as integer
// arithmetic rather than asking the bitwise lane for operators. Part 2 keeps
// first-seen pair rows in an append-only store keyed by line and pair key;
// the scan watermark upsert shape is the proven CTL shape, and non-overlap is
// start arithmetic before the current pair is inserted.
//
// Expected host-visible stdout contains exactly two puzzle output lines, 2
// then 2, emitted by print-int. PASS lines avoid those decimal substrings.
//~ run
//~ expect: 2
//~ expect: PASS L17-001 native-line-bytes-intern-elves-part1 complete-no-failure
//~ expect: PASS L17-002 native-line-bytes-intern-elves-part2 complete-no-failure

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

std/runtime:register(scope: "aoc-day5-l17-part1") {
    p1cap.line_bytes_part1:line-bytes-part1 -> line-bytes-part1
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day5-l17-part2") {
    p2cap.line_bytes_part2:line-bytes-part2 -> line-bytes-part2
    day1cap.print_int:print-int -> print-int
}

tor day5-part1-source { } -> string
day5-part1-source -> "capture(st) {\n    count: 0\n    vowels: 0\n    double: 0\n    bad: 0\n    prev: 0\n}\n\ncapture(calc) {\n    end: 0\n    byte: 0\n    eb: 0\n    vprod: 0\n    pairkey: 0\n    dbl: 0\n    vowel: 0\n    badab: 0\n    badcd: 0\n    badpq: 0\n    badxy: 0\n    badnow: 0\n    doublenext: 0\n    badnext: 0\n    enough: 0\n    nice: 0\n}\n\nline-bytes-part1()\n! byte b |> for(0..1)\n    ! each x |> switch()\n        | [b == b] |> captured {\n            calc.end: 1 / ((b + 2) * (b + 2) + 1)\n            calc.byte: 1 - 1 / ((b + 2) * (b + 2) + 1)\n        } |> captured {\n            calc.eb: b * calc.byte + 98 * calc.end\n        } |> captured {\n            calc.vprod: (calc.eb - 97) * (calc.eb - 101) * (calc.eb - 105) * (calc.eb - 111) * (calc.eb - 117)\n            calc.pairkey: st.prev * 256 + calc.eb\n            calc.dbl: calc.byte * (1 / ((calc.eb - st.prev) * (calc.eb - st.prev) + 1))\n        } |> captured {\n            calc.vowel: 1 / (calc.vprod * calc.vprod + 1)\n            calc.badab: 1 / ((calc.pairkey - 24930) * (calc.pairkey - 24930) + 1)\n            calc.badcd: 1 / ((calc.pairkey - 25444) * (calc.pairkey - 25444) + 1)\n            calc.badpq: 1 / ((calc.pairkey - 28785) * (calc.pairkey - 28785) + 1)\n            calc.badxy: 1 / ((calc.pairkey - 30841) * (calc.pairkey - 30841) + 1)\n        } |> captured {\n            calc.badnow: calc.badab + calc.badcd + calc.badpq + calc.badxy\n            calc.doublenext: st.double + calc.dbl * (1 - st.double)\n        } |> captured {\n            calc.badnext: st.bad + calc.byte * calc.badnow * (1 - st.bad)\n            calc.enough: (st.vowels + calc.vowel * calc.byte - 3 + 4096) / 4096\n        } |> captured {\n            calc.nice: calc.enough * calc.doublenext * (1 - calc.badnext)\n        }\n    | done |> switch()\n        | default |> captured {\n            st.count: st.count + calc.nice * calc.end\n            st.vowels: (st.vowels + calc.vowel * calc.byte) * calc.byte\n            st.double: calc.doublenext * calc.byte\n            st.bad: calc.badnext * calc.byte\n            st.prev: calc.eb * calc.byte\n        }\n| done n |> print-int(value: st.count)\n| failed f |> print-int(value: f)\n"

tor day5-part2-source { } -> string
day5-part2-source -> "store(pairs, capacity: 128) {\n    line: i64\n    key: i64\n    start: i64\n}\n\ncapture(st) {\n    count: 0\n    line: 0\n    pos: 0\n    prev: 0\n    prev2: 0\n    repeat: 0\n    sand: 0\n}\n\ncapture(scan) {\n    hit: 0\n    prev: 0\n    start: 0\n    lineq: 0\n    keyq: 0\n    match: 0\n}\n\ncapture(calc) {\n    end: 0\n    byte: 0\n}\n\nline-bytes-part2()\n! byte b |> for(0..1)\n    ! each x |> switch()\n        | [b == b] |> captured {\n            calc.end: 1 / ((b + 2) * (b + 2) + 1)\n            calc.byte: 1 - 1 / ((b + 2) * (b + 2) + 1)\n        }\n    | done |> for(0..pairs.count)\n        ! each j |> switch()\n            | [b == b] |> captured {\n                scan.lineq: 1 / ((pairs[j].line - st.line) * (pairs[j].line - st.line) + 1)\n                scan.keyq: 1 / ((pairs[j].key - (st.prev * 256 + b)) * (pairs[j].key - (st.prev * 256 + b)) + 1)\n            } |> captured {\n                scan.match: scan.lineq * scan.keyq * calc.byte\n            } |> captured {\n                scan.hit: scan.hit + scan.match\n                scan.start: pairs[j].start * scan.match + scan.start * (1 - scan.match)\n            }\n        | done |> switch()\n            | [calc.byte == 0] |> captured {\n                st.count: st.count + st.repeat * st.sand\n                st.line: st.line + 1\n                st.pos: 0\n                st.prev: 0\n                st.prev2: 0\n                st.repeat: 0\n                st.sand: 0\n            }\n            | [scan.hit > scan.prev] |> captured {\n                scan.prev: scan.hit\n                st.repeat: st.repeat + ((st.pos - scan.start - 3 + 4096) / 4096) * (1 - st.repeat)\n                st.sand: st.sand + (1 / ((b - st.prev2) * (b - st.prev2) + 1)) * (1 - st.sand)\n                st.prev2: st.prev\n                st.prev: b\n                st.pos: st.pos + 1\n            }\n            | [st.pos == 0] |> captured {\n                st.sand: st.sand + (1 / ((b - st.prev2) * (b - st.prev2) + 1)) * (1 - st.sand)\n                st.prev2: st.prev\n                st.prev: b\n                st.pos: st.pos + 1\n            }\n            | default |> insert(pairs) {\n                line: st.line\n                key: st.prev * 256 + b\n                start: st.pos - 1\n            } |> captured {\n                st.sand: st.sand + (1 / ((b - st.prev2) * (b - st.prev2) + 1)) * (1 - st.sand)\n                st.prev2: st.prev\n                st.prev: b\n                st.pos: st.pos + 1\n            }\n| done n |> print-int(value: st.count)\n| failed f |> print-int(value: f)\n"

day5-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day5-l17-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L17-001 native-line-bytes-intern-elves-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L17-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }}")

day5-part2-source(): src2
|> aburo/lowering:lower(source: src2, mode: 0): l2
|> aburo/driver:run(source: src2, scope: "aoc-day5-l17-part2"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L17-002 native-line-bytes-intern-elves-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L17-002 driver complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evaln0={{ r2.evalfailurenodes[0]:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} drivern0={{ r2.driverfailurenodes[0]:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }} exprs={{ l2.exprcount:d }} refs={{ l2.refusalcount:d }} arms={{ l2.armcount:d }}")
