// AOC-DAY12-L27 — native vertical oracle, part 1. The checked-in Koru
// regression statement corpus streams through a lane-local host fixture as
// positive integer byte values, with -2 as line-boundary framing over the
// same integer effect branch. The fixture owns only file reading, byte
// framing, newline/cardinality validation, and loud malformed-input failure.
// Aburo source owns digit classification, sign handling, integer accumulation,
// per-line answer formation, answer-row storage, and final output ordering.
// print-int owns only decimal host-visible output.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_121 input.k is a byte-scan character machine that sums digit sequences
// with '-' sign handling and does not distinguish JSON strings from other
// bytes. Its input.txt is exactly six newline-terminated statement-example
// lines, byte length 57 including newlines, sha256
// fc94563bdf2e5cc22c8b61f41fd4e80c6673364f95722bef7d91652e486815ff.
// Line byte lengths are 7, 13, 7, 20, 2, and 2; actual.txt pins the sums
// 6, 6, 3, 3, 0, 0. These are statement-scale oracles, not personalized
// puzzle inputs.
//
// Capacity measurement for this exact contract: 51 non-newline input bytes
// plus six line boundaries are streamed once. No input byte tape or parser
// stack is needed for part one; one answer row per measured line uses six of
// the eight answer rows. The scan is one switch dispatch per byte, far inside
// the evaluator's control budget. No input byte, line sum, line count-derived
// answer, or puzzle answer is host-hardcoded; the fixture's six-line check is
// statement-corpus transport validation, not answer logic.
//
// Expected host-visible stdout contains exactly six puzzle output lines:
// 6, 6, 3, 3, 0, 0, each emitted by print-int. PASS lines avoid those
// decimal substrings.
//~ run
//~ expect: 6
//~ expect: 3
//~ expect: 0
//~ expect: PASS L27-001 native-json-number-sum-part1 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    cap: {{ ENTRY }}
}

import aburo/driver
import aburo/lowering
import cap/json_bytes_part1
import cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day12-l27-part1") {
    cap.json_bytes_part1:json-bytes-part1 -> json-bytes-part1
    cap.print_int:print-int -> print-int
}

tor day12-part1-source { } -> string
day12-part1-source -> "store(ans, capacity: 8) {\n    value: i64\n}\n\ncapture(st) {\n    sum: 0\n    num: 0\n    sign: 1\n    line: 0\n}\n\ncapture(calc) {\n    e0: 0\n    e1: 0\n    e2: 0\n    e3: 0\n    e4: 0\n    e5: 0\n}\n\ncapture(out) {\n    a0: 0\n    a1: 0\n    a2: 0\n    a3: 0\n    a4: 0\n    a5: 0\n}\n\njson-bytes-part1()\n! cell b |> for(0..1)\n    ! each x |> switch()\n        | [b + 2 == 0] |> captured {\n            st.sum: st.sum + st.sign * st.num\n        } |> insert(ans) {\n            value: st.sum\n        } |> captured {\n            calc.e0: 1 / (st.line * st.line + 1)\n            calc.e1: 1 / ((st.line - 1) * (st.line - 1) + 1)\n            calc.e2: 1 / ((st.line - 2) * (st.line - 2) + 1)\n            calc.e3: 1 / ((st.line - 3) * (st.line - 3) + 1)\n            calc.e4: 1 / ((st.line - 4) * (st.line - 4) + 1)\n            calc.e5: 1 / ((st.line - 5) * (st.line - 5) + 1)\n        } |> captured {\n            out.a0: out.a0 + st.sum * calc.e0\n            out.a1: out.a1 + st.sum * calc.e1\n            out.a2: out.a2 + st.sum * calc.e2\n            out.a3: out.a3 + st.sum * calc.e3\n            out.a4: out.a4 + st.sum * calc.e4\n            out.a5: out.a5 + st.sum * calc.e5\n        } |> captured {\n            st.sum: 0\n            st.num: 0\n            st.sign: 1\n            st.line: st.line + 1\n        }\n        | [(b - 48) * (57 - b) > -1] |> captured {\n            st.num: st.num * 10 + b - 48\n        }\n        | [b == 45] |> captured {\n            st.sum: st.sum + st.sign * st.num\n            st.num: 0\n            st.sign: 0 - 1\n        }\n        | default |> captured {\n            st.sum: st.sum + st.sign * st.num\n            st.num: 0\n            st.sign: 1\n        }\n    | done\n| done n |> print-int(value: out.a0): p0 |> print-int(value: out.a1): p1 |> print-int(value: out.a2): p2 |> print-int(value: out.a3): p3 |> print-int(value: out.a4): p4 |> print-int(value: out.a5)\n| failed f |> print-int(value: f)\n"

day12-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day12-l27-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 7 and r.receiptplainints[1] == 6 and r.receiptplainints[2] == 6 and r.receiptplainints[3] == 3 and r.receiptplainints[4] == 3 and r.receiptplainints[5] == 0 and r.receiptplainints[6] == 0)
    | then |> std/io:print.ln("PASS L27-001 native-json-number-sum-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L27-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} ln={{ l.nodecount:d }} cw={{ l.writecount:d }} ins={{ l.insertcount:d }} sw={{ l.storewritecount:d }} fc={{ l.forcount:d }}")
