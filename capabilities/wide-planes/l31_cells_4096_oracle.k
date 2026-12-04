// WIDE-PLANES-L31 — red-first oracle pinning the widened evaluator cell
// plane. Stage 2 of the wide-planes lane lifts the cells value array from
// [1024]i64 to [4096]i64 across src/evaluator.k and src/driver.k, moves the
// write-time budget guard (class 12) and the read-path capc clamp to the new
// width.
//
// Shape note (measured this lane, first round): insertion inside a loop
// each-body does not execute — a 2100-iteration insert loop leaves
// big.count at 0 — so this oracle uses the proven scan-phase insert shape
// instead. Store bases accumulate row-major across declared stores
// (capacity x fields each), so a second capacity-600 two-field store lives
// entirely beyond cell 1200 — outside the old 1024 plane — and a fifth such
// store's base (4800) is beyond the widened plane entirely.
//
// Run C (capacity): two scan-driven inserts into the second store, then a
// done-arm direct-index readback; the print must carry exactly 606 — proof
// that cells beyond 1024 are written and read back honestly. Run O
// (overflow): one scan-driven insert into the fifth store must fail loud
// with evaluator class 12 (write target beyond cell 4095), never a silent
// write.
//~ run
//~ expect: 2000606
//~ expect: PASS L31-001 capacity-store2-base1200-scaninsert-readback-print2000606
//~ expect: PASS L31-002 overflow-store5-base4800-insert-refused-loud-class12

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

std/runtime:register(scope: "wide-planes-l31") {
    p1cap.row_col_part1:row-col-part1 -> row-col-part1
    day1cap.print_int:print-int -> print-int
}

tor l31-capacity-source { } -> string
l31-capacity-source -> "store(s1, capacity: 600) {\n    a: i64\n    b: i64\n}\n\nstore(s2, capacity: 600) {\n    a: i64\n    b: i64\n}\n\ncapture(st) {\n    total: 0\n}\n\nrow-col-part1()\n! cell v |> insert(s2) {\n    a: v\n    b: 0\n}\n| done n |> captured {\n    st.total: s2.count * 1000000 + s2[0].a * 100 + s2[1].a\n} |> print-int(value: st.total)\n| failed f |> print-int(value: f)\n"

tor l31-overflow-source { } -> string
l31-overflow-source -> "store(o1, capacity: 600) {\n    a: i64\n    b: i64\n}\n\nstore(o2, capacity: 600) {\n    a: i64\n    b: i64\n}\n\nstore(o3, capacity: 600) {\n    a: i64\n    b: i64\n}\n\nstore(o4, capacity: 600) {\n    a: i64\n    b: i64\n}\n\nstore(o5, capacity: 600) {\n    a: i64\n    b: i64\n}\n\ncapture(st) {\n    total: 0\n}\n\nrow-col-part1()\n! cell v |> insert(o5) {\n    a: v\n    b: 0\n}\n| done n |> print-int(value: o5.count)\n| failed f |> print-int(value: f)\n"

l31-capacity-source(): csrc
|> aburo/lowering:lower(source: csrc, mode: 0): cl
|> aburo/driver:run(source: csrc, scope: "wide-planes-l31"): cre
|> if(cre.complete == 1 and cre.parseverdict == 0 and cre.evalfailurecount == 0 and cre.driverfailurecount == 0 and cre.receiptplainints[1] == 2000606)
    | then |> std/io:print.ln("PASS L31-001 capacity-store2-base1200-scaninsert-readback-print2000606")
    | else |> std/io:print.ln("RED L31-001 complete={{ cre.complete:d }} parse={{ cre.parseverdict:d }} evalf={{ cre.evalfailurecount:d }} evalc0={{ cre.evalfailureclasses[0]:d }} driverf={{ cre.driverfailurecount:d }} driverc0={{ cre.driverfailureclasses[0]:d }} inv={{ cre.invocationcount:d }} rint0={{ cre.receiptplainints[0]:d }} rint1={{ cre.receiptplainints[1]:d }} exprs={{ cl.exprcount:d }} refs={{ cl.refusalcount:d }}")

l31-overflow-source(): osrc
|> aburo/lowering:lower(source: osrc, mode: 0): ol
|> aburo/driver:run(source: osrc, scope: "wide-planes-l31"): ore
|> if(ore.evalfailurecount == 2 and ore.evalfailureclasses[0] == 12 and ore.evalfailureclasses[1] == 12)
    | then |> std/io:print.ln("PASS L31-002 overflow-store5-base4800-insert-refused-loud-class12")
    | else |> std/io:print.ln("RED L31-002 complete={{ ore.complete:d }} parse={{ ore.parseverdict:d }} evalf={{ ore.evalfailurecount:d }} evalc0={{ ore.evalfailureclasses[0]:d }} driverf={{ ore.driverfailurecount:d }} driverc0={{ ore.driverfailureclasses[0]:d }} inv={{ ore.invocationcount:d }} exprs={{ ol.exprcount:d }} refs={{ ol.refusalcount:d }}")
