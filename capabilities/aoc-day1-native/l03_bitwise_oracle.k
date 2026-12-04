// L03-BITWISE — red-first oracle for bitwise AND/OR/XOR and logical shifts
// through the FULL pipeline: real Aburo source text, parse → lower → driver →
// membrane → evaluator → host-visible print-int evidence. Lane evolution of
// the L03 arithmetic surface for the 2015 pass: Day 4 MD5, Day 6 grid bit
// manipulation, and Day 7 logic circuits all need these foundational integer
// bit semantics. Spellings are Lars-green-lit provisional steelman spellings:
// `&` bitwise AND, `|` bitwise OR, `^` bitwise XOR, `<<` shift left, `>>`
// shift right.
//
// Pipe-collision assessment, structural not aspirational: every admitted
// expression position in this slice is closed by a non-pipe delimiter or by
// end-of-line. Capture/store write RHS expressions end at the physical line;
// index expressions close at `]`; for-bounds close at `..`/`)`; guard
// comparison operands close at the comparison operator/`]`. No expression
// position is terminated by `|` or `|>`. Chain and arm pipes live in item
// and invocation structure outside the expression grammar. Therefore `|`
// inside an expression has exactly one reading in this grammar slice:
// bitwise OR. If a future surface admits invocation-chain tails after an
// expression on the same physical line, this is a Lars-ruling collision;
// this lane does not invent that surface.
//
// Semantics pinned in capabilities/execution-red/evaluator-state-arithmetic-
// design.md Q3: i64 two's-complement bit semantics; `>>` is LOGICAL right
// shift over the 64-bit representation (Zig signed `>>` is arithmetic, so
// the evaluator honestly shifts the u64 bitcast and bitcasts back); shift
// amounts outside 0..63 are loud failure class 13 before any host shift or
// narrowing cast executes. Left shift is bit semantics, not arithmetic
// multiplication: bits shifted out are gone, and shifting into the sign bit
// is representation, never overflow class 7.
//
// Red-first: authored before the itemizer admitted `&`/`|`/`^`/`<<`/`>>`.
// Measured red-before verbatim: every probe printed only zero rows and RED;
// parse stayed 0, evalfailurecount stayed 0, invocations still counted the
// print-int chain, and r1 was 0. The malformed field lines simply projected
// no writes, so terminal capture reads honestly printed the seed zeros —
// a distinct red shape from DIVMOD's class-2 shape, and not a failure-row
// absence bug. These expects must not be weakened.
//
// Receipt indexing: the input-lines completion receipt (done payload 900)
// is receipt row 0 in every probe, so print-int echo receipts start at
// index 1 and invocationcount is prints + 1.
//~ run
//~ expect: PASS BITWISE-001 and-xor-or-basics receipts8,6,14 complete-no-failure
//~ expect: PASS BITWISE-002 shifts-basics-sign-bit receipts16,16,MIN complete-no-failure
//~ expect: PASS BITWISE-003 precedence-strata receipts24,0,14,13,32 complete-no-failure
//~ expect: PASS BITWISE-004 twos-complement-logical-right receipts12,-13,logical-maxminus3
//~ expect: PASS BITWISE-005 rotation-composition md5-shape receipt8512
//~ expect: PASS BITWISE-006 shift-too-large-loud class13 exactly-one-failure
//~ expect: PASS BITWISE-007 negative-shift-loud class13 exactly-one-failure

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

std/runtime:register(scope: "aoc-day1-bitwise-probe") {
    effectfixture.input_lines_13:input-lines -> input-lines
    hostcap.print_int:print-int -> print-int
}

