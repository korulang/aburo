---
name: aburo-toolchain
description: Orientation map for the Aburo language repository — current state, source of truth, verification posture, and project-specific traps. Read first before working here.
---

# aburo-toolchain — the existing-scene map

This repository is **spec-first with a first executable implementation slice**. `src/itemizer.k` is a pure `.k` structural itemizer, and `suite.k` is a Koru-native conformance suite using the adjacent koru-libs `koru/regressions` runner. There is no evaluator, resource-bridge dispatch, durable binding model, or execution semantics yet.

## Source of truth order

1. `SPEC.md` — the language contract. Authority markers matter: RULED, INHERITED, PROPOSED, ASPIRATIONAL, OPEN.
2. `SCENE.md` — the slow north star and what the project says no to.
3. `README.md` — public identity and implementation thesis.
4. `.claude/ARBITER_DRIVEN_DEVELOPMENT.md` — the working methodology.
5. `concepts/` — durable belief lineage once the membrane grows.

When prose and executable probes eventually disagree, the executable probe wins after review. Until probes exist, do not treat prior Koru-bridge implementation behavior as Aburo doctrine; it is evidence marked INHERITED at most.

## Commands that exist now

```bash
/Users/larsde/src/koru/zig-out/bin/koruc suite.k test
/Users/larsde/src/koru/zig-out/bin/koruc suite.k test --tag aburo-itemizer
(cd parser-red && /Users/larsde/src/koru/zig-out/bin/koruc suite.k test)
(cd span-red && /Users/larsde/src/koru/zig-out/bin/koruc suite.k test)
(cd semantic-parse-red && /Users/larsde/src/koru/zig-out/bin/koruc suite.k test)
git status --short
git log --oneline
node .claude/skills/membrane/hooks/test/hook-test.mjs .git/hooks/commit-msg.cjs
```

The full unfiltered suite is the ledger-writing board: it updates `.koru-regressions/latest.json` and compares the previous complete run as NEW/FIXED/REGRESSION. A filtered run never writes the ledger. A filter matching no cases is refused rather than silently green. Generated `backend.zig`, `build.zig`, `a.out`, `.zig-cache`, `zig-out`, and ledger files are local build/test artifacts, not authored source.

There are four current boards. The root `suite.k` is the green implementation board: rows there mean the implementation currently satisfies them. `parser-red/suite.k`, `span-red/suite.k`, and `semantic-parse-red/suite.k` began as independent falsifier boards and are now green progression records. Run each subdirectory board from inside its own directory so it gets its own ledger and does not clobber the root board.

`src/itemizer.k` now uses Koru's guard-dispatch `switch()` for ordered classification and scanner state dispatch. That means the current implementation depends on the upstream `switch` feature; do not "fix" it back into nested `if` chains. If `switch` misbehaves, pin the upstream Koru gap rather than routing around it in Aburo.

## Canonical standard

`SPEC.md` is the canonical standard-in-progress. Its conformance matrix is the minimum executable discrimination surface for the first implementation nucleus; C-001 through C-004 are the first probes, not the whole matrix. `SCENE.md` is the product boundary. Every subagent must read both before writing language semantics.

## Project traps

- **Do not port the old interpreter wholesale.** It is reference evidence, not the authority.
- **Do not teach implicit `ok`.** Direct results bind with `): name`; `ok` was a synthetic implementation accident.
- **`produce() |> ...` is illegal.** A direct value crossing a pipe must be explicitly bound.
- **Trailing `|>` does not merge newline items.** Itemization is structural.
- **Automatic durable minting is not hidden dataflow.** It makes terminal bare calls inspectable; it does not excuse dropping a value inside a chain.
- **Aburo's implementation contract is pure Koru.** The authored implementation tree is `.k` only — no Zig source files in this repo. Zig may exist beneath the Koru toolchain, but it is not Aburo's language surface.
- **Do not invent syntax.** OPEN means unresolved, not permission to improvise.
- **User-defined verbs are implementation-defined.** `=`, `->`, and `=>` are semantic implementation markers; public verb contracts are projected, not restated.
- **`if`, `for`, and `while` are language-owned control constructs.** Exact grammar is still open; `while` must remain budgeted/interruptible.
- **Yield-only effect branches are initial surface.** `! each`/`| done` style repeated delivery is legal, but handlers cannot return continuations into producers; bidirectional Koru effects are out of scope.
- **Do not flatten mixed effect/outcome protocols.** `| done` after an effect handler is ambiguous in a flat line; multi-line leading arms are canonical while nesting grammar is pinned.
- **No Koru destructuring or forced punning in arm bindings.** Bind the whole payload and access fields explicitly as `binding.a`.
- **No general mutable variables.** `const` is immutable naming; capture/store/grid are first-class language constructs; `stored` writes update store/grid; no reactivity, proto machinery, SOA contract, or heap-list type.
- **Nested captures are required and always named.** Capture fields are fully qualified in reads and writes; unqualified capture routing is ruled out. Capture root names share the state-container uniqueness rule.
- **State-container root names are unique per program/session.** Store/store, grid/grid, and store/grid collisions are refused rather than resolved through shadowing.
- **No import system.** Programs are single top-to-bottom units; capabilities come from bridge vocabulary, not source imports.
- **Bridge-mandated effects.** Aburo has runtime machinery; pure worldless computation is outside the initial milestone, but there is no FFI/native host interface. Resource minting and external side effects require the Koru resource bridge, which may also serve compiled Koru programs directly.
- **Phantom custody is runtime-tracked, not statically spelled.** Resource parameters use base types; ordinary resource verbs discharge through the bridge; use-after-close/double-close are machine-inspectable runtime failures; teardown auto-drains only canonical resources and must never choose between ambiguous dischargers.
- **The compile-time vision is aspirational.** Program manipulation and compiler migration must not distort the first resource-bridge nucleus.
- **The membrane gate is mandatory.** Every commit needs both `## World Model` and `## Membrane` sections.

## Immediate seam

The current implementation seam is the consumable parse API needed by the evaluator nucleus. Already landed: machine-readable structural itemization, direct invocation/binding grammar evidence, outcome/effect arm ownership spans, sibling failure isolation, complete/partial verdicts, and span-bearing parse-tree evidence. Still absent: evaluator, host dispatch seam, durable bridge bindings, vocabulary validation, and execution semantics.
