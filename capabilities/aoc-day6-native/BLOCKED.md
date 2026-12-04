---
artifact: aoc2015-day06-native-rem measured-wide-planes
status: precisely-blocked-backend-emitted-zig
created: 2026-12-04
lane: .lanes/aoc-day6-wide (worktree detached at main dfa7f27)
---

# AoC 2015 Day 6 native lane — widened-plane remeasure

## Reference contract and corpus measurement

`koru/tests/regression/810_AOC_2015/810_061_day06_part1/input.k` pins a
STATIC 1000x1000 grid. Its `input.txt` is exactly three statement
instructions, 86 bytes, sha256
`aad3897bd960074b9eaef2e3f6c352b88cf412d14722ba09b3eb0814227ff152`:

1. `turn on 0,0 through 999,999`
2. `toggle 0,0 through 999,0`
3. `turn off 499,499 through 500,500`

`expected.txt` and `actual.txt` both pin `998996`. The grid is a million
cells even though the instruction count is small. Coordinate compression
boundaries measured from the corpus are `x=[0,499,501,1000]` and
`y=[0,1,499,501,1000]`, so the exact compressed grid is 3 x 4 = **12
cells** (96 bytes of i64 state). An independent integer coordinate-
compression simulation this session reproduced **998996**.

`810_062_day06_part2/input.k` pins the same static grid and brightness
semantics. Its input is exactly two statement instructions, 51 bytes,
sha256 `6fad16be6a537eb4a2792751221bfac333b6016e35a4d9df3dd56fef10e32e28`;
`x=y=[0,1,1000]`, exactly 2 x 2 = **4 compressed cells** (32 bytes).
Independent simulation reproduced **2000001**. Lane copies under
`input/day06-part1.txt` and `input/day06-part2.txt` are byte-identical.

For the larger part-1 corpus n=3, the general boundary upper bound is at
most 2n+2 boundary coordinates per axis including 0 and 1000, hence at
most (2n+1)^2 = **49 compressed cells**. That easily fits the widened
4096-cell plane; brightness also fits (49 x 8 = 392 bytes). The fixed
flattened schedule in the implemented oracle is 2274 iterations, inside
the 65536-iteration plane.

## Implemented vertical

`l30_day6_end_to_end_oracle.k` is a red-first both-parts vertical. The
host fixtures remain input mechanics only. Aburo source owns:

- positional integer-frame ingestion into packed raw instruction rows;
- boundary bitset construction for x and y;
- ascending coordinate scans over 0..1000, with duplicate boundaries
  naturally deduplicated by the bitsets;
- compressed endpoint ranks, packed into compressed instruction rows;
- compressed interval widths;
- part-1 on/off/toggle cell state and part-2 brightness arithmetic with
  the zero clamp;
- width-weighted expansion and final sum.

Memory uses exactly one store. This is deliberate single-store shape
evidence because multi-store write resolution is measured upstream as
incomplete. Loop-carried insertion is likewise measured upstream as a
silent no-op, so rows are provisioned through ten direct scan-arm inserts
per positional input integer. That is documented shape evidence, not a
claim that loop insertion works. The fixed row map is: raw instructions
0/30/60, x bitset rows 1..17, y bitset rows 41..57, widths rows 80..87
and 88..95, compressed instructions rows 96..98, compressed grid reuse
rows 1..49 only after extraction, scratch row 99. (An earlier draft put
the y bitset at rows 21..37; review caught the row-30 collision with the
second raw instruction row and the committed oracle uses 41..57.)

## Current precise blocker

The widened planes are no longer the first wall. Compression fits cells
and iterations by measurement. The first compile of the oracle completed
Koru compilation and backend emission (`backend_output_emitted.zig`,
about 1.57 MB), but the produced output Zig did not typecheck. Verbatim
first-failure classes from `l30-backend-compile-2026-12-04.log`:

```text
output_emitted.zig:7215:128: error: expected type '*const [16]i64', found '[16]i64'
output_emitted.zig:8842:154: error: expected type '*const [64]i64', found '[64]i64'
output_emitted.zig:10736:186: error: expected type '[64]i64', found '*const [64]i64'
output_emitted.zig:12052:20: error: cannot assign to constant
output_emitted.zig:12252:236: error: expected type '[512]i64', found '*const [512]i64'
output_emitted.zig:109443:98: error: expected type '[8]i64', found '*const [8]i64'
```

Therefore no driver execution, evaluator diagnostic, answer line, or PASS
is claimed. The sequential post-correction compile `l30.runlog-seq` reproduces
the class with 18 emitted-Zig diagnostics; the six lines above are the first
and representative cross-plane pointer/value pairs. This is an upstream emitted-Zig/backend type
defect in the toolchain path, not evidence against the compression
arithmetic. The final post-collision-correction compile evidence is in
`l30.runlog2`; if it reproduces the same emitted-Zig errors, the blocker
is exactly unchanged. It did not execute.

## Controls

L14 was compiled and executed in this lane before the Day 6 compile:
`186276` plus `PASS L14-001 native-file-lines-frequency-top-three-print
complete no-eval-or-driver-failure`. Day 24 sequential control is RED before execution with the same emitted-Zig
pointer/value failure class (`control-day24-red-2026-12-04.log`), so this is
not a Day-6-specific semantic verdict. L14 remains green in the same lane,
so the failure is shape-dependent in the emitted backend.
