// L03-U32-WRAPPING — oracle for u32-width modular arithmetic as a
// PROGRAM-LEVEL discipline composed from the already-ruled i64 evidence
// plane operators, through the FULL pipeline: real Aburo source text,
// parse → lower → driver → membrane → evaluator → host-visible print-int
// evidence. This is the Day 4 (MD5) semantics gate. Design evolution in
// capabilities/execution-red/evaluator-state-arithmetic-design.md Q3
// (u32-width section, lane u32-wrapping): modular reduction mod 2^32 is the
// explicit mask `& 4294967295`, reduction may be deferred across additions
// within i64 headroom because reduction is a ring homomorphism, rotation is
// shift/or/mask composition over the logical right shift, and bitwise NOT
// inside the width is `x ^ 4294967295`. NO new operators, NO new spellings,
// NO evaluator width simulation: i64 overflow stays loud class 7 exactly
// where the composition's headroom ends, which U32-006 and U32-007 pin.
//
// Oracle-reference values were computed host-side with an independent
// Python MD5 round implementation BEFORE the first compile (evidence, not
// hardcoded puzzle output — these are modular-arithmetic pins, and the MD5
// round-zero pin uses the public MD5 IV and first constant, not any puzzle
// input):
//   (4294967295 + 1) & mask == 0; (4294967290 + 10) & mask == 4
//   4000000000+3900000000+3800000000+3700000000 once-masked == step-masked
//     == 2515098112
//   rotl32(0x12345678, 7) == 439041033; rotl32(0x80000001, 3) == 12
//   F(IVb, IVc, IVd) direct == optimized == 2562383102
//   MD5 round zero on the empty-message block: newa == 2770347892
//   4294967295 * 4294967295 overflows i64 BEFORE any mask — class 7, the
//   honest edge of the composition width.
//
// Red-first evidence, measured verbatim on the first compile this lane:
// U32-004 RED r1=0 r2=0 evalf=0 and U32-005 RED r1=1474559135 — both probes
// originally seeded multiple capture fields with non-zero literals, and the
// documented slice boundary (src/lowering.k:703: only the FIRST seed field
// of each capture carries staterootseedexprs) meant every later field read
// back as its zero-initialized cell. 1474559135 is bit-exactly the round-zero
// result with a seeded and b/c/d zeroed — the arithmetic was correct over
// wrong inputs, which is precisely the failure shape loud evidence exists
// to expose. The fix is in the ORACLE, not the evaluator: multi-field
// seeding is documented evaluator-surface pressure, so the IV is now
// established through ordinary capture writes (the ruled L02 path every
// prior oracle uses). U32-001/002/003/006/007 passed unchanged on both
// compiles — the composition law itself was never red.
//
// Red-first posture honestly reported: unlike BITWISE (authored before the
// itemizer admitted the spellings), every operator spelled here was already
// admitted and ruled on main at 3942a11. What was UNVERIFIED before this
// oracle is the composition law itself — that masking, deferred reduction,
// rotation composition, and NOT-via-XOR produce correct u32 modular
// arithmetic through the real pipeline, and that the headroom edge fails
// loud rather than wrapping. The oracle pins the license; these expects
// must not be weakened.
//
// Receipt indexing: input-lines completion receipt (done payload 900) is
// receipt row 0 in every probe; print-int echo receipts start at index 1.
//~ run
//~ expect: PASS U32-001 wrap-add-basics receipts0,4,2000000000 complete-no-failure
//~ expect: PASS U32-002 deferred-mask-ring-license once2515098112-step2515098112 complete-no-failure
//~ expect: PASS U32-003 rotation-u32-width receipts439041033,12 complete-no-failure
//~ expect: PASS U32-004 not-via-xor-and-md5-f-identity receipts2562383102,2562383102 complete-no-failure
//~ expect: PASS U32-005 md5-round-zero-microcosm receipt2770347892 complete-no-failure
//~ expect: PASS U32-006 i64-overflow-still-loud class7 exactly-one-failure
//~ expect: PASS U32-007 u32-product-headroom-edge-loud class7 exactly-one-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    effectfixture: {{ ENTRY }}/../effect-fixtures
    hostcap: {{ ENTRY }}
}

import aburo/driver
import effectfixture/input_lines_13
import hostcap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day1-u32-probe") {
    effectfixture.input_lines_13:input-lines -> input-lines
    hostcap.print_int:print-int -> print-int
}

