---
workload: aoc2015-day01-part1
slice: final-floor-scan
status: test-maxable
source: aoc-2015-oracle challenge
created: 2026-11-30
koru-pin: 4dd64105d415f721264956b87f2e5cef45987d5a (branch recwar/collapse-land)
---

# AoC 2015 Day 1 Part 1 — final floor scan

## Puzzle identity and workload shape

The extracted slice is Advent of Code 2015 Day 1 Part 1, "Not Quite Lisp": scan a parenthesis stream and report the final floor, starting at floor zero. The Koru regression names the sample `(()(()(` and its answer `3` in `/Users/larsde/src/koru/tests/regression/810_AOC_2015/810_011_day01_part1/input.k:1`; the executable scan increments on `(` and decrements on `)` at `input.k:14-16`.

The workload is a single ordered character scan with one numeric accumulator. It exercises character iteration, two-way guard dispatch, arithmetic update, state carried across iterations, and decimal output. It does **not** exercise parsing tokens, search, grids, collections, recursion, or early exit. No multi-line semantic is pinned by this Part 1 oracle: the input file contains one logical line plus its terminating newline, even though the Koru solution uses a line-streaming file capability.

## Exact external oracle

A harness can test this slice without reading, compiling, or reusing the Koru solution. It needs only these bytes and expected output bytes:

| Oracle piece | Exact value | Evidence |
| --- | --- | --- |
| input text | `(()(()(` followed by one LF byte | `/Users/larsde/src/koru/tests/regression/810_AOC_2015/810_011_day01_part1/input.txt` |
| input bytes | `28 28 29 28 28 29 28 0a` | measured from that `input.txt` |
| input size | 8 bytes: 7 puzzle characters + LF | measured from that `input.txt` |
| input SHA-256 | `37aef584d5780b867cae3dac4802d4a1372593d0b76bac942392e8841fb44987` | measured from that `input.txt` |
| expected stdout | `3` followed by one LF byte | `/Users/larsde/src/koru/tests/regression/810_AOC_2015/810_011_day01_part1/expected.txt` |
| expected stdout bytes | `33 0a` | measured from that `expected.txt` |
| expected SHA-256 | `1121cfccd5913f0a63fec40a6ffd44ea64f9dc135c66634ba001d10bcf4302a2` | measured from that `expected.txt` |

The test is a runtime test: the marker file `MUST_RUN` exists, and the checked-in `SUCCESS` marker contains `PASS`. Those markers are regression metadata, not puzzle semantics. The hard-coded path in `input.k:12` is likewise harness plumbing, not part of the oracle contract.

This oracle does not pin behavior for invalid characters, absent trailing newline, empty input, multiple lines, negative final floors, integer-width limits, large inputs, streaming backpressure, or file-open failure. In particular, the implementation's use of `i32` is a Koru implementation detail, not an oracle requirement.

## What the existing Koru solution actually uses

All line references below are to `/Users/larsde/src/koru/tests/regression/810_AOC_2015/810_011_day01_part1/input.k` at the pinned Koru tree above.

- `capture { floor: 0[i32] }` seeds one mutable accumulator cell (`input.k:11`).
- `! as acc` makes that capture available under the name `acc` in the composition (`input.k:12`).
- `std/fs:read-lines(path: ...)` reads the input as a line-producing resource protocol (`input.k:12`).
- The line delivery is consumed as `! line l`; the same protocol has terminal `done` and `failed` arms (`input.k:13`, `input.k:17-18`).
- `for(l)` iterates the line and delivers each character through `! each c` (`input.k:13-14`).
- Character equality against `'('` selects the branch (`input.k:14`).
- Explicit capture writes update the accumulator with `acc.floor + 1` or `acc.floor - 1` (`input.k:15-16`).
- The terminal capture result is read as `result.floor` and rendered through decimal interpolation in `std/io:print.ln` (`input.k:19`).

The Koru file therefore depends on effectful streaming, ordered iteration, conditional control, explicit mutable capture state, integer arithmetic, string/character equality, and output interpolation. It does not use arrays, maps, byte APIs, a puzzle solver library, or a Day-1-specific helper.

## Minimum honest Aburo vertical implied by it

