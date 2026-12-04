// AOC-DAY25-L23 — end-to-end native vertical oracle, single part. The
// checked-in Koru regression statement input streams through a lane-local host
// fixture as row and column integer cells. The fixture owns only file reading,
// single-line two-decimal shape validation, integer conversion, cell framing,
// and loud malformed-input failure. Aburo source owns diagonal index
// arithmetic, the initial code value, exactly index multiply-mod iterations,
// and final output. print-int owns only decimal host-visible output.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_251 input.k reads two decimal integers `r c`; the zero-based diagonal
// index is ((r + c - 1) * (r + c - 2)) / 2 + c - 1; the first code is
// 20151125; each iteration replaces code with (code * 252533) % 33554393; and
// the answer is the code after exactly index iterations. Its input.txt is
// exactly the five bytes `6 6\n`, so the index is exactly 60, and actual.txt
// pins 27995004. This is a statement-scale oracle, not a personalized puzzle
// input.
//
// Capacity measurement for this exact contract: the native shape is one
// bounded control iteration per multiply-mod step. Sixty steps are inside the
// evaluator's 1024-iteration bound. The largest pre-modulo product is at most
// 33554392 * 252533 = 8473591274936, far inside signed i64. No puzzle answer,
// row, column, or iteration count is host-hardcoded. The answer is carried in
// an explicit capture cell because the measured control-done print dispatch
// accepts the simple capture-leaf shape.
//
// Expected host-visible stdout contains exactly one puzzle output line,
// 27995004, emitted by print-int. PASS lines avoid that decimal substring.
//~ run
//~ expect: 27995004
//~ expect: PASS L23-001 native-let-it-snow-diagonal-code complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/row_col_part1
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day25-l23-part1") {
    p1cap.row_col_part1:row-col-part1 -> row-col-part1
    day1cap.print_int:print-int -> print-int
}

tor day25-part1-source { } -> string
day25-part1-source -> "capture(st) {\n    phase: 0\n    row: 0\n    col: 0\n    index: 0\n    code: 0\n}\n\ncapture(calc) {\n    side: 0\n    triangle: 0\n    product: 0\n}\n\nrow-col-part1()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [st.phase == 0] |> captured {\n            st.row: v\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            st.col: v\n            st.phase: 2\n        } |> captured {\n            calc.side: st.row + st.col\n        } |> captured {\n            calc.triangle: (calc.side - 1) * (calc.side - 2) / 2\n        } |> captured {\n            st.index: calc.triangle + st.col - 1\n            st.code: 20151125\n        }\n    | done\n| done n |> for(0..st.index)\n    ! each i |> switch()\n        | default |> captured {\n            calc.product: st.code * 252533\n        } |> captured {\n            st.code: calc.product % 33554393\n        }\n    | done |> print-int(value: st.code)\n| failed f |> print-int(value: f)\n"

day25-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day25-l23-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 2 and r.receiptplainints[1] == 27995004)
    | then |> std/io:print.ln("PASS L23-001 native-let-it-snow-diagonal-code complete-no-failure")
    | else |> std/io:print.ln("RED L23-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} ln={{ l.nodecount:d }} cw={{ l.writecount:d }} fc={{ l.forcount:d }}")
