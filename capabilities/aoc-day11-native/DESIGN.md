# AoC 2015 Day 11 native — exact successor-constraint digit-DP design

status: algorithm-verified-scaffold-red-first, implementation-front-mapped
lane: .lanes/aoc2015-day11dp (branch lane/aoc2015-day11dp, based on main c5ff9c0)

## What is proven this session

`successor_reference.py` (measurement oracle, explicitly not the Aburo
implementation) implements the exact digit-DP successor and is verified:

1. All four pins reproduce exactly (run output ends `PINS-OK`):
   - part 1: `abcdefgh` → `abcdffaa` enc 334140716; `ghijklmn` → `ghjaabcc` enc 50460204602
   - part 2 (successor applied twice): 334140743 (`abcdffbb`), 50460679857 (`ghjbbcdd`)
2. Cross-verified against the obviously-correct raw-increment successor on 120
   perturbation cases — zero mismatches.
3. Scan depth measured: 49/23/45/84 checks on the four pinned successors; worst
   92 over random full-range starts; theoretical bound 6 positions × 23 letters
   = **138 constant-time checks** — two orders of magnitude under the 1024 cap.

## The exact successor algorithm (verified)

Digits d[0..7] base-26, a=0. Forbidden letters i=8, l=11, o=14.

1. **Forbidden jump.** Leftmost position f with d[f] in {8,11,14}: increment
   d[f] by 1 (landing on j/m/p — never themselves forbidden) and zero all
   positions after f. Everything skipped contains a forbidden letter at f with
   an equal-or-smaller prefix, so no valid password is skipped. If the jumped
   candidate is itself valid, it is the answer.
2. **Position scan.** For p from 7 down to 2 (positions p ≤ 2 are never
   reached in failure because s = 7−p ≥ 5 free letters always admit the
   `aabcc`-packing: straight+abc can share letters with two distinct pairs in
   5 positions — actually any forbidden-free prefix completes), for v from
   d[p]+1 to 25 skipping forbidden: test whether the prefix d[0..p−1]+v admits
   ANY valid completion of the remaining s = 7−p positions. First feasible
   (p,v) wins; the answer is that prefix plus the lexicographically smallest
   valid completion.
   Correctness: every strictly-greater valid password has a first-difference
   position p; scanning p right-to-left then v upward minimizes the
   significant digits first, and minimal completion minimizes the rest.

## The hard part — smallest-valid-completion, measured structure

Empirical probe over random prefixes (`probe_complete.py` measurements):
minimal completions are tight packings that exploit **letter sharing** between
the straight and the pairs. Real examples: prefix `fcgp` completes as
`pqrr` — straddle pair pp at (3,4), straight pqr at (3,4,5) sharing both p's,
pair rr at (6,7). Prefix `xpgd` completes `deff` — straddle pair dd, straight
def starting on the pair's second letter, pair ff sharing the straight's last
letter. Suffix letters are drawn from a small candidate set: {0,1,2} ∪
boundary-copy/continuation letters (b1, b1+1, b1+2, b2+2 where b1,b2 are the
last two prefix digits).

This means the honest Aburo completion constructor is a **template family**:
a constant number of structural arrangements (straight position × pair
positions, constrained to the ≤8 position grid), each with forced letters,
free positions filled with the smallest non-forbidden letter. Feasibility of
(p,v) = any template satisfiable; minimality = lexicographic comparison of the
constant-size set of feasible minimal-per-template fills. This is closed-form
constant work per check — no completion enumeration inside the scan.

## Iteration and row budget analysis (measured evaluator constants)

- valid-itercount cap 1024 per control-loop execution — scan is ≤138 flat
  iterations worst case. NOT a blocker (this refutes the counter-shaped wall;
  the digit-DP scan does not iterate over password increments at all).
- 256 expression rows / 64 write rows / 16 textual loops are the binding
  implementation constraint. Expression rows are per-operator tree rows, so
  the equality primitive `1/((x−y)²+1)` costs ~6 rows per use.
- Digits must live in a store (`pd`, capacity 8, one i64 field) for indexed
  access inside loops; unrolled positional access to capture fields does not
  fit the row budget for validity+scan+completion.
- Validity must be a bounded loop scan over the store (straight scan 6
  positions, pair scan 7 positions), not unrolled arithmetic.
- Nested loops do not compose per-outer-iteration in this substrate (done-chain
  continuations) — the (p,v) scan must be ONE flat loop with state machine
  (p, v, phase) advanced by guard arithmetic, and the completion construction
  a second sequential phase.

## Implementation fronts in order

1. Membrane + parse: reuse `password_bytes_part1.kz`/`part2.kz` verbatim;
   parse 8 letters of line 0 into store `pd` rows. Proven shapes from day5/day14.
2. Forbidden jump: one bounded scan loop over 8 positions with first-hit state.
3. Flat (p,v) scan loop with constant-time template feasibility per check.
4. Completion construction phase: template selection + minimal fill writes.
5. Base-26 encode loop (8 multiply-adds) + print-int length 8 then encoding.
   Pins: `8`,`334140716`,`8`,`50460204602` (part 1 file) and `8`,`334140743`,
   `8`,`50460679857` (part 2 file) in input order.
6. Part 2 = same source shape with successor applied twice (two scan phases
   chained), reading `day11-part2.txt`.

## Oracle

`l21_day11_end_to_end_oracle.k` is red-first: pins the contract above. The
embedded Aburo source is the implementation front; it does not yet implement
the successor. RED output rows name the lowering/eval state to continue from.

## Controls

L14 (aoc-day14-native l20 oracle: expect 1120 then 689) and day14 suite must
stay green in main; this lane touches only `capabilities/aoc-day11-native/`.
