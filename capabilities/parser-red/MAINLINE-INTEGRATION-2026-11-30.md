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

## Measured against current mainline Koru

Current `/Users/larsde/src/koru/zig-out/bin/koruc`:

```text
RESULTS: 0/3 passed, 3 failed
```

The three reds are the intended oracle rows:

- X-001 — missing Aburo per-item itemization/recovery;
- LIT-NEWLINE — upstream `std/parser:lit` escape defect;
- REGEX-MULTIPATTERN — upstream `std/regex:scan` multi-pattern refusal.

The first complete red-board run wrote its own ledger and classified all three rows as NEW failures. The root ledger still contains only the green itemizer case.

## Measured against the upstream `parser-lit-escape` branch

With `/Users/larsde/src/koru-parser-lit/zig-out/bin` first on `PATH`, the same mainline red board reports:

```text
RESULTS: 1/3 passed, 2 failed
```

The flipped row is exactly `parser red upstream lit newline`. The remaining reds are X-001 and REGEX-MULTIPATTERN. This is the intended challenge-driven progression: the oracle did not change; the upstream substrate moved.

## Boundary

The parser-red board is a falsifier, not a green implementation claim. It must not be folded into the root board until either the rows flip green or the runner grows an explicit aspirational/TODO case class. Do not pin current wrong behavior as expected output to make the board look green.