// U32-001 — wrapping addition is explicit masking. The mask idiom over
// operands already inside [0, 2^32) implements exact mod-2^32 addition:
// (2^32 - 1) + 1 wraps to 0, (2^32 - 6) + 10 wraps to 4, and an in-width
// sum passes through unchanged. The i64 plane never overflows because the
// unmasked sums are below 2^33.
aburo/driver:run(source: "capture(acc) {\n    w0: 0\n    w1: 0\n    w2: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.w0: (4294967295 + 1) & 4294967295\n    acc.w1: (4294967290 + 10) & 4294967295\n    acc.w2: (1000000000 + 1000000000) & 4294967295\n}\n| done n |> print-int(value: acc.w0): x1 |> print-int(value: acc.w1): x2 |> print-int(value: acc.w2)\n", scope: "aoc-day1-u32-probe"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 4 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 0 and r.receiptplainints[2] == 4 and r.receiptplainints[3] == 2000000000)
    | then |> std/io:print.ln("PASS U32-001 wrap-add-basics receipts0,4,2000000000 complete-no-failure")
    | else |> std/io:print.ln("RED U32-001 wrap-add-evidence-wrong evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} inv={{ r.invocationcount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }} r2={{ r.receiptplainints[2]:d }} r3={{ r.receiptplainints[3]:d }}")

// U32-002 — the deferred-reduction license. Reduction mod 2^32 is a ring
// homomorphism, so masking ONCE after a chain of additions is exactly the
// step-masked accumulation, provided the unmasked partial sums stay inside
// i64. Four near-width values sum to 15400000000000 unmasked — far above
// 2^32, far below 2^63. Once-masked in one expression vs step-masked across
// sequential update blocks (each block reads the previous block's cell, the
// ruled snapshot composition) must agree bit-exactly: 2515098112 twice.
aburo/driver:run(source: "capture(acc) {\n    once: 0\n    s1: 0\n    s2: 0\n    s3: 0\n    s4: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.once: (4000000000 + 3900000000 + 3800000000 + 3700000000) & 4294967295\n    acc.s1: (0 + 4000000000) & 4294967295\n} |> captured {\n    acc.s2: (acc.s1 + 3900000000) & 4294967295\n} |> captured {\n    acc.s3: (acc.s2 + 3800000000) & 4294967295\n} |> captured {\n    acc.s4: (acc.s3 + 3700000000) & 4294967295\n}\n| done n |> print-int(value: acc.once): x1 |> print-int(value: acc.s4)\n", scope: "aoc-day1-u32-probe"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 3 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 2515098112 and r.receiptplainints[2] == 2515098112)
    | then |> std/io:print.ln("PASS U32-002 deferred-mask-ring-license once2515098112-step2515098112 complete-no-failure")
    | else |> std/io:print.ln("RED U32-002 ring-license-evidence-wrong evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} inv={{ r.invocationcount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }} r2={{ r.receiptplainints[2]:d }}")

// U32-003 — 32-bit left rotation as shift/or/mask composition over the
// ruled logical right shift. x is in [0, 2^32) before the composition, so
// the high bits of x << s are exactly the wrapped rotation bits and the
// final mask discards everything above bit 31. rotl32(0x12345678, 7) is
// 439041033; rotl32(0x80000001, 3) is 12 — the second pin carries bit 31
// around to bit 2, the case an arithmetic right shift would destroy.
aburo/driver:run(source: "capture(acc) {\n    r1: 0\n    r2: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.r1: ((305419896 << 7) | (305419896 >> 25)) & 4294967295\n    acc.r2: ((2147483649 << 3) | (2147483649 >> 29)) & 4294967295\n}\n| done n |> print-int(value: acc.r1): x1 |> print-int(value: acc.r2)\n", scope: "aoc-day1-u32-probe"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 3 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 439041033 and r.receiptplainints[2] == 12)
    | then |> std/io:print.ln("PASS U32-003 rotation-u32-width receipts439041033,12 complete-no-failure")
    | else |> std/io:print.ln("RED U32-003 rotation-evidence-wrong evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} inv={{ r.invocationcount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }} r2={{ r.receiptplainints[2]:d }}")

// U32-004 — bitwise NOT inside the width is x ^ 4294967295 (the complement
// in exactly the low 32 bits; high bits of an in-width operand are zero, so
// the XOR cannot manufacture out-of-width bits). The MD5 round-one boolean
// function F(b,c,d) = (b & c) | ((NOT b) & d) over the MD5 IV values is
// 2562383102, and the standard optimized form d ^ (b & (c ^ d)) — one fewer
// operation, the form real MD5 implementations use — must agree exactly.
aburo/driver:run(source: "capture(iv) {\n    b: 0\n    c: 0\n    d: 0\n}\n\ncapture(acc) {\n    fdirect: 0\n    fopt: 0\n}\n\ninput-lines()\n! line l |> captured {\n    iv.b: 4023233417\n    iv.c: 2562383102\n    iv.d: 271733878\n} |> captured {\n    acc.fdirect: (iv.b & iv.c) | ((iv.b ^ 4294967295) & iv.d)\n    acc.fopt: iv.d ^ (iv.b & (iv.c ^ iv.d))\n}\n| done n |> print-int(value: acc.fdirect): x1 |> print-int(value: acc.fopt)\n", scope: "aoc-day1-u32-probe"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 3 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 2562383102 and r.receiptplainints[2] == 2562383102)
    | then |> std/io:print.ln("PASS U32-004 not-via-xor-and-md5-f-identity receipts2562383102,2562383102 complete-no-failure")
    | else |> std/io:print.ln("RED U32-004 f-identity-evidence-wrong evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} inv={{ r.invocationcount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }} r2={{ r.receiptplainints[2]:d }}")

