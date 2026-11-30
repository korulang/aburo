# Itemizer merge result — 2026-11-30

Measured merge branch: `/Users/larsde/src/aburo-itemizer-merge`, branch `itemizer-merge`, commit `5f9adc5`.

## Verdict

The judged integration is green. It preserves Contestant B's strict `std/parser` line-shape validation and imports Contestant A's opacity-aware trailing-pipe scanner discipline.

Independent verification in the shared session:

```text
koruc suite.k test --tag aburo-itemizer
RESULTS: 1/1 passed
```

Filtered run; no koru-regressions ledger write.

## What the merge proves

- `bad??` is malformed while sibling `recovery()` still itemizes.
- `echo(text: "|>` is malformed/open lexical input and is not misclassified as partial composition continuation merely because its final bytes are `|>`.
- Genuine trailing pipes still produce the ruled complete/partial terminal distinction.
- Strict parser line-shape validation and scanner opacity now have separate ownership:
  - the scanner decides whether bytes are opaque;
  - `std/parser` decides whether non-opaque structural lines have valid shape;
  - the itemizer decides sibling boundaries, arm attachment, recovery, and terminal mode.

## Remaining limitations

- C-016 and C-041 remain open.
- Trailing-pipe detection is line-local; multi-line opaque lexical regions are not fully modeled.
- Refusal vocabulary remains narrow: malformed shape versus no refusal; there is not yet a dedicated open-lexical-state refusal code.
- The output stream is a machine-inspectable conformance surface, not an evaluator-consumable item AST.
- No bridge dispatch, evaluator values, durable bindings, custody, or vocabulary validation are implemented.

## Related upstream trophy

The scanner-first contest exposed a reproducible Koru compiler-backend SIGSEGV in recursive effect/terminal forwarding. A deletion-minimized repro exists at `/tmp/aburo-effect-segv-repro/v-void-done/input.k`; it was independently re-verified in the shared session. An upstream Koru contestant has been commissioned in `/Users/larsde/src/koru-effect-segv` to pin and diagnose it.
