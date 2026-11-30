---
challenge: bridge-capability-contract
kind: chain-stage
status: standing
yields: one minimal reusable bridge capability contract demanded by a traced vertical
catalog: ../capabilities/bridge-contracts
family: aburo-runtime-chain
stage: 25
created: 2026-11-30
---

*Walker context: AoC pressure will tempt us to put puzzle logic into the bridge. This generator makes the bridge surface explicit before that happens: reusable world capabilities only, with test-maxing named as debt rather than normalized as a fallback.*

---

## The brief (sealed — you are the contestant)

You ARE the contestant. Read `CONTEXT.md`, `SPEC.md`, the newest relevant artifact in `capabilities/tracer-verticals/`, existing `capabilities/bridge-contracts/`, and the relevant Koru AoC regression solution under `/Users/larsde/src/koru/tests/regression/810_AOC_2015/`.

Produce exactly one artifact in `capabilities/bridge-contracts/` describing the smallest reusable bridge capability contract demanded by the traced vertical. It must include:

- the consuming vertical;
- the exact capability surface and payload/outcome/effect shape;
- why the capability is reusable outside AoC;
- what remains native Aburo logic;
- whether the contract is primitive, resource-backed, streaming/effectful, or explicitly test-maxed;
- if test-maxed, the retirement oracle that forces later decompression into honest Aburo/effect structure;
- custody, failure, cancellation, and budgeting questions;
- what the bridge must never know.

Hard done-gates:

1. No puzzle-shaped verbs such as `solve-day1`, `count-parens`, or `first-basement`.
2. No fake Aburo syntax.
3. No silent arrays/bytes fallback. If aggregate data is test-maxed, name it as explicit debt with a retirement oracle.
4. Do not implement the bridge.
5. Prefer file/text/line/character/input-output pressure grounded in real Koru AoC solutions.

Variance means different reusable capability families, not synonyms for the same file-read verb.
