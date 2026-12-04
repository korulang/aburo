// DAY11 small control state-machine probe
//~ run

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import p1cap/password_bytes_part1
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day11-smallctl") {
    p1cap.password_bytes_part1:password-bytes-part1 -> password-bytes-part1
    day1cap.print_int:print-int -> print-int
}

tor small-source { } -> string
small-source -> "capture(st) {\n    phase: 0\n    cv: 0\n    pos: 7\n    mode: 0\n}\n\ncapture(c) {\n    z00: 0\n    z01: 0\n    z02: 0\n    z03: 0\n    z04: 0\n    z05: 0\n    z06: 0\n    z07: 0\n    z08: 0\n    z09: 0\n    z10: 0\n    z11: 0\n    z12: 0\n    z13: 0\n    z14: 0\n    z15: 0\n    z16: 0\n    z17: 0\n    z18: 0\n    z19: 0\n    z20: 0\n    z21: 0\n    z22: 0\n    z23: 0\n    z24: 0\n    z25: 0\n    z26: 0\n    z27: 0\n    z28: 0\n    z29: 0\n    z30: 0\n    z31: 0\n    z32: 0\n    z33: 0\n    z34: 0\n    z35: 0\n    z36: 0\n    z37: 0\n    z38: 0\n    z39: 0\n    z40: 0\n    z41: 0\n    z42: 0\n    z43: 0\n    z44: 0\n    z45: 0\n    z46: 0\n    z47: 0\n    z48: 0\n    z49: 0\n    z50: 0\n    z51: 0\n    z52: 0\n    z53: 0\n    z54: 0\n    z55: 0\n    act: 0\n}\n\npassword-bytes-part1()\n! byte b |> for(0..1)\n    ! each x |> switch()\n        | default |> captured {\n        }\n    | done\n| done n |> for(0..20)\n    ! each step |> switch()\n        | [st.phase == 0] |> captured {\n            st.cv: 8\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            c.act: 0\n            st.phase: 2\n        }\n        | [c.act == 0] |> captured {\n            st.cv: st.cv + 1\n            st.pos: st.pos - 1\n            st.phase: 1\n        }\n        | default |> captured {\n        }\n    | done |> print-int(value: st.pos): p0 |> print-int(value: st.phase): p1 |> print-int(value: st.cv): p2 |> print-int(value: st.mode): p3 |> print-int(value: c.act)\n| failed f |> print-int(value: f)\n"

small-source(): src
|> aburo/driver:run(source: src, scope: "aoc-day11-smallctl"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS SMALLCTL")
    | else |> std/io:print.ln("RED SMALLCTL complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} driverc0={{ r.driverfailureclasses[0]:d }}")
