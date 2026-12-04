// AOC-DAY20-L22 — end-to-end native vertical oracle, both parts. The
// checked-in Koru regression statement inputs stream through lane-local host
// fixtures as decimal integer cells. The fixtures own only file reading,
// single-line decimal shape validation, integer conversion, and loud
// malformed-input failure. Aburo source owns the house hunt itself: per-house
// trial-division divisor sums, part-specific present multipliers, lazy-elf
// house/divisor cutoff, lowest-house selection, and final output. print-int
// owns only decimal host-visible output.
//
// Contract pinned this session from koru/tests/regression/810_AOC_2015:
// 810_201 input.k performs an unbounded hunt whose per-house sum is a pure
// divisor scan, multiplying the divisor sum by 10; its input.txt is exactly
// the four bytes `130\n`, and actual.txt pins 8 (the statement table example:
// house 8 receives 150 >= 130). 810_202 uses the byte-identical target input,
// multiplies by 11, counts divisor d only when house/d <= 50, and actual.txt
// pins 6. These are statement-scale oracles, not personalized puzzle inputs.
//
// Capacity measurement for this exact contract: the native shape is per-house
// trial division flattened into one bounded control iteration per divisor
// check, avoiding nested loops. Part 1 reaches house 8 after 36 divisor
// checks (1+2+...+8); part 2 reaches house 6 after 21. Including the boot
// iteration, each run needs at most 37 of the evaluator's 1024 bounded loop
// iterations. No sieve is needed at this honestly pinned scale, no puzzle
// answer or input target is host-hardcoded, and failure to find a house in
// the bound prints -1 rather than masquerading as an answer. The answer is
// carried in an explicit output capture cell because the measured control-done
// print dispatch accepts the simple capture-leaf shape; a nested arithmetic
// expression directly in the print argument was structurally misassociated in
// this lane probe and did not dispatch (invocationcount stayed 1).
//
// Expected host-visible stdout contains exactly two puzzle output lines: 8
// and 6, each emitted by print-int. PASS lines avoid those decimal substrings.
//~ run
//~ expect: 8
//~ expect: PASS L22-001 native-elf-divisor-hunt-part1 complete-no-failure
//~ expect: 6
//~ expect: PASS L22-002 native-lazy-elf-divisor-hunt-part2 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    p2cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/target_int_part1
import p2cap/target_int_part2
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day20-l22-part1") {
    p1cap.target_int_part1:target-int-part1 -> target-int-part1
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day20-l22-part2") {
    p2cap.target_int_part2:target-int-part2 -> target-int-part2
    day1cap.print_int:print-int -> print-int
}

tor day20-part1-source { } -> string
day20-part1-source -> "capture(st) {\n    boot: 1\n    target: 0\n    house: 0\n    divisor: 0\n    sum: 0\n    answer: 0\n    out: 0\n    found: 0\n    active: 0\n}\n\ncapture(calc) {\n    rem: 0\n    divhit: 0\n    q: 0\n    lazyok: 0\n    add: 0\n    newsum: 0\n    last: 0\n    presents: 0\n    enough: 0\n    win: 0\n}\n\ntarget-int-part1()\n! cell v |> captured {\n    st.target: v\n}\n| done n |> for(0..1024)\n    ! each k |> switch()\n        | [st.boot == 1] |> captured {\n            st.boot: 0\n            st.house: 1\n            st.divisor: 1\n            st.sum: 0\n            st.answer: 0\n            st.out: -1\n            st.found: 0\n            st.active: 1\n        }\n        | [st.active == 1] |> captured {\n            calc.rem: st.house % st.divisor\n        } |> captured {\n            calc.divhit: 1 / (calc.rem * calc.rem + 1)\n        } |> captured {\n            calc.add: st.divisor * calc.divhit\n        } |> captured {\n            calc.newsum: st.sum + calc.add\n            calc.last: 1 / ((st.divisor - st.house) * (st.divisor - st.house) + 1)\n        } |> captured {\n            calc.presents: calc.newsum * 10\n        } |> captured {\n            calc.enough: 1 - ((calc.presents - st.target) >> 63)\n        } |> captured {\n            calc.win: calc.last * calc.enough\n        } |> captured {\n            st.sum: calc.newsum * (1 - calc.last)\n            st.divisor: (st.divisor + 1) * (1 - calc.last) + calc.last\n            st.house: st.house + calc.last * (1 - calc.enough)\n            st.answer: st.house * calc.win + st.answer * (1 - calc.win)\n            st.out: st.house * calc.win + st.out * (1 - calc.win)\n            st.found: st.found * (1 - calc.win) + calc.win\n            st.active: 1 - calc.win\n        }\n    | done |> print-int(value: st.out)\n| failed f |> print-int(value: f)\n"

