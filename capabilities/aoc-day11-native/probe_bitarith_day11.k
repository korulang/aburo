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
small-source -> "capture(st) {\n    a: (4336 >> 0) & 3\n    b: 4336 & 3\n    c: 4336 >> 0\n    d: (4336 >> 2) & 3\n    e: (4336 >> ((0 * 4 + 0 * 2 + 0) * 2)) & 3\n    f: 1 / ((5 ^ 5) + 1)\n    g: 1 / ((5 ^ 6) + 1)\n}\n\npassword-bytes-part1()\n! byte x |> for(0..1)\n    ! each y |> switch()\n        | default |> captured {\n        }\n    | done\n| done n |> print-int(value: st.a): p0 |> print-int(value: st.b): p1 |> print-int(value: st.c): p2 |> print-int(value: st.d): p3 |> print-int(value: st.e): p4 |> print-int(value: st.f): p5 |> print-int(value: st.g)\n| failed f |> print-int(value: f)\n"

small-source(): src
|> aburo/driver:run(source: src, scope: "aoc-day11-smallctl"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS SMALLCTL")
    | else |> std/io:print.ln("RED SMALLCTL complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} driverc0={{ r.driverfailureclasses[0]:d }}")
