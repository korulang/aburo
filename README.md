# Aburo

Aburo is an interpreted composition language for persistent resource bridges.

It is a Koru-family language, implemented in Koru, but it is **not Koru**. Koru is the older sibling: compiled, static, open-ended, and comptime-capable. Aburo is the younger sibling: interactive, partial, lenient in execution, strict in meaning, and designed for agents and humans operating live resources.

The name comes from Yoruba **àbúrò**, meaning a younger sibling. The relationship is the point: Aburo shares Koru's invocation-and-composition lineage without pretending to be a subset, profile, wire encoding, or starter version of Koru.

## Design center

Aburo programs are partial compositions sent to a resource bridge. They name values explicitly, compose outcome branches, coexist as independent items in one turn, and leave durable results available in the bridge environment.

Aburo exists to make resource control legible:

```text
produce(): payload |> consume(value: payload)
```

```text
fetch-repository(owner: "korulang", name: "koru")
| found repo |> inspect(repo)
| missing _ |> report-missing()
```

The surface is intentionally small. Aburo does not aim to reproduce Koru's comptime system, open effect machinery, or full general-purpose control-flow extensibility. Selected control forms may exist as closed interpreter primitives when they serve resource composition.

## Status

This repository contains the language contract in `SPEC.md` and the first measured implementation slices in `src/`: parsing/lowering/evaluator rows plus `src/membrane.k`, the thin envelope membrane surface. The membrane slice is vertical evidence, not a finished runtime: it carries dense evaluator capability and field ordinals through the registered-capability substrate, accepts only inline plain integers in the fixed eight-row projection, copies terminal outcome identity through typed ordinal receipts, preserves the evaluator schedule node as receipt correlation, and rejects every other kind loudly. It contains no verb spelling table, source reparse, AST invocation, session/rN binder, or capability-specific produce/consume logic.

The specification remains a draft seeded from design discussion and measured behavior in the prior Koru resource-bridge interpreter. It is normative only where it says so; open questions are marked explicitly rather than hidden.

## Intended implementation thesis

Aburo should be implemented in pure Koru. It is not a freestanding host-native interpreter: Aburo runs through a Koru resource bridge, and the bridge is part of the language's execution contract. The authored implementation tree is `.k` Koru source only — no Zig source files in this repository. Whatever substrate Koru itself uses beneath that bridge is an implementation detail, not part of Aburo's language surface.

Execution is bridge-first. Aburo has its own parser, evaluator, and runtime machinery, but it has no FFI and no native host-resource interface outside the Koru resource bridge. It cannot mint resources or cause external side effects except through bridge dispatch. That bridge is more general than Aburo and may also be used directly by compiled Koru programs. It is closer to a contractful capability interface than a raw FFI boundary: it carries outcomes, effects, resource custody, lifecycle metadata, and machine-inspectable failures. A small Koru program can expose the resources of a world — files, parsing, puzzle capabilities, application services — and then let Aburo compose them.

The parser should use `std/regex` for terminal recognition and `std/parser` for grammatical structure where practical, extending them where Aburo's partial-input and error-recovery semantics require it.

That implementation work is itself a forcing function for Koru's standard library. It should not be treated as a port of the existing bridge interpreter. The existing interpreter is evidence and reference material, not the design authority.
