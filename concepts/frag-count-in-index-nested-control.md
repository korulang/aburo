---
type: belief
id: frag-count-in-index-nested-control
provenance: day3 divisor bisection lane, 2026-12-05
ts: 2026-12-05
tags: [aburo, evaluator, control, store, index-expression, semantics-gap]
---

An indexed store read whose index expression nests the store's own count
metadata leaf — `powers[powers.count - 1].value` — mis-evaluates inside
nested control (stream-arm done-chained bounded for, switch arm, insert
initializer), while the same program with a payload-binding index
`powers[k - 1]` evaluates exactly. Measured 2026-12-05 on main 5b73818:
the doubling insert `value: powers[powers.count - 1].value * 2` writes
rows 1,0,2,0,4 over iterations k=0..4 where honest doubling is 1,2,4,8,16;
`powers[k - 1]` in the identical shape writes exactly 1,2,4,8,16, and
both `powers.count + 100` as a bare initializer leaf and
`powers[0].value + 100` as a fixed-index initializer read are correct.
The gap is therefore neither count visibility nor store-read visibility
in insert initializers but specifically the count leaf nested inside the
index expression. A second unseparated gap rides the same vertical: in a
wide loop (130 iterations) rows inserted inside the loop read back zero
at late iterations and count metadata reads zero, while rows inserted
before the loop read correctly throughout — store state written inside
long-running control does not stably read back. Neither gap is routed
around: both are pinned red-first and the end-to-end oracle stays red
until the evaluator is fixed.

A third measured topology gap layers on both (2026-12-05, same lane):
splitting the fused build+consume loop into a narrow build loop whose
done arm chains the wide consumer loop is refused at contract derivation
with driver class 23 before any evaluation — control loops chained off
another loop's done arm are unsupported topology today. The fused loop
is therefore the only currently-derivable shape for build-then-consume
in one activation, and it is exactly the shape the first two gaps
corrupt. The day3 vertical is blocked on the conjunction, not on any
one seam.
