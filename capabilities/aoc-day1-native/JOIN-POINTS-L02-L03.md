# L02/L03 evaluator join points

Written 2026-12-01 in lane worktree `aburo-l02-l03-parse` (branch
`l02-l03-parse-lowering`). This file is the contract between the L02/L03
parse+lowering lane (this lane) and the evaluator state+arithmetic lane
(concurrent, owns `src/evaluator.k` mutable-state semantics). The evaluator
lane must not re-derive any of this structure; it consumes these rows.

## Lowering row surface consumed by the evaluator

All spans source-global end-exclusive. Sentinel -1 means absent. Operators:
1 `+`, 2 binary `-`, 3 `*`; -1 marks a leaf row. Leaf kinds follow the
evaluator-state-arithmetic design: 1 binding reference, 2 integer literal,
3 capture-field read.

- `capcount`, `capitems[32]`, `capnamestarts[32]`, `capnameends[32]` —
  capture root introduction rows: owning item + exact root spelling span.
- `seedcount`, `seedcaptures[64]`, `seedordinals[64]`, `seedfieldstarts/ends[64]`,
  `seedexprs[64]` — seed writes per capture: which capture row, written-order
  ordinal within the seed block, field path span, root row of the seed
  right-hand-side expression tree.
- `writecount`, `writeitems[64]`, `writeblocks[64]`, `writeordinals[64]`,
  `writepathkinds[64]` (1 = qualified capture-field target),
  `writepathstarts/ends[64]`, `writeroots[64]`, `writerhsexprs[64]` —
  atomic-update write rows. **writeblocks is the snapshot unit**: writes
  sharing one block identity compose against one pre-update snapshot (the
  evaluator lane's class-2/3 semantics). writeroots is the resolution edge
  write → capture row, joined by exact spelling at lowering. Unqualified
  writes never appear here — they are composition-refused at lowering
  (C-057) and only bump refusalcount.
- `exprcount`, `expropers/exprlefts/exprrights/exprleafkinds/exprleafstarts/
  exprleafends[64]` — flat expression rows. Binary rows carry oper + left/right
  row indices; leaf rows carry leafkind + exact spelling span. The tree shape
  IS the precedence/associativity ruling (parse-owned, left-associative fold
  projected from the right-recursive grammar chain); the evaluator walks
  left/right and never reconsiders precedence. Leaf spans are how the
  evaluator joins leaf identity: literal text (kind 2) is the integer
  spelling itself; capture-field reads (kind 3) carry the full dotted path
  span and resolve through the same spelling discipline as writeroots.
  Binding references (kind 1) are plain binding spellings for programs that
  write them in native positions — none in the L02 vertical, rows exist for
  the evaluator's uniform walk.

## Explicitly NOT here (evaluator-owned, per the design doc)

- Pre-update snapshot values, class 2 atomic ordering semantics, class 3
  read-your-write semantics — the rows carry block identity + ordinals only.
- Integer VALUES — no literal is evaluated anywhere in parse/lowering.
- Overflow/domain failure classes 6-12 — evaluator-dynamic, out of lane scope.
- Invocation-argument arithmetic — L03 is native positions only (seed/write
  right-hand sides); argument positions still carry the typed-argument
  protocol rows unchanged.

## Refusal accounting

`refusalcount` now aggregates: pre-existing lowering refusals (unbound chain
etc.) + unqualified capture writes (one per suppressed write row) + capture
root collisions (one per colliding pair class). Refused writes are absent
from write rows entirely — a write row that may not run is a lie about the
schedule.
