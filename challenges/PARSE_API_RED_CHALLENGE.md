---
challenge: parse-api-red
kind: chain-stage
status: standing
yields: one red-first consumable parse-API oracle plus measured implementation/type-system gap classification
catalog: ../capabilities/parse-api-red
family: aburo-runtime
stage: 19
created: 2026-11-30
---

*Walker context: itemization now returns consumable span records, the line grammar preserves semantic structure, and parse trees carry spans. The next question is whether Aburo has a real parse surface: can pure Koru consumers receive machine-readable items, invocations, bindings, chains, and arms without scraping print output or probe-local tree coordinates?*

---

## The brief (sealed — you are the contestant)

You ARE the contestant. Encode the first red-first consumable parse-API oracle.

Read `SPEC.md` sections 11, 16, and 17; `src/itemizer.k`; `conformance/itemizer_conformance.k`; `semantic-parse-red/*.k`; `capabilities/semantic-parse-red/RED-BOARD-2026-11-30.md`; and `span-red/tree_traversal.k`. Work only in the checkout/worktree named by the commissioner.

Design the smallest honest pure `.k` oracle for the public parse surface the evaluator nucleus needs. It must pressure consumable evidence for at least:

- C-001 bare `produce()` as one complete item;
- C-002 `produce(): p` with exact verb and binding evidence;
- C-003 ordered two-step chain with explicit direct binding;
- C-004 refused unbound chain crossing without losing sibling recovery evidence;
- multi-line outcome/effect arm ownership with arm kind/name/payload/body spans;
- complete versus partial trailing-pipe verdicts;
- malformed item isolation with sibling survival;
- the boundary between itemization spans and per-line parse-tree evidence.

The oracle may choose the smallest honest API shape, but it must justify that shape as evaluator input rather than implementation convenience. Prefer spans and stable indices over copied strings where copying is not yet proven. Do not assume dynamically-sized heterogeneous ASTs are available; measure what pure Koru can express.

Hard done-gates:

1. Pure `.k` Koru only; no authored Zig.
2. Do not invent Koru syntax. Inspect passing regression tests first.
3. Do not implement evaluator, bridge dispatch, durable memory, vocabulary validation, or execution semantics.
4. Do not weaken strict parser semantics, opacity rules, or existing conformance behavior.
5. Run the oracle red and classify every red as missing Aburo implementation, API-design gap, upstream Koru type/parser gap, harness/toolchain gap, or spec-open/undecided.
6. Do not fix implementation or upstream gaps in this contest.
7. Commit the red suite and red-board artifact with required World Model/Membrane sections.

A precise red board is success. A green board earned by weakening the oracle is failure.
