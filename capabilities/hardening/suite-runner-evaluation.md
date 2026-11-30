# Suite runner evaluation — 2026-11-30

Measured tree: Aburo main at `a1efc14` plus local harness-documentation commit preparation; koru-libs runner `/Users/larsde/src/koru-libs/regressions/index.kz` as found in the adjacent tree.

## Verdict

The koru-libs programmable regression runner is real enough to use as the Aburo suite harness. It is not merely a green-path wrapper: selection, ledger history, failure output, regression detection, and fixed detection were all exercised against the actual Aburo itemizer case.

## Measured behavior

Against Aburo main's one-case suite:

- unfiltered `koruc suite.k test` passed `1/1` and wrote `.koru-regressions/latest.json`;
- the first complete run reported the case as `NEW`;
- the second complete run passed `1/1` and reported `no changes`;
- `--tag aburo-itemizer` passed `1/1`, explicitly avoided ledger writes, and skipped history comparison;
- `--tag does-not-exist` exited `1` with `Selection matched no cases — the filter is a lie, not a fast path.`;
- an unknown flag exited `1` rather than being ignored.

A scratch copy at `/Users/larsde/src/aburo-runner-probe` was mutated to make one expected output impossible. The runner:

- exited `1`;
- printed the missing expected output;
- printed the actual program stdout;
- classified the case as `REGRESSION — was ✓, now ✗`;
- after restoring the expectation, exited `0` and classified it as `FIXED — was ✗, now ✓`.

That is meaningful suite behavior, not just command execution.

## Runner capabilities read from the implementation

`koru/regressions` supports:

- multiple compile-time-collected cases per suite entry file;
- declared `.k` markers or adjacent `//~` comment markers;
- positive run expectations;
- backend compile-fail expectations;
- frontend compile-fail expectations through the comment spelling only;
- diagnostic ID/message pins;
- output `expect` and `expect-not` pins;
- a default leak gate with explicit reasoned opt-out;
- categories, tags, and smoke selection;
- a local JSON ledger comparing complete runs.

## Current limitations that matter

- Aburo main currently has only one green case, so the suite is proven but not yet broad.
- The runner is serial; its own header names result cache and parallelism as future work.
- There is no general aspirational/TODO case class. A red oracle like X-001 cannot be included in the default green board without making that board honestly red.
- The ledger is local state, not suite truth. It is now ignored by `.gitignore`.
- Frontend negative markers cannot be declared inside the failing file because no AST materializes; the runner correctly forces the comment spelling there.

## Harness architecture consequence

Use two boards rather than weakening either one:

1. `suite.k` — the default green Aburo board. It must mean “the implementation currently satisfies this.”
2. a parser-red/oracle board — intentionally red cases whose missing outputs name the next implementation or upstream gap.

The runner already supports this architecture because any entry file can declare its own compile-time-collected case set. The parser-red branch has already proven that shape with `0/3 → 1/3` after the upstream `std/parser:lit` fix.

Do not pin current wrong behavior as expected output merely to make the default board green. That would make the suite confirmatory rather than falsifying.
