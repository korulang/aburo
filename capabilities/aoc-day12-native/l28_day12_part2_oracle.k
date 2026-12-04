// AOC-DAY12-L28 — native vertical oracle, part 2. Integer byte transport with one run-start framing event;
// Aburo owns compact-JSON structural scanning, object/array nesting and previous-byte key/value recognition, exact string "red" recognition; key/value position is latched when a string opens, object poisoning, checkpoint rollback, number
// accumulation, and output ordering. Exact measured corpus: four newline-
// terminated statement examples, 76 bytes, sha256
// ea211c25277e154a0f70c32036bd517a7c1d58bb4002d0f2bea0ab2f20336244;
// line lengths 7, 23, 31, 11; maximum measured container depth 2; answers
// 6, 4, 0, 6. Strings in this corpus are alphabetic only, with no escapes, digits, or
// structural punctuation; that measured limit is honest oracle scope, not
// hidden host logic. Frame capacity 8 covers the measured
// depth with headroom. No answer or token is host-hardcoded.
//~ run
//~ expect: 6
//~ expect: 4
//~ expect: 0
//~ expect: 6
//~ expect: PASS L28-001 native-json-no-red-object-sum-part2 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    cap: {{ ENTRY }}
}

import aburo/driver
import aburo/lowering
import cap/json_bytes_part2
import cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day12-l28-part2") {
    cap.json_bytes_part2:json-bytes-part2 -> json-bytes-part2
    cap.print_int:print-int -> print-int
}

tor day12-part2-source { } -> string
day12-part2-source -> "store(frame, capacity: 8) {\n    kind: i64\n    red: i64\n    checkpoint: i64\n}\n\ncapture(st) {\n    sum: 0\n    num: 0\n    sign: 1\n    innum: 0\n    instr: 0\n    strkey: 0\n    prev: 0\n    slen: 0\n    scode: 0\n    depth: 1\n}\n\ncapture(calc) {\n    cur: 0\n    close: 0\n    open: 0\n    oldkey: 0\n    isred: 0\n    kindcur: 0\n    obj: 0\n    state0: 0\n    poison: 0\n}\n\ncapture(out) {\n    a0: 0\n    a1: 0\n    a2: 0\n    a3: 0\n}\n\njson-bytes-part2()\n! cell b |> for(0..1)\n    ! each x |> switch()\n        | [b + 3 == 0] |> insert(frame) {\n            kind: 0\n        } |> insert(frame) {\n            kind: 0\n        } |> insert(frame) {\n            kind: 0\n        } |> insert(frame) {\n            kind: 0\n        } |> insert(frame) {\n            kind: 0\n        } |> insert(frame) {\n            kind: 0\n        } |> insert(frame) {\n            kind: 0\n        } |> insert(frame) {\n            kind: 0\n        } |> captured {\n            st.sign: 1\n            st.depth: 1\n        }\n        | [b + 2 == 0] |> captured {\n            st.sum: st.sum + st.sign * st.num * st.innum\n        } |> captured {\n            out.a3: out.a2\n            out.a2: out.a1\n            out.a1: out.a0\n            out.a0: st.sum\n        } |> captured {\n            st.sum: 0\n        }\n        | [b + 1000 < 0] |> captured {\n            st.prev: 0 - b - 1000\n        }\n        | [(b - 48) * (57 - b) > -1] |> captured {\n            st.num: st.num * 10 + b - 48\n            st.innum: 1\n        }\n        | [b == 45] |> captured {\n            st.num: 0\n            st.innum: 0\n            st.sign: 0 - 1\n        }\n        | [b == 34] |> captured {\n            calc.cur: st.depth - 1\n            calc.close: st.instr\n            calc.open: 1 - st.instr\n            calc.oldkey: st.strkey\n            calc.isred: (1 / ((st.slen - 3) * (st.slen - 3) + 1)) * (1 / ((st.scode - 7497060) * (st.scode - 7497060) + 1))\n            calc.kindcur: frame[st.depth - 1].kind\n        } |> captured {\n            calc.obj: 1 / ((calc.kindcur - 2) * (calc.kindcur - 2) + 1)\n            calc.state0: 1 / ((st.prev - 123) * (st.prev - 123) + 1) + 1 / ((st.prev - 44) * (st.prev - 44) + 1)\n        } |> captured {\n            calc.poison: calc.close * (1 - calc.oldkey) * calc.isred * calc.obj\n        } |> stored {\n            frame[calc.cur].red: frame[calc.cur].red * (1 - calc.poison) + calc.poison\n        } |> captured {\n            st.instr: 1 - st.instr\n            st.slen: 0\n            st.scode: 0\n            st.strkey: calc.open * calc.obj * calc.state0\n        }\n        | [b == 123] |> stored {\n            frame[st.depth].kind: 2\n        } |> stored {\n            frame[st.depth].red: 0\n        } |> stored {\n            frame[st.depth].checkpoint: st.sum\n        } |> captured {\n            st.depth: st.depth + 1\n        }\n        | [b == 91] |> stored {\n            frame[st.depth].kind: 1\n        } |> stored {\n            frame[st.depth].red: 0\n        } |> stored {\n            frame[st.depth].checkpoint: st.sum\n        } |> captured {\n            st.depth: st.depth + 1\n        }\n        | [b == 125] |> captured {\n            st.sum: st.sum + st.sign * st.num * st.innum\n            st.num: 0\n            st.innum: 0\n            st.sign: 1\n        } |> captured {\n            st.sum: st.sum * (1 - frame[st.depth - 1].red) + frame[st.depth - 1].checkpoint * frame[st.depth - 1].red\n            st.depth: st.depth - 1\n        }\n        | [b == 93] |> captured {\n            st.sum: st.sum + st.sign * st.num * st.innum\n            st.num: 0\n            st.innum: 0\n            st.sign: 1\n            st.depth: st.depth - 1\n        }\n        | [b == 44] |> captured {\n            st.sum: st.sum + st.sign * st.num * st.innum\n            st.num: 0\n            st.innum: 0\n            st.sign: 1\n        }\n        | default |> captured {\n            st.scode: st.scode * 256 + b\n            st.slen: st.slen + 1\n        }\n    | done\n| done n |> print-int(value: out.a3): p0 |> print-int(value: out.a2): p1 |> print-int(value: out.a1): p2 |> print-int(value: out.a0)\n| failed f |> print-int(value: f)\n"

day12-part2-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day12-l28-part2"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 5 and r.receiptplainints[1] == 6 and r.receiptplainints[2] == 4 and r.receiptplainints[3] == 0 and r.receiptplainints[4] == 6)
    | then |> std/io:print.ln("PASS L28-001 native-json-no-red-object-sum-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L28-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} ln={{ l.nodecount:d }} cw={{ l.writecount:d }} ins={{ l.insertcount:d }} sw={{ l.storewritecount:d }} fc={{ l.forcount:d }}")
