// AOC-DAY10-L19 — end-to-end native vertical oracle, both parts. The
// checked-in reference statement input streams through generic line-digit
// host fixtures as positive integer byte values; -2 is line-boundary framing
// over the same integer effect branch. Every digit classification, run-length
// decision, sequence-cell append, decimal packing, iteration count, and length
// arithmetic step below is Aburo source text. print-int owns only decimal
// host-visible output.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_101 input.txt is exactly "1\n" and the reference iterates five rounds,
// with actual.txt pinning 312211 then length 6; 810_102 uses the byte-identical
// input and iterates six rounds, with actual.txt pinning 13112221 then length
// 8. These are the statement-scale oracles, not the personalized 40/50-round
// puzzle inputs.
//
// Capacity measurement for this exact contract: the in-place append tape keeps
// every generation because the store surface has insertion but no removal.
// Round lengths are 1, 2, 2, 4, 6, 6, and 8, so part one needs 21 tape cells
// including the initial digit and part two needs 29. The 64-cell store is an
// honest measured lane budget, not a claim about the 40/50-round personal
// puzzle. Flat scan work is input positions plus one boundary per round: 20
// iterations for part one and 27 for part two, inside the fixed 64-iteration
// control budget. The real 40/50-round growth is far beyond the evaluator's
// 1024-cell state budget and is not faked here.
//
// Expected host-visible stdout contains exactly four puzzle output lines:
// 312211, 6, 13112221, 8, each emitted by print-int. PASS lines avoid those
// decimal substrings.
//~ run
//~ expect: 312211
//~ expect: 6
//~ expect: PASS L19-001 native-line-digits-look-and-say-part1 complete-no-failure
//~ expect: 13112221
//~ expect: 8
//~ expect: PASS L19-002 native-line-digits-look-and-say-part2 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    p2cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/line_digits_part1
import p2cap/line_digits_part2
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day10-l19-part1") {
    p1cap.line_digits_part1:line-digits-part1 -> line-digits-part1
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day10-l19-part2") {
    p2cap.line_digits_part2:line-digits-part2 -> line-digits-part2
    day1cap.print_int:print-int -> print-int
}

tor day10-part1-source { } -> string
day10-part1-source -> "store(seq, capacity: 64) {\n    digit: i64\n}\n\ncapture(st) {\n    len: 0\n    base: 0\n    pos: 0\n    round: 0\n    outlen: 0\n    outval: 0\n    error: 0\n}\n\ncapture(run) {\n    prev: 0\n    count: 0\n}\n\nline-digits-part1()\n! byte b |> for(0..1)\n    ! each x |> switch()\n        | [b + 2 == 0] |> captured {\n            st.error: st.error\n        }\n        | [b < 48] |> captured {\n            st.error: 1\n        }\n        | [b > 57] |> captured {\n            st.error: 1\n        }\n        | default |> insert(seq) {\n            digit: b - 48\n        } |> captured {\n            st.len: st.len + 1\n        }\n    | done\n| done n |> for(0..64)\n    ! each step |> switch()\n        | [st.error == 1] |> captured {\n            st.round: st.round\n        }\n        | [st.round == 5] |> captured {\n            st.round: st.round\n        }\n        | [st.pos == 0] |> captured {\n            run.prev: seq[st.base].digit\n            run.count: 1\n            st.pos: 1\n            st.outlen: 0\n            st.outval: 0\n        }\n        | [st.pos == st.len] |> insert(seq) {\n            digit: run.count\n        } |> insert(seq) {\n            digit: run.prev\n        } |> captured {\n            st.outlen: st.outlen + 2\n            st.outval: st.outval * 100 + run.count * 10 + run.prev\n        } |> captured {\n            st.base: st.base + st.len\n            st.len: st.outlen\n            st.pos: 0\n            st.round: st.round + 1\n        }\n        | [seq[st.base + st.pos].digit == run.prev] |> captured {\n            run.count: run.count + 1\n            st.pos: st.pos + 1\n        }\n        | default |> insert(seq) {\n            digit: run.count\n        } |> insert(seq) {\n            digit: run.prev\n        } |> captured {\n            st.outlen: st.outlen + 2\n            st.outval: st.outval * 100 + run.count * 10 + run.prev\n            run.count: 1\n            run.prev: seq[st.base + st.pos].digit\n            st.pos: st.pos + 1\n        }\n    | done |> print-int(value: st.outval): answer |> print-int(value: st.outlen)\n| failed f |> print-int(value: f)\n"

