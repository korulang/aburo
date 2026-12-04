// AOC-DAY4-L27-MD5-COMPRESSION — the single-block MD5 compression vertical,
// next step toward AoC 2015 Day 4 after the u32-wrapping ruling pinned round
// zero (main b292a93). The full 64-round MD5 compression of the empty input —
// single padding block, M0 = 128 little-endian, M1..M15 zero — runs as ONE
// flat bounded-for of 64 iterations through the real pipeline: parse -> lower
// -> driver -> membrane -> evaluator -> print-int host-visible decimal
// evidence. Readiness analysis in
// capabilities/aoc-day1-native/MD5-READINESS.md: every budget this program
// needs was pre-measured as admitted; this oracle is the measurement. No
// evaluator, lowering, parser, or driver source is edited in this lane.
//
// Oracle-reference values computed host-side with an independent Python MD5
// compression implementation BEFORE the first compile (evidence pins, public
// test-vector material — MD5("") is d41d8cd98f00b204e9800998ecf8427e): the
// four post-feed-forward digest words as decimal integers are 3649838548 (A),
// 78774415 (B), 2550759657 (C), 2118318316 (D). T-table literals, shift packs,
// boolean-function optimized forms, rotation direction, and the extraction
// arithmetic were all verified against that reference host-side before
// authoring.
//
// Carriage shapes, each itemized honestly:
//
//   T-table: 64 irrational-derived constants cannot be computed (no float
//   surface). They are carried as 32 packed i64 literals — each literal two
//   u32 constants, low in bits 0..31, high in bits 32..63, spelled as signed
//   two's-complement decimal (negative literals spell directly per the
//   itemizer literal production). Sixteen store rows x two fields, four
//   constants per row, preloaded by sixteen chained insert nodes in the
//   single streaming line activation — insert nodes are capped at [16]
//   statically (measured: a 17th insert panics the lowering host with index
//   out of bounds rather than refusing cleanly — a pressure note for the
//   toolchain, routed around here exactly by the packing density the
//   readiness doc prescribed). Extraction in-loop: row = i/4, field weighted
//   by (i/2)&1, halfword by shift of (i&1)*32 over the ruled logical right
//   shift, mask 4294967295 — bit-exact for negative packed values because
//   the logical shift and bitwise-and operate on the two's-complement bit
//   pattern the packing constructed.
//
//   Message schedule: k is arithmetic per group of 16 (k = i, (5i+1)%16,
//   (3i+5)%16, (7i)%16, mod-16 as & 15 over positive operands), selected
//   branchlessly by group-indicator weights w0..w3 (the zero-equality
//   quotient 1/((g-n)^2+1) ruled in day15/day24). The padded empty block is
//   M0 = 128 with all other words zero, so the scheduled message word is the
//   arithmetic select (1/((k*k)+1))*128 — the real padding block marshalled
//   arithmetically, not an answer constant: the schedule index arithmetic is
//   exercised every round and any k-selection defect moves the digest.
//
//   Shift amounts: the four-value cycles per group are packed five bits per
//   shift into one literal per group (738695, 669989, 770404, 703814),
//   branchlessly selected by the same group weights and extracted by
//   (p >> ((i&3)*5)) & 31.
//
//   Round boolean function: F/G/H/I in their standard optimized forms
//   (verified against the spec forms host-side), all four computed and
//   branchlessly selected by group weight — no nested control anywhere; the
//   loop body is one flat switch-default chain of snapshot-sequenced captured
//   blocks, the day24 shape.
//
//   State rotation and feed-forward: the terminal rotation at i == 63 folds
//   the IV addition into the rotation writes, gated branchlessly by the
//   i == 63 indicator — st.a: (st.d + (1732584193 * last)) & mask and
//   symmetrically — because no pinned control surface chains capture writes
//   or expression arguments after a loop-done (measured red this lane: both
//   shapes silently route nothing, invocations never fire, complete=1 with
//   zero failure evidence — a loudness gap in the slice worth a ruling, not
//   a lane workaround). In rounds 0..62 the indicator is zero and the
//   rotation is pure; at round 63 each rotated word receives exactly its own
//   IV addition, which is precisely the MD5 feed-forward since the
//   compression input is the IV itself. The digest words are then plain
//   capture leaves for print-int off loop-done — the proven terminal shape.
//
// Red-first evidence, measured verbatim this lane:
//   first compile — driver failure class 7 (expression-plane incompleteness)
//   at 283 static expression rows over the [256] budget, invocations zero;
//   the feed-forward latch design there cost ~59 rows in four latch writes
//   and was replaced by the rotation-folded form above, and (0 - X) negative
//   spellings were replaced by direct negative literals. The expects below
//   pin correct evidence and must not be weakened.
//
// Receipt indexing: input-line-one completion receipt (done payload 900) is
// receipt row 0; print-int echo receipts are rows 1..4 in print order.
//~ run
//~ expect: 3649838548
//~ expect: 78774415
//~ expect: 2550759657
//~ expect: 2118318316
//~ expect: PASS L27-001 md5-single-block-compression digest-words-complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    hostcap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import hostcap/input_line_one
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day4-md5-compression") {
    hostcap.input_line_one:input-line-one -> input-line-one
    day1cap.print_int:print-int -> print-int
}

