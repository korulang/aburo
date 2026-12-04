# Day6 lane recovery notes

Lane `.lanes/aoc-day6-wide`, detached at main `dfa7f27`; main not edited.
Measured corpus: part1 3 instructions/86 bytes/sha aad3897bd960074b9eaef2e3f6c352b88cf412d14722ba09b3eb0814227ff152, compression x=[0,499,501,1000], y=[0,1,499,501,1000], 12 cells, independent compressed simulation 998996. Part2 2 instructions/51 bytes/sha 6fad16be6a537eb4a2792751221bfac333b6016e35a4d9df3dd56fef10e32e28, x=y=[0,1,1000], 4 cells, answer 2000001. Upper bound n=3: 49 cells, fits 4096.

Implemented red-first `l30_day6_end_to_end_oracle.k`: single store one field; direct scan-arm 10 row-provision inserts per input integer (documented evidence/workaround because loop-insert is silent no-op upstream); packed raw instruction rows 0/30/60; x bitset rows1..17; y bitset rows41..57 (corrected from 21..37 because row30 collided with raw q1); widths rows80..87/88..95; compressed instructions rows96..98; grid reuses rows1..49 after extraction; scratch row99. Axis scans 0..1000 dedupe boundaries by bitset; ranks packed into compressed rows; apply+weighted expansion. Flattened one-loop schedule 2274 iterations.

First compile before ybase correction: Koru front end and backend emission completed, Zig output compile failed with five backend type errors in emitted Aburo runtime callsites: output_emitted.zig:5119 expected `*const [32]i64` found `[32]i64`; 7215 `*const [16]i64`; 8842/14778 `*const [64]i64`; 109561 `*const [8]i64`. Logs copied to `l30-backend-compile-2026-12-04.log` and `l30-koruc-2026-12-04.log`. No execution or semantic verdict measured yet. Recompile after ybase correction running to `l30.runlog2`.

Controls: L14 already green this lane verbatim `186276` + PASS. Day24 compile running to `/tmp/day6lane-day24.runlog`.

## 2026-12-04 clean-compiler run + iterative parser rest

- Compiler: `/tmp/substrate-clean/zig-out/bin/koruc`; oracle compile rc 0.
- Runtime: `Illegal instruction: 4`, rc 132, zero oracle lines. LLDB evidence: `l30-clean-lldb.log`.
- Landed root parser change: operator tails iterate through captured loop state instead of recursing per operator.
- Remaining blocker: recursive precedence/parenthesis descent copies the 512-row expression plane by value; depth-12 generated arithmetic exhausts the main-thread stack before lowering. ReleaseFast output crashes too.
- Controls after the parser change: L14 green `186276`; day24 green `99` and `44` with both PASS lines.
- No part answers claimed.