tor day20-part2-source { } -> string
day20-part2-source -> "capture(st) {\n    boot: 1\n    target: 0\n    house: 0\n    divisor: 0\n    sum: 0\n    answer: 0\n    out: 0\n    found: 0\n    active: 0\n}\n\ncapture(calc) {\n    rem: 0\n    divhit: 0\n    q: 0\n    lazyok: 0\n    add: 0\n    newsum: 0\n    last: 0\n    presents: 0\n    enough: 0\n    win: 0\n}\n\ntarget-int-part2()\n! cell v |> captured {\n    st.target: v\n}\n| done n |> for(0..1024)\n    ! each k |> switch()\n        | [st.boot == 1] |> captured {\n            st.boot: 0\n            st.house: 1\n            st.divisor: 1\n            st.sum: 0\n            st.answer: 0\n            st.out: -1\n            st.found: 0\n            st.active: 1\n        }\n        | [st.active == 1] |> captured {\n            calc.rem: st.house % st.divisor\n        } |> captured {\n            calc.divhit: 1 / (calc.rem * calc.rem + 1)\n        } |> captured {\n            calc.q: st.house / st.divisor\n        } |> captured {\n            calc.lazyok: 1 - ((50 - calc.q) >> 63)\n        } |> captured {\n            calc.add: st.divisor * calc.divhit * calc.lazyok\n        } |> captured {\n            calc.newsum: st.sum + calc.add\n            calc.last: 1 / ((st.divisor - st.house) * (st.divisor - st.house) + 1)\n        } |> captured {\n            calc.presents: calc.newsum * 11\n        } |> captured {\n            calc.enough: 1 - ((calc.presents - st.target) >> 63)\n        } |> captured {\n            calc.win: calc.last * calc.enough\n        } |> captured {\n            st.sum: calc.newsum * (1 - calc.last)\n            st.divisor: (st.divisor + 1) * (1 - calc.last) + calc.last\n            st.house: st.house + calc.last * (1 - calc.enough)\n            st.answer: st.house * calc.win + st.answer * (1 - calc.win)\n            st.out: st.house * calc.win + st.out * (1 - calc.win)\n            st.found: st.found * (1 - calc.win) + calc.win\n            st.active: 1 - calc.win\n        }\n    | done |> print-int(value: st.out)\n| failed f |> print-int(value: f)\n"

day20-part1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day20-l22-part1"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 2 and r.receiptplainints[1] == 8)
    | then |> std/io:print.ln("PASS L22-001 native-elf-divisor-hunt-part1 complete-no-failure")
    | else |> std/io:print.ln("RED L22-001 driver complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} ln={{ l.nodecount:d }} cw={{ l.writecount:d }} fc={{ l.forcount:d }}")

day20-part2-source(): src2
|> aburo/lowering:lower(source: src2, mode: 0): l2
|> aburo/driver:run(source: src2, scope: "aoc-day20-l22-part2"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0 and r2.invocationcount == 2 and r2.receiptplainints[1] == 6)
    | then |> std/io:print.ln("PASS L22-002 native-lazy-elf-divisor-hunt-part2 complete-no-failure")
    | else |> std/io:print.ln("RED L22-002 driver complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evaln0={{ r2.evalfailurenodes[0]:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} drivern0={{ r2.driverfailurenodes[0]:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }} nodes={{ r2.loweringnodecount:d }} exprs={{ l2.exprcount:d }} refs={{ l2.refusalcount:d }} arms={{ l2.armcount:d }} ln={{ l2.nodecount:d }} cw={{ l2.writecount:d }} fc={{ l2.forcount:d }}")
