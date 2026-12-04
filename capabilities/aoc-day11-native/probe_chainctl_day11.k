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
small-source -> "capture(st) {\n    phase: 0\n    cv: 0\n    pos: 7\n    mode: 0\n}\n\ncapture(c) {\n    act: 0\n    a: 0\n    b: 0\n    d: 0\n    e: 0\n    f: 0\n    g: 0\n    h: 0\n}\n\npassword-bytes-part1()\n! byte b |> for(0..1)\n    ! each x |> switch()\n        | default |> captured {\n        }\n    | done\n| done n |> for(0..20)\n    ! each step |> switch()\n        | [st.phase == 0] |> captured {\n            st.cv: 8\n            st.phase: 1\n        }\n        | [st.phase == 1] |> captured {\n            c.a: 1\n        } |> captured {\n            c.b: c.a + 1\n        } |> captured {\n            c.d: c.b + 1\n        } |> captured {\n            c.e: c.d + 1\n        } |> captured {\n            c.f: c.e + 1\n        } |> captured {\n            c.g: c.f + 1\n        } |> captured {\n            c.h: c.g + 1\n        } |> captured {\n            c.act: 0\n            st.phase: 2\n        }\n        | [c.act == 0] |> captured {\n            st.cv: st.cv + 1\n            st.pos: st.pos - 1\n            st.phase: 1\n        }\n        | default |> captured {\n        }\n    | done |> print-int(value: st.pos): p0 |> print-int(value: st.phase): p1 |> print-int(value: st.cv): p2 |> print-int(value: st.mode): p3 |> print-int(value: c.act)\n| failed f |> print-int(value: f)\n"

small-source(): src
|> aburo/driver:run(source: src, scope: "aoc-day11-smallctl"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS SMALLCTL")
    | else |> std/io:print.ln("RED SMALLCTL complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} driverc0={{ r.driverfailureclasses[0]:d }}")