tor day10-part2-source { } -> string
day10-part2-source -> "store(seq, capacity: 64) {\n    digit: i64\n}\n\ncapture(st) {\n    len: 0\n    base: 0\n    pos: 0\n    round: 0\n    outlen: 0\n    outval: 0\n    error: 0\n}\n\ncapture(run) {\n    prev: 0\n    count: 0\n}\n\nline-digits-part2()\n! byte b |> for(0..1)\n    ! each x |> switch()\n        | [b + 2 == 0] |> captured {\n            st.error: st.error\n        }\n        | [b < 48] |> captured {\n            st.error: 1\n        }\n        | [b > 57] |> captured {\n            st.error: 1\n        }\n        | default |> insert(seq) {\n            digit: b - 48\n        } |> captured {\n            st.len: st.len + 1\n        }\n    | done\n| done n |> for(0..64)\n    ! each step |> switch()\n        | [st.error == 1] |> captured {\n            st.round: st.round\n        }\n        | [st.round == 6] |> captured {\n            st.round: st.round\n        }\n        | [st.pos == 0] |> captured {\n            run.prev: seq[st.base].digit\n            run.count: 1\n            st.pos: 1\n            st.outlen: 0\n            st.outval: 0\n        }\n        | [st.pos == st.len] |> insert(seq) {\n            digit: run.count\n        } |> insert(seq) {\n            digit: run.prev\n        } |> captured {\n            st.outlen: st.outlen + 2\n            st.outval: st.outval * 100 + run.count * 10 + run.prev\n        } |> captured {\n            st.base: st.base + st.len\n            st.len: st.outlen\n            st.pos: 0\n            st.round: st.round + 1\n        }\n        | [seq[st.base + st.pos].digit == run.prev] |> captured {\n            run.count: run.count + 1\n            st.pos: st.pos + 1\n        }\n        | default |> insert(seq) {\n            digit: run.count\n        } |> insert(seq) {\n            digit: run.prev\n        } |> captured {\n            st.outlen: st.outlen + 2\n            st.outval: st.outval * 100 + run.count * 10 + run.prev\n            run.count: 1\n            run.prev: seq[st.base + st.pos].digit\n            st.pos: st.pos + 1\n        }\n    | done |> print-int(value: st.outval): answer |> print-int(value: st.outlen)\n| failed f |> print-int(value: f)\n"

day10-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day10-l19-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L19-001 native-line-digits-look-and-say-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L19-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} ln={{ l.nodecount:d }} cw={{ l.writecount:d }} ins={{ l.insertcount:d }} sw={{ l.storewritecount:d }} fc={{ l.forcount:d }}")

day10-part2-source(): src2
|> aburo/lowering:lower(source: src2, mode: 0): l2
|> aburo/driver:run(source: src2, scope: "aoc-day10-l19-part2"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L19-002 native-line-digits-look-and-say-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L19-002 driver complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evaln0={{ r2.evalfailurenodes[0]:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} drivern0={{ r2.driverfailurenodes[0]:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }} exprs={{ l2.exprcount:d }} refs={{ l2.refusalcount:d }} arms={{ l2.armcount:d }} ln={{ l2.nodecount:d }} cw={{ l2.writecount:d }} ins={{ l2.insertcount:d }} sw={{ l2.storewritecount:d }} fc={{ l2.forcount:d }}")