The minimum honest vertical is not merely "print 3" and not merely "read the file." It is:

1. accept one complete Aburo item that composes input acquisition, native scan logic, and output;
2. obtain the oracle input through a reusable file/text bridge capability;
3. iterate the delivered text in order as characters;
4. classify each character as opening or closing parenthesis using language-owned conditional dispatch;
5. hold the running floor in explicit capture-style state and update it with integer arithmetic;
6. read the terminal accumulator after iteration completes;
7. emit exactly the decimal digits and newline required by the external oracle;
8. surface file/protocol failure as a machine-readable outcome rather than silently producing a partial answer.

This vertical crosses parse evidence, execution input, evaluator control, native value/state semantics, runtime ordering, bridge resource delivery, and observability. A bridge-only orchestration cannot honestly satisfy it, because the scan decision and arithmetic reduction are the puzzle logic. If Aburo is only invoking a Koru implementation of that scan, the artifact must be labeled as orchestrating Koru logic, not as Aburo solving Day 1.

## Bridge capability versus puzzle logic

Bridge-side, reusable world capability:

- file input as text or lines, including failure and terminal completion;
- ordered delivery payloads whose ownership and lifetime are explicit;
- output of a text/decimal line;
- cancellation, budgeting, and diagnostic provenance for those resource operations.

Native Aburo puzzle logic:

- iterating characters for this puzzle's scan;
- deciding whether a character is `(` or `)`;
- maintaining the floor accumulator;
- adding or subtracting one;
- selecting the terminal floor as the answer.

Explicitly out of bounds for the bridge:

- any `solve-day1`-shaped operation;
- any parenthesis-counting, floor-scanning, or basement-shaped operation;
- an aggregate operation that consumes the whole input and returns the final floor merely to pass this fixture.

A generic "read all file text" capability is reusable, but if used as the first execution surface it is test-maxing debt unless the retirement oracle forces honest streaming/iteration structure. The same is true of any byte/array shortcut that exists only to avoid character-effect or string-iteration seams.

## Smallest tracer sequence before the full oracle

Do not attempt the full oracle as the first evaluator proof. The smallest useful sequence is:

1. **Direct binding and composition probe.** Prove parse evidence → execution input → evaluator dispatch → runtime binding with the already-canonical pressure shape `produce(): p |> consume(value: p)` from `SPEC.md` and `README.md`. This uses generic probe capabilities and has no AoC content.
2. **Effect delivery plus terminal outcome probe.** Prove ordered `!` delivery, terminal `done`, failure isolation, and arm-payload binding on a generic stream. This is required before file lines can honestly cross the bridge.
3. **Capture update inside an effect handler.** Prove deterministic ordering, snapshot/update behavior, and terminal capture readback without file I/O. Day 1's accumulator must not become hidden evaluator state.
4. **Character iteration and guard probe.** Prove ordered iteration over a small fixed text value plus language-owned conditional dispatch and integer update. This must remain native computation; no parenthesis knowledge crosses the bridge.
5. **Reusable file-line/text bridge probe.** Prove the exact one-line input fixture can cross the bridge with completion/failure outcomes, then emit a controlled output line. Still no scan logic in the bridge.
6. **Full oracle probe.** Compose the previous proven pieces against the exact input bytes above and compare exact stdout bytes, not a numeric interpretation or a prose pass.

Steps 1-5 are deliberately generic. If any step is implemented by a Day-1-shaped resource, the sequence has already failed the boundary it was meant to protect.

## Suitability verdict

**Test-maxable, not suitable as the next full vertical.** The fixture is tiny and exact, so a dishonest aggregate bridge could be shaped to pass it; that is precisely the test-maxing hazard. The honest workload is blocked today by the named evaluator/execution seam: Aburo does not yet have execution input, evaluator control forms, capture semantics, and bridge effect delivery proven as one vertical. It is not blocked by oracle ambiguity, input size, or missing puzzle data.

Once the tracer sequence above is green, this is a strong maximum behavioral test for the final-floor scan despite its small size: it forces file/text input, ordered character processing, mutable accumulation, conditional arithmetic, completion ordering, and exact output in one externally checkable oracle.