// U32-005 — MD5 round zero microcosm, the exact compression shape: state
// words seeded at the IV, message word M0 = 128 (the empty message's
// padding byte in little-endian word zero), round constant T0 = 3614090360,
// shift 7. newa = (b + rotl32((a + F + M0 + T0) & mask, 7)) & mask. The
// deferral license applies inside one round: the four addends are each in
// width so one mask after the addition chain is exact. Chained update
// blocks sequence the intermediates honestly (snapshot semantics: each
// block reads the previous block's cells). Host-computed reference:
// F = 2562383102, sum-masked = 3614090487, rot = 3042081771,
// newa = 2770347892. Only newa prints; the intermediates are pinned by
// transit.
aburo/driver:run(source: "capture(iv) {\n    a: 0\n    b: 0\n    c: 0\n    d: 0\n}\n\ncapture(r) {\n    f: 0\n    sum: 0\n    rot: 0\n    newa: 0\n}\n\ninput-lines()\n! line l |> captured {\n    iv.a: 1732584193\n    iv.b: 4023233417\n    iv.c: 2562383102\n    iv.d: 271733878\n} |> captured {\n    r.f: iv.d ^ (iv.b & (iv.c ^ iv.d))\n} |> captured {\n    r.sum: (iv.a + r.f + 128 + 3614090360) & 4294967295\n} |> captured {\n    r.rot: ((r.sum << 7) | (r.sum >> 25)) & 4294967295\n} |> captured {\n    r.newa: (iv.b + r.rot) & 4294967295\n}\n| done n |> print-int(value: r.newa)\n", scope: "aoc-day1-u32-probe"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 2 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 2770347892)
    | then |> std/io:print.ln("PASS U32-005 md5-round-zero-microcosm receipt2770347892 complete-no-failure")
    | else |> std/io:print.ln("RED U32-005 round-zero-evidence-wrong evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} inv={{ r.invocationcount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }}")

// U32-006 — the plane did NOT become wrapping. Raw i64 addition overflow
// with no mask anywhere is still loud class 7, exactly one failure row.
// This is the negative control proving the u32 discipline is the program's
// own explicit arithmetic and not a silent evaluator mode: nothing wrapped,
// nothing saturated, no partial result escaped.
aburo/driver:run(source: "capture(acc) {\n    q: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.q: 9223372036854775807 + 1\n}\n| done n |> print-int(value: acc.q)\n", scope: "aoc-day1-u32-probe"): r
|> if(r.parseverdict == 0 and r.evalfailurecount == 1 and r.evalfailureclasses[0] == 7)
    | then |> std/io:print.ln("PASS U32-006 i64-overflow-still-loud class7 exactly-one-failure")
    | else |> std/io:print.ln("RED U32-006 overflow-control-evidence-wrong parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }}")

// U32-007 — the honest headroom edge of the composition width. The product
// of two full-width u32 values (4294967295 * 4294967295 ≈ 1.8e19) exceeds
// i64 max BEFORE any mask can reduce it, so true mod-2^32 multiplication of
// full-width operands is NOT expressible in this plane: the failure is loud
// class 7, never a wrapped product. MD5 does not multiply — but any future
// u32 multiplication surface is a Lars value-model ruling, exactly as the
// design's narrowing section pins. This probe pins the edge so no lane
// mistakes the addition/rotation license for a general width simulation.
aburo/driver:run(source: "capture(acc) {\n    q: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.q: (4294967295 * 4294967295) & 4294967295\n}\n| done n |> print-int(value: acc.q)\n", scope: "aoc-day1-u32-probe"): r
|> if(r.parseverdict == 0 and r.evalfailurecount == 1 and r.evalfailureclasses[0] == 7)
    | then |> std/io:print.ln("PASS U32-007 u32-product-headroom-edge-loud class7 exactly-one-failure")
    | else |> std/io:print.ln("RED U32-007 product-edge-evidence-wrong parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }}")
