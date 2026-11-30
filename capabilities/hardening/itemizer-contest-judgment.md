# Itemizer contest judgment — scanner-first versus parser-reuse-first

Measured 2026-11-30 against the committed worktrees:

- Contestant A `/Users/larsde/src/aburo-itemizer-a`, branch `itemizer-a`, commit `228d00995ba3c2df46b7f7a57402fad7a037a1ce`.
- Contestant B `/Users/larsde/src/aburo-itemizer-b`, branch `itemizer-b`, commit `85287d532076c4086962bc60b2609d9859d493a7`.

Both harnesses were independently re-run in the shared session and passed `1/1` filtered koru-regressions cases without ledger writes.

## Verdict

Neither raw contestant is the correct final slice. Contestant B has the correct architectural center — strict `std/parser` line-shape validation plus a separate Aburo itemization/recovery layer — but Contestant A exposed a scanner-opacity behavior B currently gets wrong. The merge should start from B and import A's opacity-aware trailing-pipe discipline.

## Evidence

Shared ruled conformance:

- Both pass C-006, C-007, C-012, C-020, C-021, and C-042 under their own output encodings.
- Both honestly leave C-016 and C-041 open.
- Both are pure authored `.k`; generated compiler artifacts are build residue, not source contamination.

Differential probe: malformed invocation `bad??\nrecovery()`:

- A marks both items `refusal=0`; it does not validate invocation grammar.
- B marks item 0 `refusal=1` and item 1 `refusal=0`; this is correct failure isolation and is direct evidence for keeping `std/parser` in the slice.

Differential probe: unclosed quote ending in pipe, `echo(text: "|>`:

- A marks the item `tail=0 refusal=2`; it does not mistake the opaque pipe for composition continuation.
- B marks the item `partial=1` and complete-mode verdict `2`; it treats the pipe inside an unclosed string as a trailing composition pipe. That is false continuation state, not merely a different diagnostic spelling.

## Judgment

Start from B because parsing Aburo through standard-library machinery is the point of the current hardening lane. Its strict parser slice already catches malformed invocation shape and exercises `std/parser` exactly where upstream pressure is desired.

Import from A the rule that trailing-pipe detection must be opacity-aware: quote/delimiter state decides whether final `|>` is composition syntax. A pipe inside an unterminated string must produce malformed/open lexical state, not partial composition continuation.

Do not preserve A's parserless validation boundary. It is useful scanner evidence but insufficient as the implementation nucleus because it cannot distinguish malformed invocation shape from valid shape.

## Commissioning consequence

The next implementation contestant should integrate the two lanes in a fresh worktree based on B:

1. preserve B's strict `std/parser` line-shape validation and red/green harness;
2. replace B's byte-suffix trailing-pipe check with opacity-aware detection;
3. pin both differential probes in the executable conformance suite;
4. keep C-016 and C-041 explicitly open;
5. do not implement evaluation or bridge dispatch.

That integration is small enough to be one commit and should remain red-green discipline: add the failing unclosed-pipe oracle first, watch it fail, then fix the scanner.
