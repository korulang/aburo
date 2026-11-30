# SCENE.md — Aburo

> Read-many, write-rarely. Two clocks: this scene is slow and sticky; the existing scene is fast and live. Scouts get the ideal user, never this file. The scene condenses from the membrane. This is a seed, planted from the founding conversation rather than a complete condensed vision.

## North star

Aburo is the younger sibling of Koru: a small interpreted composition language, implemented in pure Koru, for operating persistent resource bridges — and eventually for manipulating programs as first-class values without inheriting Koru's whole compile-time machinery.

## Ideal users

The primary user is an agent — human or model — operating live resources through a Koru resource bridge. They need to invoke capabilities, bind results, handle outcomes, inspect what exists, and compose partial programs safely across turns. They should never need to understand compiler internals or host implementation substrate to use the language.

The secondary user is the Koru systems programmer. For them, Aburo is a forcing function: every missing dynamic value, string, map, parser, error, environment, or AST capability exposes what Koru's standard library still owes.

## Loose directions

- **Executable spec before implementation.** The contract in `SPEC.md` becomes real through machine-readable grammar and conformance probes, not through porting the old interpreter.
- **Pure Koru implementation.** Aburo runs through a Koru resource bridge. Lower substrates are hidden implementation details, not language surface.
- **Explicit dataflow.** Direct values that cross pipes are named. Branch outcomes are predicted or handled visibly. Hidden results are not composition.
- **Lenient execution, strict meaning.** Partial programs and isolated failures are normal; semantic sloppiness is not.
- **Program values as the long arc.** Aburo may become Koru's humane compile-time manipulation layer only after the interpreter nucleus is honest.
- **Compiler bootstrap as aspiration, not first milestone.** Parser and compiler-pass migration are north-star directions gated by oracles, not excuses to skip the small nucleus.

## What it says no to

- Aburo as “Koru Wire,” a Koru subset, or a starter language.
- Zig as part of Aburo's language contract.
- Implicit/taught `ok` arms for direct returns.
- Chaining direct results without explicit binding.
- Trailing pipes that secretly merge newline-separated sibling items.
- Fetch-a-manual escape hatches or second channels around the composition surface.
- Importing Koru's open compile-time/effect-control machinery merely because loops or effects are useful.
- Big-bang compiler rewrites or benchmark claims before correctness gates exist.

## Tending log

- 2026-11-30 — seed planted during ADD installation from the founding Aburo conversation.
