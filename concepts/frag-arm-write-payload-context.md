---
type: belief
id: frag-arm-write-payload-context
provenance: payload-binding arithmetic lane, 2026-12-04
ts: 2026-12-04
tags: [aburo, evaluator, capture-write, activation, payload-binding, arithmetic]
---

Arm-bodied capture-write expression evaluation has two context inputs, not
one: the evaluator-owned mutable-state snapshot and the lexical payload
bindings in scope at that arm. The state snapshot alone is insufficient
evidence. In streamed effect activations the delivery payload introduction is
spelled on the arm (`! line l`), while its value lives in the activation row;
write execution must join both rows and pass the exact spelling span plus the
activation denotation into the write block's expression evaluator. Otherwise
arithmetic over the payload is operator-independent class-6 illegibility even
though insertion rows and nested control expansion already carry the same
binding through their own paths.

This is not a lowering or arithmetic-semantics gap. Lowering already carries
arm payload spans and expression leaves; activation matching already carries
payload denotations; `eval-expr-bound` already resolves exact-span lexical
bindings. The seam is the arm-write scheduler: it must wire existing evidence
together rather than reparse source, synthesize a binding, or route programs
through insertion/control shapes.

Open pressure: terminal outcome-arm payload bindings are not yet wired by the
same scheduler path, and nested control bindings already stack through the
control executor. The belief would be wrong if payload visibility were ruled
to belong only to nested control expansion rather than ordinary arm write
blocks; the measured oracle is the ordinary streamed write block.
