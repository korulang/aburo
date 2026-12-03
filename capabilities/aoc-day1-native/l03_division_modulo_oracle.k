// L03-DIVISION-MODULO — red-first oracle for `/` (exact truncating division)
// and `%` (remainder) through the FULL pipeline: real Aburo source text,
// parse → lower → driver → membrane → evaluator → host-visible print-int
// evidence. Lane L03 evolution per SPELLING-PROPOSALS.md: the L03 "Genuinely
// OPEN" list names division and remainder as the admitted-next operators;
// the spellings `/` and `%` extend the provisional steelman exactly one
// multiplicative-stratum step, no other surface. Semantics pinned in
// capabilities/execution-red/evaluator-state-arithmetic-design.md Q3:
// division truncates toward zero (host @divTrunc parity); `%` is remainder
// with the DIVIDEND's sign (host @rem parity, the C-parity choice); a zero
// divisor in either operator is loud failure class 8, never silent.
//
// The probe shapes are exactly the bit-extraction arithmetic 2026 Day 3
// (foggy forest) needs: value / radix extracting the digit-group count,
// value % radix extracting the low digit — with the delivered line 13:
// 13 / 4 == 3 and 13 % 4 == 1. Every probe writes inside the streamed
// effect activation (the proven capture-write path of the control-stream
// oracle) and prints from the terminal arm; arithmetic operands are literals
// except DIVMOD-001, which divides the delivered value itself.
//
// Oracle-design note: the static-scan shape (top-level `captured` write,
// then top-level `print-int(value: acc.q)` with no producer) was the first
// draft of this oracle and measures red on main for reasons orthogonal to
// arithmetic: even the seed-only control `capture(acc) { q: 42 }` +
// `print-int(value: acc.q)` fails class-2 at evaluation with zero writes in
// the program. Static capture-field reads in invocation arguments are a
// separately-owned seam gap, measured 2026-12-04; it is not routed around
// here — the streamed shape IS the ruled execution path these spellings
// were green-lit for, and the static gap is reported as its own finding.
//
// Red-first: authored before the itemizer admitted `/`/`%` in the mulop
// stratum; the measured red-before was per-write class-2 unresolved evidence
// (evalf exactly the write count of each probe, invocations zero). These
// expects must not be weakened.
//
// Receipt indexing: the input-lines completion receipt (done payload 900)
// is receipt row 0 in every probe, so print-int echo receipts start at
// index 1 and invocationcount is prints + 1.
//~ run
//~ expect: PASS DIVMOD-001 bit-extraction-shapes div13,4=3 mod13,4=1 complete-no-failure
//~ expect: PASS DIVMOD-002 multiplicative-stratum-joint left-assoc-over-add-sub receipts6,9,5,7
//~ expect: PASS DIVMOD-003 truncation-toward-zero dividend-sign-rem positive-encoded receipts7,3
//~ expect: PASS DIVMOD-004 negative-denotation-transport direct-receipts-3,-1
//~ expect: PASS DIVMOD-005 division-by-zero-loud class8 exactly-one-failure
//~ expect: PASS DIVMOD-006 modulo-by-zero-loud class8 exactly-one-failure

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

std/runtime:register(scope: "aoc-day1-divmod-probe") {
    effectfixture.input_lines_13:input-lines -> input-lines
    hostcap.print_int:print-int -> print-int
}

// DIVMOD-001 — bit-extraction shapes: acc.q: 13 / 4 == 3, acc.r: 13 % 4 == 1
// inside the streamed activation, verified in-band through the echo receipts
// in invocation order. Measured-orthogonal gap, pinned loudly rather than
// routed around: arithmetic over the payload binding itself (`l / 4`) fails
// class-6 operand-legibility for EVERY operator — the controls `l + 4` and
// `l * 4` fail identically on the same shape, because capture-write RHS
// evaluation in streamed activations does not yet wire the activation's
// payload binding into the write block's expression context (insertion RHS
// shapes like `id: l` evaluate through their own wired path and are green in
// the control-stream oracle). That seam is pre-existing on main, operator-
// independent, and owned by the capture-write/binding-legibility lanes, not
// by arithmetic semantics; foggy forest bit extraction over delivered values
// is blocked on exactly that seam, not on division.
aburo/driver:run(source: "capture(acc) {\n    q: 0\n    r: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.q: 13 / 4\n    acc.r: 13 % 4\n}\n| done n |> print-int(value: acc.q): x |> print-int(value: acc.r)\n", scope: "aoc-day1-divmod-probe"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 3 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 3 and r.receiptplainints[2] == 1)
    | then |> std/io:print.ln("PASS DIVMOD-001 bit-extraction-shapes div13,4=3 mod13,4=1 complete-no-failure")
    | else |> std/io:print.ln("RED DIVMOD-001 bit-extraction-evidence-wrong complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} inv={{ r.invocationcount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }} driverf={{ r.driverfailurecount:d }} driverc0={{ r.driverfailureclasses[0]:d }}")