// BITWISE-001 — the foundational bit operations over positive integers:
// 12 & 10 == 8, 12 ^ 10 == 6, 12 | 10 == 14.
aburo/driver:run(source: "capture(acc) {\n    a: 0\n    x: 0\n    o: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.a: 12 & 10\n    acc.x: 12 ^ 10\n    acc.o: 12 | 10\n}\n| done n |> print-int(value: acc.a): x1 |> print-int(value: acc.x): x2 |> print-int(value: acc.o)\n", scope: "aoc-day1-bitwise-probe"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 4 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 8 and r.receiptplainints[2] == 6 and r.receiptplainints[3] == 14)
    | then |> std/io:print.ln("PASS BITWISE-001 and-xor-or-basics receipts8,6,14 complete-no-failure")
    | else |> std/io:print.ln("RED BITWISE-001 bit-basics-evidence-wrong complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} inv={{ r.invocationcount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }} driverf={{ r.driverfailurecount:d }} driverc0={{ r.driverfailureclasses[0]:d }}")

// BITWISE-002 — shifts: 1 << 4 == 16, 256 >> 4 == 16, and 1 << 63 is the
// i64 sign-bit representation MIN. The third pin is deliberate: left shift
// is bit movement, not checked multiplication, so reaching the sign bit is
// not overflow class 7.
aburo/driver:run(source: "capture(acc) {\n    l: 0\n    r: 0\n    s: 0\n}\n\ninput-lines()\n! line l0 |> captured {\n    acc.l: 1 << 4\n    acc.r: 256 >> 4\n    acc.s: 1 << 63\n}\n| done n |> print-int(value: acc.l): x1 |> print-int(value: acc.r): x2 |> print-int(value: acc.s)\n", scope: "aoc-day1-bitwise-probe"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 4 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 16 and r.receiptplainints[2] == 16 and r.receiptplainints[3] == 0 - 9223372036854775807 - 1)
    | then |> std/io:print.ln("PASS BITWISE-002 shifts-basics-sign-bit receipts16,16,MIN complete-no-failure")
    | else |> std/io:print.ln("RED BITWISE-002 shift-basics-evidence-wrong evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} inv={{ r.invocationcount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }} r2={{ r.receiptplainints[2]:d }} r3={{ r.receiptplainints[3]:d }}")

// BITWISE-003 — precedence strata, tightest to loosest after the existing
// multiplicative stratum: additive, shift, `&`, `^`, `|`. Parentheses still
// override; every row here is deliberately unparenthesized so the tree shape
// is the evidence.
//   a: 1 + 2 << 3       == (1 + 2) << 3       == 24
//   b: 12 & 10 + 6      == 12 & (10 + 6)      == 0
//   c: 12 & 7 ^ 10      == (12 & 7) ^ 10      == 14
//   d: 6 ^ 3 | 8        == (6 ^ 3) | 8        == 13
//   e: 1 << 4 + 1       == 1 << (4 + 1)       == 32
aburo/driver:run(source: "capture(acc) {\n    a: 0\n    b: 0\n    c: 0\n    d: 0\n    e: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.a: 1 + 2 << 3\n    acc.b: 12 & 10 + 6\n    acc.c: 12 & 7 ^ 10\n    acc.d: 6 ^ 3 | 8\n    acc.e: 1 << 4 + 1\n}\n| done n |> print-int(value: acc.a): x1 |> print-int(value: acc.b): x2 |> print-int(value: acc.c): x3 |> print-int(value: acc.d): x4 |> print-int(value: acc.e)\n", scope: "aoc-day1-bitwise-probe"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 6 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 24 and r.receiptplainints[2] == 0 and r.receiptplainints[3] == 14 and r.receiptplainints[4] == 13 and r.receiptplainints[5] == 32)
    | then |> std/io:print.ln("PASS BITWISE-003 precedence-strata receipts24,0,14,13,32 complete-no-failure")
    | else |> std/io:print.ln("RED BITWISE-003 precedence-evidence-wrong evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} inv={{ r.invocationcount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }} r2={{ r.receiptplainints[2]:d }} r3={{ r.receiptplainints[3]:d }} r4={{ r.receiptplainints[4]:d }}")

