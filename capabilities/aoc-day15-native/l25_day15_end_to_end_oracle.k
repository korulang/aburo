// AOC-DAY15-L25 — end-to-end native vertical oracle, both parts. The
// checked-in reference statement input streams through generic
// ingredient-integer host fixtures as fixed positional integer rows: capacity
// durability flavor texture calories, five cells per row with no tag cells,
// because signed property values legitimately include negative integers and no
// out-of-band sentinel exists. Tuple framing and decimal/sentence parsing are
// input mechanics; every store insertion, teaspoon allocation, property
// summation, positive-part clamping, score product, calorie gate, and maximum
// below is Aburo source text. print-int owns only decimal host-visible output.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_151 input.k reads the two-ingredient Butterscotch/Cinnamon statement
// corpus, loops a in 0..101 scoring each split a / (100 - a) as the product of
// positive property totals, and actual.txt pins 62842880; 810_152 uses the
// byte-identical corpus with the score gated to exactly 500 calories and
// actual.txt pins 57600000. input.txt is exactly the two-line statement
// corpus, sha256 af9c57fda01968481bc1d1099a766910d0bb962091be1e0edcaa01fd5dc02d6a
// in both lane copies. These are statement-scale oracles, not the personalized
// four-ingredient puzzle input.
//
// Capacity measurement for this exact contract: two ingredient rows need two
// store rows times five fields; the statement corpus is exactly two rows, and
// a third insertion fails loudly at capacity rather than being silently
// dropped. For two ingredients the composition space of 100 teaspoons into 2
// parts is the single split a / (100 - a), so one bounded scan for(0..101)
// enumerates all 101 allocations — exactly 101 control iterations, inside the
// evaluator's 1024 bound. Positive-part clamping max(0, x) is branchless
// sign-bit arithmetic over the logical right shift: x * (1 - (x >> 63)), and
// the exactly-500 calorie gate is the branchless zero-equality quotient
// 1 / (d * d + 1). No ingredient property, allocation, or puzzle answer is
// host-hardcoded. The general N-ingredient composition enumeration over the
// personalized four-ingredient input is compositions of 100 into 4 parts —
// 176851 allocations — which the 1024-iteration control bound honestly does
// not admit in this flattened single-scan shape, so this lane pins the
// statement corpus exactly as the koru regression does and no more.
//
// Expected host-visible stdout contains exactly two puzzle output lines:
// 62842880 and 57600000, each emitted by print-int. PASS lines avoid those
// decimal substrings.
//~ run
//~ expect: 62842880
//~ expect: PASS L25-001 native-cookie-score-part1 complete-no-failure
//~ expect: 57600000
//~ expect: PASS L25-002 native-cookie-calorie-part2 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    p2cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/ingredient_ints_part1
import p2cap/ingredient_ints_part2
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day15-l25-part1") {
    p1cap.ingredient_ints_part1:ingredient-ints-part1 -> ingredient-ints-part1
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day15-l25-part2") {
    p2cap.ingredient_ints_part2:ingredient-ints-part2 -> ingredient-ints-part2
    day1cap.print_int:print-int -> print-int
}

tor day15-part1-source { } -> string
day15-part1-source -> "store(ing, capacity: 2) {\n    cap: i64\n    dur: i64\n    fla: i64\n    tex: i64\n    cal: i64\n}\n\ncapture(st) {\n    phase: 0\n    cap: 0\n    dur: 0\n    fla: 0\n    tex: 0\n    count: 0\n    best: 0\n}\n\ncapture(calc) {\n    b: 0\n    sc: 0\n    sd: 0\n    sf: 0\n    sx: 0\n    mc: 0\n    md: 0\n    mf: 0\n    mx: 0\n    score: 0\n    gt: 0\n}\n\ningredient-ints-part1()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [st.phase == 0] |> captured {\n            st.cap: v\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            st.dur: v\n            st.phase: 2\n        }\n        | [st.phase == 2] |> captured {\n            st.fla: v\n            st.phase: 3\n        }\n        | [st.phase == 3] |> captured {\n            st.tex: v\n            st.phase: 4\n        }\n        | default |> insert(ing) {\n            cap: st.cap\n            dur: st.dur\n            fla: st.fla\n            tex: st.tex\n            cal: v\n        } |> captured {\n            st.count: st.count + 1\n            st.phase: 0\n        }\n    | done\n| done n |> for(0..101)\n    ! each a |> switch()\n        | default |> captured {\n        calc.b: 100 - a\n    } |> captured {\n        calc.sc: (ing[0].cap * a) + (ing[1].cap * calc.b)\n        calc.sd: (ing[0].dur * a) + (ing[1].dur * calc.b)\n        calc.sf: (ing[0].fla * a) + (ing[1].fla * calc.b)\n        calc.sx: (ing[0].tex * a) + (ing[1].tex * calc.b)\n    } |> captured {\n        calc.mc: 1 - (calc.sc >> 63)\n        calc.md: 1 - (calc.sd >> 63)\n        calc.mf: 1 - (calc.sf >> 63)\n        calc.mx: 1 - (calc.sx >> 63)\n    } |> captured {\n        calc.score: calc.sc * calc.mc * calc.sd * calc.md * calc.sf * calc.mf * calc.sx * calc.mx\n    } |> captured {\n        calc.gt: 1 - ((calc.score - st.best) >> 63)\n    } |> captured {\n        st.best: (calc.score * calc.gt) + (st.best * (1 - calc.gt))\n    }\n    | done |> print-int(value: st.best)\n| failed f |> print-int(value: f)"

