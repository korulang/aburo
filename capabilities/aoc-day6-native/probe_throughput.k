// probe: measure flat-loop evaluator throughput. Not the oracle.
//~ run

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/rect_ints_part1
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day6-probe") {
    p1cap.rect_ints_part1:rect-ints-part1 -> rect-ints-part1
    day1cap.print_int:print-int -> print-int
}

tor probe-source { } -> string
probe-source -> "capture(st) {\n    acc: 0\n    t: 0\n}\n\nrect-ints-part1()\n! cell v |> for(0..1)\n    ! each x |> captured {\n        st.acc: st.acc + 1\n    }\n    | done\n| done n |> for(0..100000)\n    ! each k |> captured {\n        st.t: st.acc + k - k\n    } |> captured {\n        st.acc: st.acc + 1\n    }\n| done m |> print-int(value: st.acc)\n| failed f |> print-int(value: f)"

probe-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day6-probe"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS PROBE complete-no-failure")
    | else |> std/io:print.ln("RED PROBE complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} exprs={{ l.exprcount:d }}")
