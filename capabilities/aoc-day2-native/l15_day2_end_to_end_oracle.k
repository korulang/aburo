// AOC-DAY2-L15 — end-to-end native vertical oracle. The checked-in public
// Fulminating Farmland sample streams through the generic file-bytes host
// capability as integer byte values; byte transport is input mechanics. The
// byte-to-color-index mapping, forward-step selection, position normalization,
// and accumulation below are Aburo source text. print-int owns only decimal
// host-visible output.
//
// Puzzle contract pinned from aoc2026/shell/caps.kz: r/o/y/g/b/v map to
// 0/1/2/3/4/5. From current position p and target t, the modular forward
// distance on the six-color cycle is t-p when positive, 6 when equal, and
// t-p+6 when negative. The sample instruction bytes `obbvb` therefore yield
// steps 1, 3, 6, 1, 5 and answer 16. The checked-in file has a trailing
// newline; the host fixture treats whitespace as file framing and does not
// deliver it as an instruction byte. Malformed non-whitespace input is outside
// this oracle's domain: the reference panics, while the pinned first-vertical
// Aburo surface has no in-handler raise/failure verb with which the color
// switch can reject an unmapped byte. The host fixture deliberately does not
// learn the color alphabet to hide that gap.
//
// Aburo has no modulo operator in the pinned first-vertical expression
// surface. Position and target are both kept in 0..5, so diff=target-position
// is bounded to -5..5. Zero distance costs 6; negative distance takes exactly
// one wraparound addition of 6; positive distance is already forward. Because
// position+diff is already the target color, no separate modulo normalization
// operator is needed. The one-iteration control shape is the currently pinned
// stream-control execution surface: its each-switch performs the byte mapping,
// then its done-switch runs once per delivery and selects the step class with
// written-order first-true guards.
//
// Expected host-visible stdout contains exactly one puzzle output line, 16,
// emitted by print-int. The in-band PASS line deliberately avoids that decimal
// substring so the first pin cannot be oracle noise.
//~ run
//~ expect: 16
//~ expect: PASS L15-001 native-file-bytes-farmland-modular-steps-print complete no-eval-or-driver-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    bytecap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import bytecap/file_bytes
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day2-l15-native") {
    bytecap.file_bytes:file-bytes -> file-bytes
    day1cap.print_int:print-int -> print-int
}

tor day2-source { } -> string
day2-source -> "capture(farm) {\n    position: 0\n    total: 0\n    diff: 0\n}\n\nfile-bytes()\n! byte b |> for(0..1)\n    ! each i |> switch()\n        | [b == 114] |> captured {\n            farm.diff: 0 - farm.position\n        }\n        | [b == 111] |> captured {\n            farm.diff: 1 - farm.position\n        }\n        | [b == 121] |> captured {\n            farm.diff: 2 - farm.position\n        }\n        | [b == 103] |> captured {\n            farm.diff: 3 - farm.position\n        }\n        | [b == 98] |> captured {\n            farm.diff: 4 - farm.position\n        }\n        | [b == 118] |> captured {\n            farm.diff: 5 - farm.position\n        }\n    | done |> switch()\n        | [farm.diff == 0] |> captured {\n            farm.total: farm.total + 6\n        }\n        | [0 > farm.diff] |> captured {\n            farm.total: farm.total + farm.diff + 6\n            farm.position: farm.position + farm.diff\n        }\n        | default |> captured {\n            farm.total: farm.total + farm.diff\n            farm.position: farm.position + farm.diff\n        }\n| done n |> print-int(value: farm.total)\n| failed f |> print-int(value: f)"

day2-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day2-l15-native"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L15-001 native-file-bytes-farmland-modular-steps-print complete no-eval-or-driver-failure")
    | else |> std/io:print.ln("RED L15-001 driver-parse-eval-or-completion-failure complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} invn0={{ r.invocationnodes[0]:d }} invc0={{ r.invocationcaps[0]:d }} inva0={{ r.invocationactivations[0]:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} guards={{ l.guardcount:d }} writes={{ l.writecount:d }} refusal={{ l.refusalcount:d }}")
