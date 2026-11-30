---
challenge: parser-red-conformance
kind: chain-stage
status: standing
yields: one red-first Aburo parser conformance corpus plus measured parser-gap classification
catalog: ../capabilities/parser-red
family: aburo-runtime
stage: 16
created: 2026-11-30
---

*Walker context: the spec is frozen. This challenge turns it red-first into executable parser pressure. The goal is not a green parser; it is a precise red board showing what Aburo parsing requires, what the missing implementation cannot yet do, and which failures are genuinely upstream `std/parser` gaps worth fixing in Koru.*

---

## The brief (sealed — you are the contestant)

You ARE the contestant. Encode the first red-first Aburo parser conformance suite.

Read `SPEC.md`, `capabilities/hardening/JUDGMENT-2026-11-30.md`, `capabilities/hardening/std-parser-gap-closing.md`, and `capabilities/hardening/parser-itemization-seam.md`. Work only in the checkout/worktree named by the commissioner.

Build the smallest honest parser conformance harness and corpus that attempts to parse Aburo using Koru standard-library machinery wherever practical. The suite is expected to run red. Your job is to make the redness precise.

Prioritize these ruled structural cases:

- C-001 bare invocation item shape;
- C-002/C-003 explicit `: name` direct-result binding shape;
- C-004 direct value crossing a pipe without a binding, refused;
- C-006 newline-separated sibling items;
- C-007 leading `|` arm ownership;
- C-012 trailing `|>` does not merge newline items;
- C-020 complete mode refuses incomplete tail;
- C-021 partial/session mode admits incomplete tail as partial boundary;
- C-034 whole-payload binding plus explicit field access shape;
- C-035 destructuring/punning in arm position refused;
- C-041/C-042 mixed effect/outcome ownership pressure.

Hard done-gates:

1. Pure `.k` Koru only in the Aburo implementation/test tree; no Zig source.
2. Do not invent Koru syntax. Inspect passing Koru regression tests first.
3. Do not invent Aburo syntax where the spec is OPEN. Encode open cases as undecided probes, not guessed grammar.
4. Do not implement bridge dispatch, vocabulary validation, durable memory, or evaluation.
5. Use `std/parser` where practical, but do not weaken strict upstream parser semantics.
6. Run the suite and capture the actual red results.
7. Classify every red as one of: missing Aburo implementation, upstream `std/parser` gap, upstream `std/regex` gap, harness/toolchain gap, or spec-open/undecided.
8. Do not fix upstream parser gaps in this contest. Report them precisely for a downstream Koru commission.
9. Commit the red suite in the assigned worktree with the required World Model/Membrane sections.

A precise red board is success. A green board earned by weakening the oracle is failure.