aburo/driver:run(source: "store(tt, capacity: 16) {\n    p0: i64\n    p1: i64\n}\n\ncapture(st) {\n    a: 0\n    b: 0\n    c: 0\n    d: 0\n}\n\ncapture(calc) {\n    g: 0\n    last: 0\n    w0: 0\n    w1: 0\n    w2: 0\n    w3: 0\n    k: 0\n    p: 0\n    f: 0\n    tp: 0\n    s: 0\n    t: 0\n    mv: 0\n    sum: 0\n    na: 0\n}\n\ninput-line-one()\n! line l |> captured {\n    st.a: 1732584193\n    st.b: 4023233417\n    st.c: 2562383102\n    st.d: 271733878\n} |> insert(tt) {\n    p0: -1673167152935689096\n    p1: -4486202131587501861\n} |> insert(tt) {\n    p0: 5154306186358296495\n    p1: -196305699394796013\n} |> insert(tt) {\n    p0: -8411325871259871016\n    p1: -8548720777317360719\n} |> insert(tt) {\n    p0: -173263707675029214\n    p1: 5310878801196565390\n} |> insert(tt) {\n    p0: -4593474528329456286\n    p1: -1605876683508917679\n} |> insert(tt) {\n    p0: 163277836800430173\n    p1: -1741771790815730047\n} |> insert(tt) {\n    p0: -4380023496321675802\n    p1: 4997329748768394631\n} |> insert(tt) {\n    p0: -220777568320362235\n    p1: -8274717208015338791\n} |> insert(tt) {\n    p0: -8686891168015173310\n    p1: -151653386417250014\n} |> insert(tt) {\n    p0: 5467035325194758724\n    p1: -4701832292589679776\n} |> insert(tt) {\n    p0: -1539905642207412538\n    p1: 326542883868848261\n} |> insert(tt) {\n    p0: -1811685212605329351\n    p1: -4274946953959015176\n} |> insert(tt) {\n    p0: 4839961777664500292\n    p1: -246677385023052889\n} |> insert(tt) {\n    p0: -8138905497427551805\n    p1: -8825826213215865731\n} |> insert(tt) {\n    p0: -131476437480210865\n    p1: 5622763520694240020\n} |> insert(tt) {\n    p0: -4811266938295320958\n    p1: -1475259207474752837\n}\n| done n |> for(0..64)\n    ! each i |> switch()\n        | default |> captured {\n            calc.g: i / 16\n            calc.last: 1 / (((i - 63) * (i - 63)) + 1)\n        } |> captured {\n            calc.w0: 1 / ((calc.g * calc.g) + 1)\n            calc.w1: 1 / (((calc.g - 1) * (calc.g - 1)) + 1)\n            calc.w2: 1 / (((calc.g - 2) * (calc.g - 2)) + 1)\n            calc.w3: 1 / (((calc.g - 3) * (calc.g - 3)) + 1)\n        } |> captured {\n            calc.k: ((i & 15) * calc.w0) + ((((5 * i) + 1) & 15) * calc.w1) + ((((3 * i) + 5) & 15) * calc.w2) + (((7 * i) & 15) * calc.w3)\n            calc.p: (738695 * calc.w0) + (669989 * calc.w1) + (770404 * calc.w2) + (703814 * calc.w3)\n        } |> captured {\n            calc.f: ((st.d ^ (st.b & (st.c ^ st.d))) * calc.w0) + ((st.c ^ (st.d & (st.b ^ st.c))) * calc.w1) + ((st.b ^ st.c ^ st.d) * calc.w2) + ((st.c ^ (st.b | (st.d ^ 4294967295))) * calc.w3)\n            calc.tp: (tt[i / 4].p0 * (1 - ((i / 2) & 1))) + (tt[i / 4].p1 * ((i / 2) & 1))\n        } |> captured {\n            calc.s: (calc.p >> ((i & 3) * 5)) & 31\n            calc.t: (calc.tp >> ((i & 1) * 32)) & 4294967295\n            calc.mv: (1 / ((calc.k * calc.k) + 1)) * 128\n        } |> captured {\n            calc.sum: (st.a + calc.f + calc.mv + calc.t) & 4294967295\n        } |> captured {\n            calc.na: (st.b + (((calc.sum << calc.s) | (calc.sum >> (32 - calc.s))) & 4294967295)) & 4294967295\n        } |> captured {\n            st.a: (st.d + (1732584193 * calc.last)) & 4294967295\n            st.d: (st.c + (271733878 * calc.last)) & 4294967295\n            st.c: (st.b + (2562383102 * calc.last)) & 4294967295\n            st.b: (calc.na + (4023233417 * calc.last)) & 4294967295\n        }\n    | done |> print-int(value: st.a): x1 |> print-int(value: st.b): x2 |> print-int(value: st.c): x3 |> print-int(value: st.d)", scope: "aoc-day4-md5-compression"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 3649838548 and r.receiptplainints[2] == 78774415 and r.receiptplainints[3] == 2550759657 and r.receiptplainints[4] == 2118318316)
    | then |> std/io:print.ln("PASS L27-001 md5-single-block-compression digest-words-complete-no-failure")
    | else |> std/io:print.ln("RED L27-001 md5-compression-evidence complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }} r2={{ r.receiptplainints[2]:d }} r3={{ r.receiptplainints[3]:d }} r4={{ r.receiptplainints[4]:d }}")
