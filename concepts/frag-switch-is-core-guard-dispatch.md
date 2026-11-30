---
type: belief
id: frag-switch-is-core-guard-dispatch
provenance: switch adoption and spec ruling, 2026-11-30
ts: 2026-11-30
tags: [aburo, control-flow, switch, branch-names, guards]
---

# Switch is core guard dispatch

Aburo treats `switch` as a language-owned control form rather than a user-space convenience or general pattern-matching admission. The ruled shape is scope-wide guard dispatch with no scrutinee: guards evaluate in written order against ambient bindings, the first true guard wins, and `default` closes the cascade. This is the flat form of nested `if`/`else` dispatch, not a pattern matcher.

The same ruling separates branch-name encoding from branch semantics. `[pattern]` and `` `pattern` `` are equivalent source encodings for opaque branch names; neither implies destructuring or generalized matching. This distinction matters because transform-like dispatch surfaces need data-bearing branch names while Aburo still defers general pattern matching.

Open pressure: exact integration with wire-item layout and expression grammar remains to be pinned by conformance probes. This belief would be wrong if guard dispatch is later shown to belong outside the core language, or if opaque branch names cannot be supported without importing Koru machinery Aburo deliberately excludes.
