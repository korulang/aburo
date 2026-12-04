// WIDE-PLANES-L31C — red-first capacity oracle, second shape. Round 3
// measured: multi-store scan-insert completes without failure but the second
// store's count reads 0 — multi-store write resolution is unproven upstream
// territory, so this shape proves the widened cell plane inside ONE store:
// capacity 30 rows x 40 i64 fields consumes 1200 contiguous cells row-major,
// so row 29 field 0 lives at cell 1160 — beyond the old 1024 plane. Thirty
// scan-driven inserts (the proven day1 shape, input_lines_30x7 fixture
// emitting thirty lines of value 7), then a done-arm direct-index readback.
// Print must carry exactly 7000029... no: big[29].f0 * 1000000 + big.count
// = 7*1000000 + 30 = 7000030.
//~ run
//~ expect: 7000030
//~ expect: PASS L31-001 capacity-1200cells-single-store-scaninsert-readback-print7000030

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    effectfixture: {{ ENTRY }}/../effect-fixtures
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import effectfixture/input_lines_30x7
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "wide-planes-l31c") {
    effectfixture.input_lines_30x7:input-lines-30x7 -> input-lines-30x7
    day1cap.print_int:print-int -> print-int
}

tor l31c-source { } -> string
l31c-source -> "store(big, capacity: 30) {\n    f0: i64\n    f1: i64\n    f2: i64\n    f3: i64\n    f4: i64\n    f5: i64\n    f6: i64\n    f7: i64\n    f8: i64\n    f9: i64\n    f10: i64\n    f11: i64\n    f12: i64\n    f13: i64\n    f14: i64\n    f15: i64\n    f16: i64\n    f17: i64\n    f18: i64\n    f19: i64\n    f20: i64\n    f21: i64\n    f22: i64\n    f23: i64\n    f24: i64\n    f25: i64\n    f26: i64\n    f27: i64\n    f28: i64\n    f29: i64\n    f30: i64\n    f31: i64\n    f32: i64\n    f33: i64\n    f34: i64\n    f35: i64\n    f36: i64\n    f37: i64\n    f38: i64\n    f39: i64\n}\n\ncapture(st) {\n    total: 0\n}\n\ninput-lines-30x7()\n! line l |> insert(big) {\n    f0: l\n    f1: 0\n    f2: 0\n    f3: 0\n    f4: 0\n    f5: 0\n    f6: 0\n    f7: 0\n    f8: 0\n    f9: 0\n    f10: 0\n    f11: 0\n    f12: 0\n    f13: 0\n    f14: 0\n    f15: 0\n    f16: 0\n    f17: 0\n    f18: 0\n    f19: 0\n    f20: 0\n    f21: 0\n    f22: 0\n    f23: 0\n    f24: 0\n    f25: 0\n    f26: 0\n    f27: 0\n    f28: 0\n    f29: 0\n    f30: 0\n    f31: 0\n    f32: 0\n    f33: 0\n    f34: 0\n    f35: 0\n    f36: 0\n    f37: 0\n    f38: 0\n    f39: 0\n}\n| done n |> captured {\n    st.total: big[29].f0 * 1000000 + big.count\n} |> print-int(value: st.total)\n| failed f |> print-int(value: f)\n"

l31c-source(): csrc
|> aburo/lowering:lower(source: csrc, mode: 0): cl
|> aburo/driver:run(source: csrc, scope: "wide-planes-l31c"): cre
|> if(cre.complete == 1 and cre.parseverdict == 0 and cre.evalfailurecount == 0 and cre.driverfailurecount == 0 and cre.receiptplainints[1] == 7000030)
    | then |> std/io:print.ln("PASS L31-001 capacity-1200cells-single-store-scaninsert-readback-print7000030")
    | else |> std/io:print.ln("RED L31-001 complete={{ cre.complete:d }} parse={{ cre.parseverdict:d }} evalf={{ cre.evalfailurecount:d }} evalc0={{ cre.evalfailureclasses[0]:d }} driverf={{ cre.driverfailurecount:d }} driverc0={{ cre.driverfailureclasses[0]:d }} inv={{ cre.invocationcount:d }} rint0={{ cre.receiptplainints[0]:d }} rint1={{ cre.receiptplainints[1]:d }} exprs={{ cl.exprcount:d }} refs={{ cl.refusalcount:d }}")
