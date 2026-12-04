---
type: belief
id: frag-arithmetic-is-host-parity-loud-never-degraded
provenance: division/modulo arithmetic lane, evolved bitwise lane, evolved signed-literal lane, 2026-12-04
ts: 2026-12-04
tags: [aburo, evaluator, arithmetic, division, remainder, failure-evidence]
---

Arithmetic over the i64 evidence plane is host-parity semantics with loud
failure, never a degraded arithmetic. Every operator evaluates behind
guards so the machine operation only ever executes on inputs where its
result is exact; every input shape where no exact result exists is a
machine-readable failure row at the evaluating instance — overflow class
7, zero divisor class 8 — with no result denotation, no partial write,
and no silent continuation of the owning item.

The semantic choices are the hardware's choices, because the evidence
plane is compiled against the hardware and any other choice is a silent
disagreement with the host: division truncates toward zero
(`@divTrunc`: `(0 - 13) / 4` is `-3`, never floored `-4`); remainder
carries the dividend's sign (`@rem`, the C-parity choice: `(0 - 13) % 4`
is `-1`, never divisor-signed `3`). The two choices are one choice —
`a == (a / b) * b + a % b` holds for every nonzero divisor exactly
because both operators truncate the same way; mixing truncating division
with floored remainder would break the identity arithmetic users
reason with. The corner cases are pinned rather than inherited: `MIN /
-1` is overflow (class 7), `MIN % -1` is exactly 0 — no failure — and
both corners are answered before the host operation executes, because the
safety-checked backend would trap on them and a trap is not evidence.

A zero divisor is one failure fact in either operator. Class 8 means
"zero divisor in `/` or `%`" rather than multiplying a parallel class per
operator, because the failure rows record what happened — nothing — and
the failing operator is recoverable through the static node join into
lowering's expression rows.

Measured 2026-12-04 end-to-end in
`capabilities/aoc-day1-native/l03_division_modulo_oracle.k`: real Aburo
source text through parse, lowering, driver, membrane, and evaluation —
the bit-extraction shapes 2026 Day 3 needs (`13 / 4 == 3`, `13 % 4 ==
1`), multiplicative-stratum precedence joint with `*` above `+`/`-`,
left-associativity inside the stratum, both sign pins, and both
zero-divisor failure pins. Before the lane the same programs measured
class-2 unresolved evidence at evaluation — the grammar admitted nothing
after the first operand, so the write path never resolved.

Evolved the same day by the bitwise lane: bit composition and shifts are
also host-truth representation operations, never degraded arithmetic.
`&`, `|`, and `^` compose i64 two's-complement bits directly; `<<` is
bit movement rather than checked multiplication, so bits shifted out are
gone and `1 << 63` is MIN, never overflow class 7. `>>` is logical right
shift over the 64-bit representation — implemented as the honest u64
bitcast because host Zig signed `>>` is arithmetic (`-8 >> 1 == -4`).
Shift amounts outside `0..63` are not masked modulo the width: they are
loud failure class 13 before narrowing or execution. Masking would be a
different operation than written, the same species of silent lie as
wrapping arithmetic.

Measured end-to-end in
`capabilities/aoc-day1-native/l03_bitwise_oracle.k`: `12 & 10 == 8`,
`12 ^ 10 == 6`, `12 | 10 == 14`, `1 << 4 == 16`, `256 >> 4 == 16`,
`1 << 63 == MIN`, the additive/shift/AND/XOR/OR precedence strata,
two's-complement negative representation, logical-right evidence
`9223372036854775804`, the MD5-style rotation composition
`(x << 7) | (x >> 57) == 8512` for bit pattern `0x8000000000000042`,
and class-13 rows for shift amounts 64 and -1. Infix `|` is not ambiguous
in the admitted expression positions because none are pipe-terminated;
chain/arm pipes live outside expression grammar. A future same-line
expression-to-chain surface would require a separate Lars ruling.

Evolved the same day by the AoC 2015 Day 9 lane: signed integer literals are
part of the same host-parity evidence plane. When the expression lexer admits
a leading minus as part of an integer literal leaf, that minus is sign
evidence, never a digit. Evaluation therefore scans the digit tail unsigned
and applies the sign exactly once; reading the minus through the digit recurrence
is not a permissible approximation because it manufactures a different integer
(`-1` measured as `-29`) and can convert an ordinary sentinel into a loud
shift-domain failure downstream. The corrected seam covers literal denotation
in both plain and binding-aware expression evaluation and the invocation
literal-int path.

Measured end-to-end in `capabilities/aoc-day9-native/l24_day9_end_to_end_oracle.k`:
negative capture-write sentinels now carry their written values through the
factoradic permutation scan, and the statement corpus emits exactly 605 for
the shortest route and 982 for the longest route with zero evaluation or
driver failures. Controls measured green after the evaluator change: Day 1
L14 emitted 186276 and Day 25 emitted 27995004, each with its pinned PASS.

This belief would be wrong if Lars rules a value model with flooring or
Euclidean division semantics — in which case `/` and `%` either change
meaning together or the language admits both families under distinct
spellings, but never silently — or if a future wrapping/unchecked
evidence plane is ruled for performance, which would have to be a ruled
semantic fork rather than an implementation detail.
