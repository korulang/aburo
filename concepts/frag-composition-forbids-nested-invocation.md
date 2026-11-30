---
type: belief
id: frag-composition-forbids-nested-invocation
provenance: typed argument protocol ruling, 2026-11-30
ts: 2026-11-30
tags: [aburo, composition, arguments, expressions, program-representation]
---

Nested invocation does not belong inside Aburo argument expressions. A shape such as `consume(value: other-verb(p))` hides invocation order, side effects, binding introduction, failure ownership, and transformation structure inside an expression. The honest shape is explicit composition: `other-verb(p): binding |> consume(value: binding)`.

This is not a temporary parser limitation. It is a shaping rule for the language and its program representation. Flat composition makes dataflow visible, gives every invocation a stable place in item/step structure, and keeps surgical program transformation tractable. The initial argument protocol therefore contains named fields, literals, binding references, and field access — not calls, closures, or general expression machinery.

Open pressure: arithmetic and comparison still need a native-computation lane for capture updates and control forms. That lane must be designed through its own vertical rather than smuggled into bridge argument grammar. This belief would be wrong if nested invocation can be admitted without obscuring evaluation order or damaging the first-class program representation, but the burden of proof is high.
