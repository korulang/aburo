---
challenge: span-tree-red
kind: chain-stage
status: standing
yields: one red-first span-bearing parse-tree oracle plus measured upstream/Aburo gap classification
catalog: ../capabilities/span-red
family: aburo-runtime
stage: 17
created: 2026-11-30
---

*Walker context: the parser-red loop closed. The next parser substrate question is not recognition but evidence: can parse results carry source positions precise enough for itemization records, per-item diagnostics, partial boundaries, and evaluator error messages?*

---

## The brief (sealed — you are the contestant)

You ARE the contestant. Encode the first red-first span-bearing parse-tree oracle.

Read `SPEC.md`, `parser-red/conformance.k`, `conformance/itemizer_conformance.k`, `capabilities/parser-red/MAINLINE-INTEGRATION-2026-11-30.md`, and relevant Koru `std/parser` tests/source. Work only in the checkout/worktree named by the commissioner.

Build the smallest honest pure `.k` suite probing whether `std/parser` parse trees or parse results expose source spans/positions sufficient for Aburo. Probe at minimum:

- node start/end offsets or line/column positions for a nested successful parse;
- leaf/token spans rather than only whole-input error positions;
- positions after newline-separated sibling input;
- whether tree construction preserves enough information for per-item diagnostics;
- whether span/position access is possible without weakening strict whole-input parser semantics;
- whether current tree traversal APIs can express the needed evidence at all.

Hard done-gates:

1. Pure `.k` Koru only; no authored Zig.
2. Do not invent Koru syntax. Inspect passing parser regression tests first.
3. Do not implement evaluator, bridge dispatch, durable memory, or vocabulary validation.
4. Do not weaken strict `std/parser` semantics.
5. Run the oracle red and classify every red as missing Aburo implementation, upstream `std/parser` gap, harness/toolchain gap, or spec-open/undecided.
6. Do not fix upstream gaps in this contest.
7. Commit the red suite and red-board artifact with required World Model/Membrane sections.

A precise red board is success. A green board earned by weakening the oracle is failure.
