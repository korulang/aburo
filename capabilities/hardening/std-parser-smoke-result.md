# std/parser smoke result — koru-libs runner

Measured 2026-11-30 in `/Users/larsde/src/koru-libs`, commit `fb7f62d`.

## Verdict

The first `std/parser` smoke probe now runs green inside the koru-libs regression runner:

```text
koruc suite.k test --tag std-parser
RESULTS: 1/1 passed
```

This was a filtered run, so the koru-libs regression ledger was not rewritten.

## What the probe proves

`regressions/tests/stdparser/input.k` now exercises, in one pure `.k` test:

- self-describing `koru/regressions` markers;
- module resolution through `regressions/tests/koru.json`;
- `std/parser` grammar compilation and generated parser emission;
- strict whole-input success on a literal;
- furthest-failure diagnostics on malformed literal input;
- runtime text read from disk through `std/fs:read-lines`;
- parsing runtime lines inside the line effect handler;
- output expectations and the runner's leak gate.

The probe does **not** prove partial/session parsing, item recovery, newline itemization, Aburo semantic AST construction, or bridge composition. It closes the narrow runtime-input/toolchain join only.

## Significance for the hardening judgment

This implements the first commissioning step from `JUDGMENT-2026-11-30.md`. The runtime-input path that `std-parser-gap-closing.md` marked unmeasured is now measured green in the koru-libs runner. It is still not an upstream `641_PARSER` regression test; the flip-flop discipline remains:

1. upstream `641_PARSER` remains the strict complete-input oracle;
2. koru-libs exercises runtime/toolchain joins;
3. Aburo conformance must separately pin partial/session itemization behavior.
