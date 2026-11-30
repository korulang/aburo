# Parser-red mainline integration — 2026-11-30

Measured in Aburo main after integrating the parser-red corpus under `parser-red/`.

## Board separation

The red oracle now lives in its own runnable board:

```bash
cd parser-red
/Users/larsde/src/koru/zig-out/bin/koruc suite.k test
```

The root green implementation board remains:

```bash
/Users/larsde/src/koru/zig-out/bin/koruc suite.k test
```

Running the red board from `parser-red/` gives it its own `.koru-regressions/latest.json`; it does not clobber the root board's ledger. Generated artifacts and ledgers are ignored at either level.

## Measured progression

Before the upstream `parser-lit-escape` fix landed in the local Koru integration branch, current `/Users/larsde/src/koru/zig-out/bin/koruc` produced:

```text
RESULTS: 0/3 passed, 3 failed
```

The three reds were the intended oracle rows:

- X-001 — missing Aburo per-item itemization/recovery;
- LIT-NEWLINE — upstream `std/parser:lit` escape defect;
- REGEX-MULTIPATTERN — upstream `std/regex:scan` multi-pattern refusal.

After `parser-lit-escape` was fast-forwarded into `/Users/larsde/src/koru` branch `recwar/collapse-land` as `8a63230a8`, the same unmodified red board produced:

```text
RESULTS: 1/3 passed, 2 failed
FIXED parser red upstream lit newline — was ✗, now ✓
```

The remaining reds are X-001 and REGEX-MULTIPATTERN. This is the intended challenge-driven progression: the oracle did not change; the upstream substrate moved, and the runner ledger recorded the flip as FIXED.

## Boundary

The parser-red board is a falsifier, not a green implementation claim. It must not be folded into the root board until either the rows flip green or the runner grows an explicit aspirational/TODO case class. Do not pin current wrong behavior as expected output to make the board look green.

## X-001 rewired to the real itemization layer

After the structural itemizer landed in main, the X-001 row was rewired away from strict whole-input recognition and onto the independent itemizer. The semantic oracle did not weaken: `produce(): p |>\nconsume()` must itemize as a partial first item plus a surviving sibling. The measured filtered result after rewiring was:

```text
parser red structural conformance       ✓
parser red upstream lit newline         ✓
parser red upstream regex multipattern  ✗ KORU162
RESULTS: 2/3 passed, 1 failed
```

Thus X-001 is no longer a missing-implementation red. The sole remaining parser-red row is the upstream multi-pattern `std/regex:scan` gap.

## REGEX-MULTIPATTERN landed

After multi-pattern `std/regex:scan` was cherry-picked into `/Users/larsde/src/koru` branch `recwar/collapse-land` as `700abc972`, the full parser-red board went green:

```text
RESULTS: 3/3 passed
FIXED parser red upstream regex multipattern — was ✗, now ✓
```

All three original parser-red gaps are now closed on the local integration branch.