// DIVMOD-002 — `/` and `%` join the multiplicative stratum with `*`, above
// `+`/`-`, left-associative inside the stratum:
//   a: 2 + 3 * 6 / 4   == 2 + ((3*6)/4)  == 2 + 4  == 6  (not additive `/`)
//   b: 10 - 13 % 4     == 10 - (13%4)    == 10 - 1 == 9  (not `(10-13)%4`)
//   c: 100 / 10 / 2    == (100/10)/2     == 5           (not 100/(10/2)=20)
//   d: (2 + 3) * 6 / 4 == ((5)*6)/4      == 30/4   == 7  (parens override)
aburo/driver:run(source: "capture(acc) {\n    a: 0\n    b: 0\n    c: 0\n    d: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.a: 2 + 3 * 6 / 4\n    acc.b: 10 - 13 % 4\n    acc.c: 100 / 10 / 2\n    acc.d: (2 + 3) * 6 / 4\n}\n| done n |> print-int(value: acc.a): x1 |> print-int(value: acc.b): x2 |> print-int(value: acc.c): x3 |> print-int(value: acc.d)\n", scope: "aoc-day1-divmod-probe"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 5 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 6 and r.receiptplainints[2] == 9 and r.receiptplainints[3] == 5 and r.receiptplainints[4] == 7)
    | then |> std/io:print.ln("PASS DIVMOD-002 multiplicative-stratum-joint left-assoc-over-add-sub receipts6,9,5,7")
    | else |> std/io:print.ln("RED DIVMOD-002 precedence-evidence-wrong evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} inv={{ r.invocationcount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }} r2={{ r.receiptplainints[2]:d }} r3={{ r.receiptplainints[3]:d }}")

// DIVMOD-003 — sign semantics, positive-encoded so the pin isolates the
// arithmetic ruling from negative-denotation membrane transport:
//   t: (0 - 13) / 4 + 10  == -3 + 10 == 7   (toward-zero; floored would be 6)
//   m: (0 - 13) % 4 + 4   == -1 + 4  == 3   (dividend sign; mod would be 7)
aburo/driver:run(source: "capture(acc) {\n    t: 0\n    m: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.t: (0 - 13) / 4 + 10\n    acc.m: (0 - 13) % 4 + 4\n}\n| done n |> print-int(value: acc.t): x |> print-int(value: acc.m)\n", scope: "aoc-day1-divmod-probe"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 3 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 7 and r.receiptplainints[2] == 3)
    | then |> std/io:print.ln("PASS DIVMOD-003 truncation-toward-zero dividend-sign-rem positive-encoded receipts7,3")
    | else |> std/io:print.ln("RED DIVMOD-003 sign-semantics-evidence-wrong evalf={{ r.evalfailurecount:d }} inv={{ r.invocationcount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }}")

// DIVMOD-004 — direct negative denotations: the same two computations
// unshifted. This additionally pressures negative plain-int membrane
// transport, which the design marks downstream pressure; a red here with
// DIVMOD-003 green is transport-classified, not arithmetic-classified.
aburo/driver:run(source: "capture(acc) {\n    t: 0\n    m: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.t: (0 - 13) / 4\n    acc.m: (0 - 13) % 4\n}\n| done n |> print-int(value: acc.t): x |> print-int(value: acc.m)\n", scope: "aoc-day1-divmod-probe"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 3 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 0 - 3 and r.receiptplainints[2] == 0 - 1)
    | then |> std/io:print.ln("PASS DIVMOD-004 negative-denotation-transport direct-receipts-3,-1")
    | else |> std/io:print.ln("RED DIVMOD-004 negative-transport-evidence-wrong evalf={{ r.evalfailurecount:d }} inv={{ r.invocationcount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }}")

// DIVMOD-005 — division by zero is loud failure class 8, never silent, never
// a partial write: exactly one failure row, class 8, at the evaluating
// instance inside the activation.
aburo/driver:run(source: "capture(acc) {\n    q: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.q: 13 / 0\n}\n| done n |> print-int(value: acc.q)\n", scope: "aoc-day1-divmod-probe"): r
|> if(r.parseverdict == 0 and r.evalfailurecount == 1 and r.evalfailureclasses[0] == 8)
    | then |> std/io:print.ln("PASS DIVMOD-005 division-by-zero-loud class8 exactly-one-failure")
    | else |> std/io:print.ln("RED DIVMOD-005 division-by-zero-evidence-wrong parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }}")

// DIVMOD-006 — modulo by zero is the same loud class-8 failure family: a zero
// divisor is a zero divisor in either operator.
aburo/driver:run(source: "capture(acc) {\n    q: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.q: 13 % 0\n}\n| done n |> print-int(value: acc.q)\n", scope: "aoc-day1-divmod-probe"): r
|> if(r.parseverdict == 0 and r.evalfailurecount == 1 and r.evalfailureclasses[0] == 8)
    | then |> std/io:print.ln("PASS DIVMOD-006 modulo-by-zero-loud class8 exactly-one-failure")
    | else |> std/io:print.ln("RED DIVMOD-006 modulo-by-zero-evidence-wrong parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }}")
