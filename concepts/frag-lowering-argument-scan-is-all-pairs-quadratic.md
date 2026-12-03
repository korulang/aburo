---
type: belief
id: frag-lowering-argument-scan-is-all-pairs-quadratic
provenance: parser-scale benchmark measurement, 2026-12-03
ts: 2026-12-03
tags: [aburo, lowering, scaling, performance, evidence-tables]
---

Lowering's schedule construction is an unconditional all-pairs scan over
invocations times arguments. The main loop in `src/lowering.k` nests
`for(0..argumentcount)` inside `for(0..invocationcount)` and runs
membership testing plus `resolve-walk` per pair, so cost grows with the
product of the two honest totals — including rows beyond the fixed table
capacities, because both loop bounds are the honest counts rather than the
clamped row counts.

Measured on the parser-scale benchmark (chain_items workload, min of 3
process runs, ReleaseFast): the lowering increment over parse scales 66us,
516us, 11,348us, 204,440us at 8, 32, 128, 512 invocations — ratios 7.8x,
22x, 18x per 4x scale, against the 16x pure-quadratic prediction, trending
toward 16x as `resolve-walk`'s per-pair cost clamps at the 64-row node
table. Capture-block workloads with zero invocations scale linearly
(4.4x-5.5x per 4x), isolating the quadratic term to the invocation/argument
join. At 512 invocations lowering is 27x the parse cost of the same source
and the gap widens quadratically.

Parse and itemize are linear in source size at every measured scale; the
superlinear front-end cost is lowering's alone, and it is structural — a
nested-loop join shape — not constant-factor sloppiness. Any execution
ambition past a few dozen invocations lives or dies on replacing the
all-pairs membership scan with an indexed join.
