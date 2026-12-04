// DAY11 loop payload/indexed-read matrix probe.
// Expected copyout rows after both input lines ingest as raw base-26 bytes:
// ones 8/8, payload sums 28/92, store sums 28/76.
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

std/runtime:register(scope: "aoc-day11-loopmatrix") {
    p1cap.password_bytes_part1:password-bytes-part1 -> password-bytes-part1
    day1cap.print_int:print-int -> print-int
}

tor matrix-source { } -> string
matrix-source -> "store(pd, capacity: 16) {\n    d: i64\n    psb: i64\n    ppc: i64\n    pfl: i64\n}\n\ncapture(st) {\n    line: 0\n    e0: 0\n    e1: 0\n    e2: 0\n    e3: 0\n    e4: 0\n    e5: 0\n    o0: 0\n    o1: 0\n    o2: 0\n    o3: 0\n    o4: 0\n    o5: 0\n}\n\npassword-bytes-part1()\n! byte b |> for(0..1)\n    ! each x |> switch()\n        | [b + 2 == 0] |> captured {\n            st.line: st.line + 1\n        }\n        | [st.line < 2] |> insert(pd) {\n            d: b - 97\n            psb: 1\n            ppc: 2\n            pfl: 3\n        } |> captured {\n        }\n        | default |> captured {\n        }\n    | done\n| done n |> for(0..16)\n    ! each i |> switch()\n        | [i < 8] |> captured {\n            st.e0: st.e0 + 1\n            st.e2: st.e2 + i\n            st.e4: st.e4 + pd[i].d\n        }\n        | default |> captured {\n            st.e1: st.e1 + 1\n            st.e3: st.e3 + i\n            st.e5: st.e5 + pd[i].d\n        }\n    | done |> for(0..1)\n        ! each q |> switch()\n            | default |> captured {\n                st.o0: st.e0\n                st.o1: st.e1\n                st.o2: st.e2\n                st.o3: st.e3\n                st.o4: st.e4\n                st.o5: st.e5\n            }\n        | done |> print-int(value: st.o0): p0 |> print-int(value: st.o1): p1 |> print-int(value: st.o2): p2 |> print-int(value: st.o3): p3 |> print-int(value: st.o4): p4 |> print-int(value: st.o5)\n| failed f |> print-int(value: f)\n"

matrix-source(): src
|> aburo/driver:run(source: src, scope: "aoc-day11-loopmatrix"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS STRIDELOOPCOPYOUT")
    | else |> std/io:print.ln("RED STRIDELOOPCOPYOUT complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }}")