tor day15-part2-source { } -> string
day15-part2-source -> "store(ing, capacity: 2) {\n    cap: i64\n    dur: i64\n    fla: i64\n    tex: i64\n    cal: i64\n}\n\ncapture(st) {\n    phase: 0\n    cap: 0\n    dur: 0\n    fla: 0\n    tex: 0\n    count: 0\n    best: 0\n}\n\ncapture(calc) {\n    b: 0\n    sc: 0\n    sd: 0\n    sf: 0\n    sx: 0\n    se: 0\n    mc: 0\n    md: 0\n    mf: 0\n    mx: 0\n    eq: 0\n    score: 0\n    gt: 0\n}\n\ningredient-ints-part2()\n! cell v |> for(0..1)\n    ! each x |> switch()\n        | [st.phase == 0] |> captured {\n            st.cap: v\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            st.dur: v\n            st.phase: 2\n        }\n        | [st.phase == 2] |> captured {\n            st.fla: v\n            st.phase: 3\n        }\n        | [st.phase == 3] |> captured {\n            st.tex: v\n            st.phase: 4\n        }\n        | default |> insert(ing) {\n            cap: st.cap\n            dur: st.dur\n            fla: st.fla\n            tex: st.tex\n            cal: v\n        } |> captured {\n            st.count: st.count + 1\n            st.phase: 0\n        }\n    | done\n| done n |> for(0..101)\n    ! each a |> switch()\n        | default |> captured {\n        calc.b: 100 - a\n    } |> captured {\n        calc.sc: (ing[0].cap * a) + (ing[1].cap * calc.b)\n        calc.sd: (ing[0].dur * a) + (ing[1].dur * calc.b)\n        calc.sf: (ing[0].fla * a) + (ing[1].fla * calc.b)\n        calc.sx: (ing[0].tex * a) + (ing[1].tex * calc.b)\n        calc.se: (ing[0].cal * a) + (ing[1].cal * calc.b)\n    } |> captured {\n        calc.mc: 1 - (calc.sc >> 63)\n        calc.md: 1 - (calc.sd >> 63)\n        calc.mf: 1 - (calc.sf >> 63)\n        calc.mx: 1 - (calc.sx >> 63)\n    } |> captured {\n        calc.eq: 1 / (((calc.se - 500) * (calc.se - 500)) + 1)\n    } |> captured {\n        calc.score: calc.sc * calc.mc * calc.sd * calc.md * calc.sf * calc.mf * calc.sx * calc.mx * calc.eq\n    } |> captured {\n        calc.gt: 1 - ((calc.score - st.best) >> 63)\n    } |> captured {\n        st.best: (calc.score * calc.gt) + (st.best * (1 - calc.gt))\n    }\n    | done |> print-int(value: st.best)\n| failed f |> print-int(value: f)"

day15-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day15-l25-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L25-001 native-cookie-score-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L25-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} ln={{ l.nodecount:d }} cw={{ l.writecount:d }} ins={{ l.insertcount:d }} sw={{ l.storewritecount:d }} fc={{ l.forcount:d }}")

day15-part2-source(): src2
|> aburo/lowering:lower(source: src2, mode: 0): l2
|> aburo/driver:run(source: src2, scope: "aoc-day15-l25-part2"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L25-002 native-cookie-calorie-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L25-002 driver complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evaln0={{ r2.evalfailurenodes[0]:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} drivern0={{ r2.driverfailurenodes[0]:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }} exprs={{ l2.exprcount:d }} refs={{ l2.refusalcount:d }} arms={{ l2.armcount:d }} ln={{ l2.nodecount:d }} cw={{ l2.writecount:d }} ins={{ l2.insertcount:d }} sw={{ l2.storewritecount:d }} fc={{ l2.forcount:d }}")
