---
artifact: aoc2015-day06-native-blocked-analysis
status: precisely-blocked-measured-caps
created: 2026-12-04
lane: .lanes/aoc2015-day6 (worktree detached at main 1d1fb17)
---

# AoC 2015 Day 6 native lane — precise blocker evidence

## Reference contract (measured this session, koru tree)

`koru/tests/regression/810_AOC_2015/810_061_day06_part1/input.k` is a STATIC
1000x1000 grid program; `input.txt` is the three statement instructions
(on-all, toggle row 0, off 2x2); `expected.txt` = `actual.txt` = 998996.
Part 2 input is two statement instructions (on 0,0; toggle all);
expected/actual 2000001. The inputs ARE small sample corpora in instruction
count, but the GRID IS NOT SMALL: the reference semantics are the full
1000x1000 = 1,000,000 cells regardless of input size. No shrunken-grid
reading of the oracle is honest.

## Membrane built and compiling

`rect_ints_part1.kz` / `rect_ints_part2.kz` host producer fixtures: parse the
instruction text lines and emit, over the one integer effect branch, a
negative opcode tag (-1 turn on, -2 turn off, -3 toggle) followed by four
nonnegative coordinates per instruction — the day3-negative-width framing
pattern, positional representation crossing; all light semantics remain
Aburo-owned. Fixtures compile clean end-to-end (probe oracle compiled and
executed; see probe_throughput.k). Input copies at input/day06-part1.txt /
day06-part2.txt, byte-identical to the reference corpora.

## The wall — measured evaluator caps, all in src/evaluator.k + src/lowering.k

1. `cells: [1024]i64` total evaluator state. The grid cannot be materialized
   in ANY representation: even bit-packed at 62 usable lanes per i64 the
   million cells need 16130 words = 16130 cells — 16x the entire state
   budget. So no bit-grid, no store-grid, no plane-grid. The only possible
   shape is row-sweep streaming: hold one row (17 words), apply instructions,
   count, advance.
2. `valid-itercount` — loop iteration counts are capped at 1024 per loop
   execution (failure class 12 beyond).
3. `forcount [16]` — at most 16 textual loops per program, and nested loops
   exist ONLY as done-arm chain continuations (exec-control-loop:
   `for-row-at-arm(parentarm: donearm)`): an inner loop runs once after the
   outer loop completes, never once per outer iteration. Per-iteration
   bodies may contain only switches and write blocks. All multi-dimensional
   work must therefore be flat-decoded arithmetic iteration.
4. `writecount/writenodes [64]` — at most 64 write lines per program, and
   `expropers [256]` — at most 256 expression rows per program. Chained-loop
   slicing duplicates body writes per slice, multiplying consumption.

## Why row-sweep does not fit

Row-major flat iteration (row,instr) is mandatory (row state cannot persist
per-row for instr-major, grid does not fit memory). Part 1 oracle needs
1000 rows x 3 instructions = 3000 apply iterations — already 3x the 1024
single-loop cap, so 3 chained slices, triplicating body writes. Minimal body:
decode 2, coverage/ymask 3, maskbase 1, universal-form bitwise apply
`(bits & K) ^ V` unrolled across 17 words = 17 writes, support loads ~3 —
~26 write lines per slice copy; x3 slices = ~78 > 64 BEFORE any counting.
Popcount is worse: multiply-trick popcount is unavailable because evaluator
multiplication is non-wrapping (overflow = loud class 7), so per-word
popcount costs a 3-4 write dependency chain; 17 words x 3+ writes = 51+
more write lines — impossible inside 64 total. Byte-lane accumulator merging
(sharing one fold across the row's words) still needs the per-word
nibble-reduce steps inline — expression rows explode past 256.

Bitwise lane count is information-theoretic: 62 lanes/word is fixed, so
17 words/row and 16130 full-grid word-visits are fixed costs no
representation can reduce.

## What WOULD close it (not built — cost honesty)

- Coordinate compression (rectangle decomposition): work scales with
  instruction count, not cells — immune to every cap above. Requires
  straight-line sorting networks over x/y boundaries, dedupe, and per-region
  interval coverage arithmetic in a branch-poor arithmetic language.
  Estimated multiple session-lengths of compile-debug at 1-2 minutes per
  compile; not honestly startable in the time this lane had.
- Evaluator substrate lifting the caps (cells width, per-iteration nested
  loops, wrapping multiplication) — belongs to the substrate/compiler lanes,
  not aburo src/ (per lane rules this lane touches no src/).

## Probe evidence

probe_throughput.k compiled end-to-end with the rect-ints fixture (evidence
the membrane compiles and links). Run evidence: `RED PROBE complete=0
parse=0 evalf=1 evalc0=3 driverf=0 driverc0=0 inv=1 exprs=12` — parse clean,
evaluator class evidence on the deliberate 100000-iteration oversize loop
shape; the probe served fixture-integration evidence, not throughput, after
the 1024-iteration cap was discovered in source.
