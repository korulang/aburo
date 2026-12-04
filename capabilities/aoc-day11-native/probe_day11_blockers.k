// AOC-DAY11 probe — membrane and control-bound evidence, not a green oracle.
// The host fixture owns byte/line framing only. The counting probe proves the
// byte stream reaches and parses in Aburo; the scalar probe parses abcdefgh to base-26
// 334123303 in Aburo and advances exactly 1024 raw increments to 334124327,
// still short of the pinned abcdffaa encoding 334140716. The oversize probe
// deliberately asks for 1025 iterations and is expected red with evaluator
// failure class 12 (iteration-count refusal), measuring the control wall in
// this lane rather than inferring it from source.

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/password_bytes_part1
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day11-probe-stream") {
    p1cap.password_bytes_part1:password-bytes-part1 -> password-bytes-part1
    day1cap.print_int:print-int -> print-int
}

std/runtime:register(scope: "aoc-day11-probe-counter") {
    p1cap.password_bytes_part1:password-bytes-part1 -> password-bytes-part1
    day1cap.print_int:print-int -> print-int
}

tor stream-source { } -> string
stream-source -> "capture(st) {\n    letters: 0\n    lines: 0\n}\n\npassword-bytes-part1()\n! byte b |> for(0..1)\n    ! each x |> switch()\n        | [b + 2 == 0] |> captured {\n            st.lines: st.lines + 1\n        }\n        | default |> captured {\n            st.letters: st.letters + 1\n        }\n    | done\n| done n |> print-int(value: st.letters * 10 + st.lines)\n| failed f |> print-int(value: f)"

tor counter-source { } -> string
counter-source -> "capture(st) {\n    line: 0\n    n: 0\n}\n\npassword-bytes-part1()\n! byte b |> for(0..1)\n    ! each x |> switch()\n        | [b + 2 == 0] |> captured {\n            st.line: st.line + 1\n        }\n        | [st.line == 0] |> captured {\n            st.n: st.n * 26 + b - 97\n        }\n        | default |> captured {\n            st.line: st.line\n        }\n    | done\n| done n |> for(0..1024)\n    ! each k |> switch()\n        | default |> captured {\n            st.n: st.n + 1\n        }\n    | done |> print-int(value: st.n)\n| failed f |> print-int(value: f)"

tor oversize-source { } -> string
oversize-source -> "capture(st) {\n    n: 0\n}\n\npassword-bytes-part1()\n! byte b |> for(0..1)\n    ! each x |> switch()\n        | default |> captured {\n            st.n: st.n\n        }\n    | done\n| done n |> for(0..1025)\n    ! each k |> switch()\n        | default |> captured {\n            st.n: st.n + 1\n        }\n    | done |> print-int(value: st.n)\n| failed f |> print-int(value: f)"

counter-source(): cs
|> aburo/lowering:lower(source: cs, mode: 0): lc
|> aburo/driver:run(source: cs, scope: "aoc-day11-probe-counter"): rc
|> if(rc.complete == 1 and rc.parseverdict == 0 and rc.evalfailurecount == 0 and rc.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS D11-PROBE-COUNTER scalar-base26-1024-increments complete-no-failure")
    | else |> std/io:print.ln("RED D11-PROBE-COUNTER complete={{ rc.complete:d }} parse={{ rc.parseverdict:d }} evalf={{ rc.evalfailurecount:d }} evalc0={{ rc.evalfailureclasses[0]:d }} driverf={{ rc.driverfailurecount:d }} driverc0={{ rc.driverfailureclasses[0]:d }} exprs={{ lc.exprcount:d }} arms={{ lc.armcount:d }}")

oversize-source(): os
|> aburo/lowering:lower(source: os, mode: 0): lo
|> aburo/driver:run(source: os, scope: "aoc-day11-probe-counter"): ro
|> if(ro.complete == 0 and ro.evalfailurecount > 0 and ro.evalfailureclasses[0] == 12)
    | then |> std/io:print.ln("PASS D11-PROBE-CAP oversize-loop-refused-class12 measured")
    | else |> std/io:print.ln("RED D11-PROBE-CAP complete={{ ro.complete:d }} parse={{ ro.parseverdict:d }} evalf={{ ro.evalfailurecount:d }} evalc0={{ ro.evalfailureclasses[0]:d }} driverf={{ ro.driverfailurecount:d }} driverc0={{ ro.driverfailureclasses[0]:d }} exprs={{ lo.exprcount:d }} arms={{ lo.armcount:d }}")
