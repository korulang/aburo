// AOC2015-DAY2-NATIVE — both-parts vertical oracle. The checked-in Koru
// regression inputs are measured sample corpora, not the thousand-line
// personal puzzle input: part one and part two each contain exactly the two
// lines `2x3x4` and `1x1x10` plus trailing LF, their input files are
// byte-identical (sha256 8d395c1dcc2d77459dde1c5691160ad50af5eba406486b0c5b70f294b26ee32a),
// and their pinned answers are 101 paper and 48 ribbon. One honest dimension
// stream therefore serves both parts in one driver run.
//
// Delivery-contract ruling for this lane: the host emits each dimension as
// its own independent plain-int delivery (L, W, H, then the next present's
// L, ...), not a packed triple. That is the honest stream shape: effect
// deliveries are independent emissions, and correlation across them is
// application state, so the Aburo program owns present assembly through a
// capture-held slot counter for positions 0/1/2. The fixture owns only file
// framing and decimal triple decoding — the same sanctioned input-mechanics
// class as decimal line decoding. Every dimension correlation, pairwise
// product/sum, comparison, accumulation, smallest-face selection, paper
// calculation, ribbon calculation, and answer selection below is Aburo
// source text.
//
// Capture-only comparison shape. While W arrives, the program stores lw and
// l+w once. The `done` half of the same one-iteration control then uses the
// first-true decision list in order: finalization guards are inert before a
// minimum exists; the slot-1 guard consumes the first-delivery scan; and
// the remaining comparison selects m = min(l,w) exactly when the second
// dimension has completed. Positive dimensions make the larger of wh and hl
// irrelevant: if m is the smaller of w and l, then h*m is the smaller of
// those two faces, so the smallest face of the whole box is always the
// smaller of lw and h*m. Because the dimensions are positive, that same face
// also has the smallest semi-perimeter; one comparison serves both parts.
//
// On the H delivery the default assembly branch computes hm = h*m, adds the
// orientation-independent surface/volume terms once, and the final decision
// adds either hm plus 2*(h+m) or lw plus 2*(l+w). The guards multiply the
// integer difference by m. Before the second-dimension comparison, m is
// still zero and both finalization guards are inert; after selection m is
// positive because well-formed dimensions are positive. The complement
// guard adds one before multiplication: for integers, x <= 0 exactly when
// 1 - x > 0. Finalization resets m and slot to zero, so every present is
// complete on its H delivery and no terminal flush or pending-copy pipeline
// is needed. This supports any well-formed stream whose length is a
// multiple of three; the fixture emits malformed input as `failed` instead.
//
// The implementation shape is also fixed-width lowering evidence: repeated
// products and sums are stored once in capture fields rather than expanded
// anew in every branch. The chained terminal print names the first result
// disposition (`: x`) under the pinned pipe doctrine and emits paper then
// ribbon in that order.
//~ run
//~ expect: 101
//~ expect: 48
//~ expect: PASS DAYTWO-BOTH native-dimension-stream-capture-assembly chained-terminal-print complete no-eval-or-driver-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    effectfixture: {{ ENTRY }}/../effect-fixtures
    day1cap: {{ ENTRY }}/../aoc2015-day1-native
}

import aburo/driver
import aburo/lowering
import effectfixture/input_dimensions_aoc2015_day2
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc2015-day2-native") {
    effectfixture.input_dimensions_aoc2015_day2:input-dimensions -> input-dimensions
    day1cap.print_int:print-int -> print-int
}

tor day2-source { } -> string
day2-source -> "capture(box) {\n    l: 0\n    w: 0\n    lw: 0\n    lsum: 0\n    m: 0\n    hm: 0\n    slot: 0\n    paper: 0\n    ribbon: 0\n}\n\ninput-dimensions()\n! dimension d |> for(0..1)\n    ! each i |> switch()\n        | [box.slot == 0] |> captured {\n            box.l: d\n            box.slot: 1\n        }\n        | [box.slot == 1] |> captured {\n            box.w: d\n            box.lw: box.l * d\n            box.lsum: box.l + d\n            box.slot: 2\n        }\n        | default |> captured {\n            box.hm: d * box.m\n            box.paper: box.paper + 2 * box.lw + 2 * d * box.lsum\n            box.ribbon: box.ribbon + box.lw * d\n        }\n    | done |> switch()\n        | [(box.lw - box.hm) * box.m > 0] |> captured {\n            box.paper: box.paper + box.hm\n            box.ribbon: box.ribbon + 2 * (d + box.m)\n            box.m: 0\n            box.slot: 0\n        }\n        | [(1 + box.hm - box.lw) * box.m > 0] |> captured {\n            box.paper: box.paper + box.lw\n            box.ribbon: box.ribbon + 2 * box.lsum\n            box.m: 0\n            box.slot: 0\n        }\n        | [box.slot == 1] |> captured {\n            box.slot: 1\n        }\n        | [box.l > box.w] |> captured {\n            box.m: box.w\n        }\n        | default |> captured {\n            box.m: box.l\n        }\n| done n |> print-int(value: box.paper): x |> print-int(value: box.ribbon)\n| failed f |> print-int(value: f)"

day2-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc2015-day2-native"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS DAYTWO-BOTH native-dimension-stream-capture-assembly chained-terminal-print complete no-eval-or-driver-failure")
    | else |> std/io:print.ln("RED DAYTWO-BOTH driver-evidence complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} evaln0={{ r.evalfailurenodes[0]:d }} driverf={{ r.driverfailurecount:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} exprs={{ l.exprcount:d }} guards={{ l.guardcount:d }} writes={{ l.writecount:d }} refusal={{ l.refusalcount:d }}")
