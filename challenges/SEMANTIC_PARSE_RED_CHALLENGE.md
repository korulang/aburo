---
challenge: semantic-parse-red
kind: chain-stage
status: standing
yields: one red-first semantic parse-projection oracle plus measured grammar/tree gap classification
catalog: ../capabilities/semantic-parse-red
family: aburo-runtime
stage: 18
created: 2026-11-30
---

*Walker context: strict recognition, itemization, multi-pattern scan, and span-bearing parse trees are green. The next question is whether those trees carry enough structure to project Aburo's machine items: verbs, bindings, chains, arms, and exact source spans.*

---

## The brief (sealed — you are the contestant)

You ARE the contestant. Encode the first red-first semantic parse-projection oracle.

Read `SPEC.md`, `src/itemizer.k`, `conformance/itemizer_conformance.k`, `span-red/tree_traversal.k`, Koru regression `641_033_parse_tree_node_spans`, and `capabilities/span-red/RED-BOARD-2026-11-30.md`. Work only in the checkout/worktree named by the commissioner.

Build the smallest honest pure `.k` suite probing whether the current Aburo line grammar plus span-bearing `std/parser` trees can project machine-readable semantic evidence. Probe at minimum:

- bare invocation verb and exact span;
- explicit direct-result binding name and exact span;
- a two-step pipe chain preserving both invocation nodes in order;
- leading outcome/effect arm kind, branch name, payload binding, and ownership span;
- sibling item positions when combined with itemizer boundaries;
- malformed item isolation without collapsing sibling evidence;
- whether parse-tree child order and text spans are sufficient, or whether the grammar collapses needed structure.

Hard done-gates:

1. Pure `.k` Koru only; no authored Zig.
2. Do not invent Koru syntax. Inspect passing parser regression tests first.
3. Do not implement evaluator, bridge dispatch, durable memory, or vocabulary validation.
4. Do not weaken strict `std/parser` semantics or the itemizer's opacity rules.
5. Run the oracle red and classify every red as missing Aburo implementation, grammar-design gap, upstream `std/parser` gap, harness/toolchain gap, or spec-open/undecided.
6. Do not fix upstream or grammar gaps in this contest.
7. Commit the red suite and red-board artifact with required World Model/Membrane sections.

A precise red board is success. A green board earned by weakening the oracle is failure.
