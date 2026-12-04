// WIDE-PLANES-L30 — red-first oracle pinning the widened evaluator iteration
// plane. Stage 1 of the wide-planes lane lifts valid-itercount from the
// policy constant 1024 to 65536 in src/evaluator.k; the rejection path
// (evaluator failure class 12) is the loud-overflow discipline and must
// survive the lift.
//
// Two independent driver runs in one compile, expression-width-precedent
// shape. Run O (overflow): a flat loop of 70000 iterations must be refused
// loud — exactly one evaluator failure, class 12, no silent truncation.
// Run C (capacity): a flat loop of 3000 iterations — beyond the old 1024
// plane, inside the widened one — accumulates one capture cell and prints it
// through print-int; the run must complete with zero evaluator and driver
// failures and the print receipt must carry exactly 3000.
//~ run
//~ expect: 3000
//~ expect: PASS L30-001 overflow-70000-refused-loud-class12
//~ expect: PASS L30-002 capacity-3000-iterations-complete-print3000

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}/../aoc-day25-native
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/row_col_part1
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "wide-planes-l30") {
    p1cap.row_col_part1:row-col-part1 -> row-col-part1
    day1cap.print_int:print-int -> print-int
}

// Loop count is a literal in each source so the two runs differ only in the
// bound. The body is one capture increment per iteration; the done arm prints
// the counter. Entry invocation shape is the proven day25 row-col fixture.
tor l30-overflow-source { } -> string
l30-overflow-source -> "capture(st) {\n    phase: 0\n    row: 0\n    count: 0\n}\n\nrow-col-part1()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [st.phase == 0] |> captured {\n            st.row: v\n            st.phase: 1\n        }\n        | default |> captured {\n            st.phase: 2\n        }\n    | done\n| done n |> for(0..70000)\n    ! each i |> switch()\n        | default |> captured {\n            st.count: st.count + 1\n        }\n    | done |> print-int(value: st.count)\n| failed f |> print-int(value: f)\n"

tor l30-capacity-source { } -> string
l30-capacity-source -> "capture(st) {\n    phase: 0\n    row: 0\n    count: 0\n}\n\nrow-col-part1()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [st.phase == 0] |> captured {\n            st.row: v\n            st.phase: 1\n        }\n        | default |> captured {\n            st.phase: 2\n        }\n    | done\n| done n |> for(0..3000)\n    ! each i |> switch()\n        | default |> captured {\n            st.count: st.count + 1\n        }\n    | done |> print-int(value: st.count)\n| failed f |> print-int(value: f)\n"

l30-overflow-source(): osrc
|> aburo/lowering:lower(source: osrc, mode: 0): ol
|> aburo/driver:run(source: osrc, scope: "wide-planes-l30"): ore
|> if(ore.evalfailurecount == 1 and ore.evalfailureclasses[0] == 12 and ore.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L30-001 overflow-70000-refused-loud-class12")
    | else |> std/io:print.ln("RED L30-001 complete={{ ore.complete:d }} parse={{ ore.parseverdict:d }} evalf={{ ore.evalfailurecount:d }} evalc0={{ ore.evalfailureclasses[0]:d }} driverf={{ ore.driverfailurecount:d }} driverc0={{ ore.driverfailureclasses[0]:d }} inv={{ ore.invocationcount:d }} exprs={{ ol.exprcount:d }}")

l30-capacity-source(): csrc
|> aburo/lowering:lower(source: csrc, mode: 0): cl
|> aburo/driver:run(source: csrc, scope: "wide-planes-l30"): cre
|> if(cre.complete == 1 and cre.parseverdict == 0 and cre.evalfailurecount == 0 and cre.driverfailurecount == 0 and cre.receiptplainints[1] == 3000)
    | then |> std/io:print.ln("PASS L30-002 capacity-3000-iterations-complete-print3000")
    | else |> std/io:print.ln("RED L30-002 complete={{ cre.complete:d }} parse={{ cre.parseverdict:d }} evalf={{ cre.evalfailurecount:d }} evalc0={{ cre.evalfailureclasses[0]:d }} driverf={{ cre.driverfailurecount:d }} driverc0={{ cre.driverfailureclasses[0]:d }} inv={{ cre.invocationcount:d }} rint0={{ cre.receiptplainints[0]:d }} rint1={{ cre.receiptplainints[1]:d }} exprs={{ cl.exprcount:d }}")