// BITWISE-004 — two's-complement representation and logical right shift:
//   (0 - 1) & 12 == 12       (all-ones mask)
//   (0 - 1) ^ 12 == -13      (bitwise complement of 12)
//   (0 - 8) >> 1 == 9223372036854775804
// The third value is the decisive logical-shift pin: Zig signed `>>` is
// arithmetic and would produce -4; logical shift over the u64 bit
// representation produces the positive high-bit-clear value.
aburo/driver:run(source: "capture(acc) {\n    n: 0\n    x: 0\n    r: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.n: (0 - 1) & 12\n    acc.x: (0 - 1) ^ 12\n    acc.r: (0 - 8) >> 1\n}\n| done n |> print-int(value: acc.n): x1 |> print-int(value: acc.x): x2 |> print-int(value: acc.r)\n", scope: "aoc-day1-bitwise-probe"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 4 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 12 and r.receiptplainints[2] == 0 - 13 and r.receiptplainints[3] == 9223372036854775804)
    | then |> std/io:print.ln("PASS BITWISE-004 twos-complement-logical-right receipts12,-13,logical-maxminus3")
    | else |> std/io:print.ln("RED BITWISE-004 representation-evidence-wrong evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} inv={{ r.invocationcount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }} r2={{ r.receiptplainints[2]:d }} r3={{ r.receiptplainints[3]:d }}")

// BITWISE-005 — MD5-style rotation composition over the 64-bit evidence
// representation. x is the bit pattern 0x8000000000000042, spelled honestly
// as MIN + 66 because source literals are non-negative; rotl7 is
// `(x << 7) | (x >> 57)`, and logical right shift carries the high bit down
// into bit 6. Expected bit result 0x2140 == 8512. This is the composition
// shape MD5 needs; Day 4's exact u32 width narrowing remains a separate
// value-model lane, not hidden here.
aburo/driver:run(source: "capture(acc) {\n    rot: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.rot: (((0 - 9223372036854775807 - 1) + 66) << 7) | (((0 - 9223372036854775807 - 1) + 66) >> 57)\n}\n| done n |> print-int(value: acc.rot)\n", scope: "aoc-day1-bitwise-probe"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 2 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 8512)
    | then |> std/io:print.ln("PASS BITWISE-005 rotation-composition md5-shape receipt8512")
    | else |> std/io:print.ln("RED BITWISE-005 rotation-evidence-wrong evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} inv={{ r.invocationcount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }}")

// BITWISE-006 — shift amount 64 is outside the representable u6 host shift
// amount and outside the ruled 0..63 bit positions. It is loud failure class
// 13 before the host operation or narrowing cast executes.
aburo/driver:run(source: "capture(acc) {\n    q: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.q: 1 << 64\n}\n| done n |> print-int(value: acc.q)\n", scope: "aoc-day1-bitwise-probe"): r
|> if(r.parseverdict == 0 and r.evalfailurecount == 1 and r.evalfailureclasses[0] == 13)
    | then |> std/io:print.ln("PASS BITWISE-006 shift-too-large-loud class13 exactly-one-failure")
    | else |> std/io:print.ln("RED BITWISE-006 shift-too-large-evidence-wrong parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }}")

// BITWISE-007 — a negative shift amount is the same failure family: no
// implicit modulo, no host trap, no zero default.
aburo/driver:run(source: "capture(acc) {\n    q: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.q: 1 >> (0 - 1)\n}\n| done n |> print-int(value: acc.q)\n", scope: "aoc-day1-bitwise-probe"): r
|> if(r.parseverdict == 0 and r.evalfailurecount == 1 and r.evalfailureclasses[0] == 13)
    | then |> std/io:print.ln("PASS BITWISE-007 negative-shift-loud class13 exactly-one-failure")
    | else |> std/io:print.ln("RED BITWISE-007 negative-shift-evidence-wrong parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }}")
