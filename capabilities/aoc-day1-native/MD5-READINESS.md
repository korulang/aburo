# MD5 readiness assessment — lane u32-wrapping, 2026-12-04

Reference contract (`koru/tests/regression/810_AOC_2015/810_041_day04_part1`):
input.txt lines `abcdef` / `pqrstuv`; for each key find the lowest n where
md5(key ++ decimal(n)) has five leading hex zeros; actual.txt pins 609043 and
1048970. In the Koru reference the unbounded search is a Koru label fold and
the crypto is a std/crypto leaf. Aburo's stress test is the opposite split:
the compression itself is the language workout.

## Arithmetic semantics: READY, zero evaluator work

Pinned end-to-end by `l03_u32_wrapping_oracle.k` (design evolution in
`capabilities/execution-red/evaluator-state-arithmetic-design.md` Q3 u32
section): masking, deferred reduction, rotation composition, NOT-via-XOR, and
the MD5 round-zero microcosm (newa == 2770347892 against an independent
host-computed reference) all pass through the real pipeline. The honest edge
is pinned too: full-width u32 multiplication overflows i64 before masking —
class 7 — and MD5 never multiplies.

## Budget measurements against the evaluator slice (src/evaluator.k, main 3942a11)

| surface | admitted | MD5 compression needs | verdict |
|---|---|---|---|
| expression rows | [256] static | loop-shaped rounds: ~40–60 static exprs (F selection, k/s extraction, sum, rotation, state update) | fits |
| write rows | [64] static | ~32 T-table insertions + ~12 round-body writes + seed/init writes | fits, tight |
| writes per update block | staging [8] | round body split across chained blocks (proven shape) | fits |
| iteration count per bounded-for | ≤ 1024 (valid-itercount, evaluator.k:1916) | compression loop: 64 (or 16 × 4 unrolled) | fits |
| cells | [1024] flat | 4 state + 16 message + 32 packed-T + scratch | fits |
| mutation evidence rows | [64] — evidence saturation only, cell application continues (day24 green at 1024 iterations × ~40 writes/iteration is the proof) | 64 iterations × ~12 writes | fits |
| nested per-iteration control | outside measured surface (day24 header pins this explicitly) | compression needs NO nesting — one flat loop | fits |
| multi-field capture seeding | first field only (lowering.k:703 documented slice pressure) | IV init via ordinary capture writes, the ruled path | fits |

## What the compression-only vertical still needs (no new semantics)

1. **T-table carriage.** 64 irrational-derived constants cannot be computed
   (no floats). Honest shape: 32 packed i64 literals (two u32 per cell, high/
   low extraction by shift+mask) preloaded into a store before the loop, or
   guard-selected literals. Packing keeps static writes inside [64].
2. **Per-round parameter selection.** Message index k is arithmetic per
   group of 16 (k = i, (5i+1)%16, (3i+5)%16, (7i)%16 — all expressible in
   ruled ops). Shift s cycles with period 4 inside each group — small guard
   selection. F/G/H/I selection by guard on i/16. All switch/guard shapes
   already ruled.
3. **State rotation.** Either indexed store rows (state[(i+1)%4] shapes) or
   4-round unrolling inside one iteration (16 iterations), trading static
   expr rows for simpler indexing. Both inside budget; measure first.

## What full AoC Day 4 needs beyond the compression — NOT admitted today

1. **Outer search scale.** Answers are n = 609043 and 1048970; the iteration
   cap is 1024 per bounded-for and there is no unbounded/search control
   surface. This is a Lars-ruling gap (while/search budgeting, SPEC-open),
   not something a lane may improvise.
2. **Nested control.** Compression inside a search iteration is exactly the
   nested per-iteration control shape day24 documented as outside the
   measured surface. L07 ruled nested-control expansion ordering but the
   loop-in-loop-instance surface is unmeasured.
3. **Message byte marshalling.** md5 input is key text bytes + decimal digits
   of n + padding. Decimal digit extraction from n is ruled i64 arithmetic
   (div/mod by powers of ten); byte packing into little-endian words is ruled
   shift/or composition. But the key bytes enter as TEXT — outside the i64
   evidence plane. Honest seam following the day24 fixture discipline: a
   lane fixture streams key bytes as plain-int cells (fixture owns text
   marshalling exactly as package_ints owns decimal conversion); Aburo owns
   packing, compression, prefix test, and search logic. No byte/text value
   plane is invented by this lane.
4. **Hex output.** print-int emits decimal. The five-leading-hex-zeros test
   is itself arithmetic (high 20 bits zero: `(x >> 12) == 0` style masking on
   the digest words — expressible), so output can stay decimal puzzle-answer
   form; no hex surface is needed for part 1.
5. **Throughput.** The evaluator is an interpreted recursive walker; ~1M
   candidates × 64 rounds × dozens of expression evaluations is hours-scale
   even if the control surface existed. Feasibility measurement belongs to
   whatever lane takes the search surface on.

## Verdict

u32 wrapping arithmetic semantics: DONE and pinned, minimal honest shape —
option (a) masking idiom, no new surface. MD5 single-block compression:
inside every admitted budget, implementable next lane with zero new
semantics. Full AoC Day 4 vertical: blocked on search-scale control surface
and nested-control measurement (Lars-ruled territory), plus fixture seam for
key bytes — each itemized above, none hidden.
