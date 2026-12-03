# JOIN-POINTS — L04 comparison+switch, L06 bounded-for, L08 integer-row store

Lowering-evidence contract for the control/store surface, extending
JOIN-POINTS-L02-L03.md. Same discipline: parse projects byte-exact rows,
lowering carries them into execution-input shape, owns structural resolution
edges and composition refusals, never evaluates. The evaluator lane joins
meaning; this document is the row-level handoff.

## New/changed surface

### Expression table additions (shared [64]i64 tables, pass-order rows)

- leafkind **4 = indexed store-row read** (`freqs[0].count` shape). The leaf
  span covers the full indexed path. On leaf rows (oper -1) the otherwise
  unused `exprlefts[row]` slot carries the index expression's tree ROOT row;
  -1 when absent. Index expressions are full additive expr trees in the same
  table, projected recursively.
- leafkind 3 (dotted capture-field read) also covers store METADATA reads
  like `freqs.count` — parse cannot and does not distinguish; root-spelling
  resolution is evaluator/lane business.
- Expression rows append in PASS order (capture pass first, control/store
  pass second), NOT scan order. Join by row index only, never position.

### Guard rows (L04) — [32]i64 tables

- `guardcount`, per guard arm in scan order: `guardlinestarts/ends` (the
  guard arm's source line span, end-exclusive), `guardcmpopers` (1 `==`,
  2 `>`), `guardlefts`/`guardrights` (operand expr tree root rows).
- Guards require a comparison operator grammatically; comparison is
  non-associative and never nests inside arithmetic (precedence stratum
  below additive, guard-position only).
- `guardarms[32]` — lowering resolution edge: arm row index joined by exact
  numeric line-span equality against `armstarts/armends`; -1 when the arm
  row is absent (overflow). Written order is scan order; first-true-wins
  and later-guard-non-evaluation are evaluator semantics over this order.
- `switch()` itself remains an invocation row (verb spelling evidence);
  its control meaning is evaluator business. Scrutinee-less form only.
- REFUSAL: a `default` arm with any later arm in the same owning item is a
  non-final-default composition refusal, +1 per offending arm.

### For rows (L06) — [16]i64 tables

- `forcount`, per `for(lo..hi)` line: `foritems` (owning item row),
  `forlinestarts/ends` (line span), `forloexprs`/`forhiexprs` (bound expr
  tree root rows). Half-open integer range; bounds are full additive exprs.
- Activation is arm-carried: `! each i` payload binding rides the existing
  arm rows (`payloadstarts/ends`); `| done` is an ordinary arm. Ordered
  activations are evaluator semantics.
- REFUSAL: block-bodied `for(...) {` (C-018) — `forblockcount` counts
  recognized block-headed lines; each adds one composition refusal.

### Store rows (L08)

- `storecount` [16]: `storeitems` (owning item), `storenamestarts/ends`
  (root spelling), `storecapstarts/ends` (capacity literal span — integer
  literal text, not an expr tree).
- `storefieldcount` [64]: `storefieldstores` (store row), `storefieldordinals`
  (written order), `storefieldstarts/ends` (field name spans). Type
  ascriptions (`i64`) are not yet carried — documented pressure.
- `insertcount` [16]: `insertitems`, `insertnamestarts/ends`;
  `insertstores[16]` — lowering resolution edge, insertion root spelling →
  store row, -1 unresolved.
- `insertfieldcount` [64]: `insertfieldinserts` (insert row),
  `insertfieldordinals`, `insertfieldstarts/ends`, `insertfieldexprs`
  (value expr tree root rows).
- `storewritecount` [64]: `storewriteitems/blocks/ordinals` (block identity
  per `stored {` opener, arm-introduced or freestanding),
  `storewritepathstarts/ends` (full indexed path spans),
  `storewriteindexexprs` (index expr tree root rows), `storewriterhsexprs`
  (rhs tree roots), `storewriteroots` — lowering resolution edge: root
  segment (bytes before first `[` or `.`) spelling → store row.
- QUALIFICATION: stored write paths must be indexed AND fielded
  (`freqs[0].count`). Parse marks `storewritequalifieds`; unqualified rows
  are composition-refused and DROPPED at lowering, +1 refusal per row —
  C-054 discipline mirroring C-057 capture writes.
- REFUSALS: store root collisions within the store namespace (C-059/C-060),
  and across the capture/store state-container namespace (C-061), one per
  colliding pair class.

### Arm-introduced write blocks

`|> captured {` / `|> stored {` arm bodies open structured write blocks
owned by the arm's item. Interior field lines project write rows exactly as
freestanding blocks (captured writes into the L02 write rows, stored writes
into the storewrite rows). Block identity increments per opener.

## Non-goals (unchanged)

No evaluation, no branch selection, no trip counts, no storage, no capacity
enforcement, no guard short-circuiting. Nested parens inside guard
expressions currently mis-trigger the nested-invocation byte scan and
suppress the line's invocation rows — documented pressure, not silent: such
lines yield no invocation evidence. `switch`/`for`/`store`/`insert`/`stored`
verb-shaped user invocations outside their control spellings are not
reserved beyond the grammar shapes above. Typed argument projection inside
GUARD-arm bodies (`value>guardarm` tree shapes) is not yet wired into the
tree-line-argument walk — invocations there carry byte-scan rows but not
typed argument rows; documented pressure, the lane vertical uses block
actions.
