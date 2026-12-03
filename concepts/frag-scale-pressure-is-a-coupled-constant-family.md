---
type: belief
id: frag-scale-pressure-is-a-coupled-constant-family
provenance: cell-width-1024 lane, 2026-12-04
ts: 2026-12-04
tags: [aburo, evaluator, fixed-tables, scale, capacity]
---

A fixed table's width is never one constant. The evaluator's 64-cell state
table presented as a single number, but widening it to 1024 exposed two more
constants coupled to the same scale pressure, invisible until the first one
moved: the `cap64` index clamps on cell-slot computations in the expression
read paths (correct row values silently clamped to cell 63, corrupting
control flow downstream), and `valid-itercount`'s 64-iteration guard on
bounded-for execution (any store scan over more than 64 rows failed class 12
every generation). Neither is a semantics redesign; both are the same fixed
width wearing a different spelling. The unit of widening is the constant
family, not the table type spelling.

The irreducible why is that clamps and guards are width arithmetic that does
not name the table. A type spelling `cells: [64]i64` greps cleanly; `n > 63`
and `count <= 64` do not announce which table they defend. The only honest
survey is by dataflow — every clamp, guard, and zero constructor on the
index or value path of the widened table — not by type name. Measured
2026-12-04: after the type spellings moved, cap256 with 79 distinct rows
still failed class 12 at line ~126 (clamps) and then line ~264 (iteration
cap) before going correct at 600 lines with both widened.

Measured again in the AoC 2015 Day 2 lane on 2026-12-03: the first
capture-only arithmetic formulation was semantically small enough to read as
one obvious program, yet lowering reported 204 expression rows against the
64-row expression-table family and the evaluator failed class 6 before any
host or driver failure. The green vertical did not come from hiding puzzle
arithmetic in the host; it came from making common arithmetic structure
explicit in capture state (`lw`, `l+w`, `h*m`) so the same computation was
not re-lowered in every branch. Fixed-width expression capacity is therefore
not merely an implementation detail behind the evaluator boundary: it is a
visible composition budget that shapes how honest Aburo arithmetic must be
factored, while the puzzle semantics remain in source.

This belief would be wrong if a width were genuinely referenced from exactly
one constant site — in which case widen the constant and no survey is
needed — or if clamps on the widened path were ruled semantic boundaries
rather than mechanical indexing safety, in which case moving them is a
redesign and belongs in a different lane.
