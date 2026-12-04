---
artifact: evaluator-state-arithmetic-design
status: design-pinned-spelling-independent
tree-at-baseline: 912b0be
branch-at-design: state-arith-design
created: 2026-12-03
oracle: none — no oracle may be spelled until Lars rules surface spellings
---

# Evaluator mutable-state and arithmetic evidence design

## Verdict

Mutable state is **evaluator-owned mutable evidence keyed by static
state-root introduction identity, deliberately outside the `(node,
generation)` instance key namespace**. A capture cell or store is one
container per program; activation generations share it in instance-scan
order. This is not a gap in the activation key model — it is the semantic
point of an accumulator: L05's streaming increment oracle only means anything
because generation `g+1` reads what generation `g` wrote. Generation-keying
the cells themselves would make cross-generation accumulation
inexpressible.

Arithmetic results join the existing i64 denotation plane as **inline
plain-int values carrying membrane tag 1** — the same representation class
`literal-int` already produces. No token minting, no second plane, no
provenance identity beyond the evidence rows. Overflow is **loud, never
wrapping**: a new failure class at the evaluating instance, no partial
result escapes.

Lowering's structural-only discipline
(`concepts/frag-lowering-carries-disposition-never-value`) survives
unchanged, because expression trees, mutation intents, and control nesting
are all **structure**: operator identity, operand edges, write-target paths,
guard ordering, body membership. Every value consequence — arithmetic, tag
checking, overflow, snapshotting, write application, guard truth, capacity
— stays evaluation-time.

Nothing here is a spelling. Every construct is named abstractly
(capture-root introduction, update block, store construction, operator
node). L02–L08 implement mechanically against this document once Lars rules
the surface spellings; any lane that finds itself inventing semantics not
pinned here has hit a design defect and must stop rather than improvise.

## Exact ownership rows

Row widths follow the current fixed-width slice (64/32/16). The ownership
model does not depend on those capacities being final, exactly as the
activation design ruled for its own rows.

### Lowering-owned structural rows (new carriage, all structure never value)

```text
exprcount: i64
exprnodes[64]:        owning static schedule node of the expression root
expropers[64]:        abstract operator identity, or -1 for a leaf row
exprlefts[64]:        left/first operand expr row, or -1
exprrights[64]:       right/second operand expr row, or -1
exprleafkinds[64]:    0 none/operator, 1 binding reference, 2 literal,
                      3 capture-field read, 4 store-index read, 5 store count
exprleafstarts[64]:   exact provenance span start (literal/reference/path)
exprleafends[64]:     exact provenance span end
exprresolveinvocations[64]: structural resolution edge for kind-1 leaves,
                      joined exactly as argresolveinvocations today
exprpositions[64]:    where the expression root sits: update-block RHS,
                      guard, index, iteration bound — abstract position kind
exprordinals[64]:     written-order ordinal inside multi-expression positions
                      (guard order, multi-field update order)
```

Operator identity is an abstract integer joined once from the exact operator
spelling span at lowering time, in the same discipline as `armeffects`:
evaluation never reparses operator text. Precedence is parse-owned tree
shape; by the time lowering rows exist, the tree **is** the precedence
ruling, so the evaluator walks operands and never knows precedence exists.

```text
writecount: i64
writenodes[64]:       owning static schedule node of the update block
writeordinals[64]:    written-order ordinal of the write inside its block
writeroots[64]:       resolution edge to the static introduction node of the
                      target state root (capture or store) — structural join
writepathkinds[64]:   1 capture field, 2 store indexed row field,
                      3 store insertion, 4 store row count read target — etc.
writepathstarts[64]:  exact provenance span of the field/index path text
writepathends[64]:    exact provenance span end
writeindexexprs[64]:  expr row of the index expression for indexed targets,
                      or -1
writerhsexprs[64]:    expr row of the right-hand-side expression
writeblocks[64]:      block identity: writes sharing one update block carry
                      one block row number, so the evaluator can snapshot
                      and apply them as one atomic unit
```

Control nesting extends the existing arm-membership discipline:

```text
nodecontrols[64]:     control-construct row owning this schedule node,
                      or -1 — parallel to nodearms
controlkinds[32]:     1 bounded iteration, 2 guard dispatch, 3 conditional
controlguardexprs[32]: first expr row of the guard list for kind 2/3,
                      guards chained in written order by exprordinals
controldomainexprs[32]: expr rows of the iteration domain for kind 1
controlbodies[32]:    structural body membership, same derivation pattern
                      as arm body membership from nodeedgefrom
```

All of this is reprojection of parse evidence plus structural joins.
No byte is read outside exact provenance spans; no value is computed.

### Evaluator-owned mutable state rows

```text
staterootcount: i64
staterootnodes[32]:      static introduction node of the capture/store root
staterootkinds[32]:      1 capture, 2 store, 3 grid
storecapacities[32]:     declared capacity for kind 2/3 (1 when omitted,
                         per ruled C-050)
storecounts[32]:         live row count for kind 2 — mutated by insertion
cellvalues[N]:           flat field-value rows, indexed by a per-root base:
                         capture fields in lowering-derived field order,
                         store rows as (row, field) pairs in row order
```

The exact flat-row encoding of `cellvalues` is implementation mechanics;
the ownership ruling is what this design pins: **the evaluator owns cell
state, keyed by the static introduction node of the root, with no
generation column**. There is exactly one row set per root per evaluation
record. The generation key never appears in a state row, and absence of
that column is the design — not a missing feature.

### Evaluator-owned mutation evidence rows (output)

```text
mutationcount: i64
mutationnodes[64]:       static node of the update block instance
mutationactivations[64]: generation key of the mutating instance, or -1
mutationblocks[64]:      lowering block identity
mutationroots[64]:       state root written
mutationordinals[64]:    write ordinal within the block
mutationdenotations[64]: the i64 value actually stored
```

One row per applied write, in application order. Mutation evidence is
positive evidence of what happened — it is emitted **after** application,
so a row means the write is permanent in this evaluation record.

## Q1 — Capture cells across activation generations

### Ownership and keying

A capture cell comes into existence when its root-introduction instance
evaluates (the seed). The key is the static introduction node alone.
Because capture root names are program-unique by ruling (SPEC §9.2, C-061),
the static node is a complete key: no collisions, no shadowing machinery,
no qualification algebra beyond the write-path join lowering already owns.

The cell is **not** instance-keyed. Bindings and receipts are keyed
`(node, generation)` because each activation's invocation is a distinct
causal event. A capture cell is the opposite shape: one container whose
entire purpose is to accumulate across causal events. Keying it by
generation would require a cross-generation merge rule that does not exist
in any ruled surface — that merge rule would be invented semantics.

### Visibility ordering

Visibility is derived, not ruled separately: the evaluator scans instances
in dispatch-decision order (the activation design's in-place expansion,
each generation's handler chain completing before the next begins). A read
resolves against the cell state as it stands at that point in the scan.
Therefore:

- a write inside generation `g` is visible to every later instance in scan
  order — later nodes of generation `g` itself, all of generation `g+1`,
  and the terminal outcome body;
- activationless static work preceding the effect arm sees only writes
  sequenced before it — since activations expand at the arm position,
  static work before the arm sees the seed value or nothing;
- the terminal body, ordered after all activation instances of its
  producer, reads the final accumulated state. This is what makes L05's
  `3` honest rather than accidental.

There is no visibility ambiguity because the ruled vertical is strictly
sequential. If a future lane admits concurrent or interleaved activations,
this entire section needs a new ordering ruling first — the sequential
scan is the load-bearing wall.

### Pre-update snapshot semantics inside one activation

One update block is one atomic simultaneous assignment, matching the Koru
emitter fix (`8fae7fe74`, `frag-a-write-target-reads-the-incoming-cell`):

1. **Read phase.** Every RHS expression of every write in the block is
   evaluated against the incoming cell state. Additionally — this is the
   half the Koru emitter originally got wrong — every **write-target
   computation** is resolved against the incoming state too: an indexed
   target's index expression names the row in the pre-update snapshot, not
   the row visible after a sibling write in the same block moved a cursor.
2. **Apply phase.** Only after every RHS value and every target address is
   staged are the stores applied, in written ordinal order. Since all
   targets and values are already fixed, application order cannot affect
   the outcome; ordinal order is pinned for evidence determinism, not
   semantics.
3. **Atomicity.** A failure during the read phase — unresolved operand,
   tag mismatch, overflow — means **zero** writes from that block apply.
   Partial mutation from one block is ruled out by construction: there is
   no interleaving of reads and stores within a block. This is the
   evaluator-side meaning of "snapshot-style updates avoid
   ordering-dependent partial mutation" (SPEC §9.2).

Within one activation instance, distinct update blocks are still ordinary
sequential program order: block two reads what block one wrote. Snapshot
semantics is block-scoped, not activation-scoped.

### Permanence and the rollback question

**Mutation is permanent once applied.** There is no rollback anywhere in
this model, for three pinned reasons:

- the yield-only effect surface has no cancellation-with-undo semantic;
  cancellation stops future work, it does not reach backward;
- update blocks are atomic, so there is no partial-write state to roll
  back — the unit of atomicity is already the block;
- failure suppression (activation design §failure keys) stops the
  remainder of the handler chain and the item, but mutations already
  applied are evidence of what genuinely happened before the failure.
  Rewinding them would make the mutation evidence rows lie.

C-046 leaves exact cancellation behavior open; what this design pins is
that whatever cancellation is ruled to mean, it operates on **future
instances**, never retroactively on applied writes. If Lars rules
generation-local rollback instead, that is a semantic fork of the same
rank as the activation ordering fork — not an implementation detail.

### Seed, lifetime, death

The seed write is the first mutation evidence row for the root, emitted
when the introduction instance evaluates. Reads before the seed instance
are structurally impossible in a well-formed schedule (the introduction
precedes consumers in scan order, same edge discipline as bindings); a
read resolving to a root whose seed never evaluated — because its item
failed or never routed — is unresolved evidence, class 2 family, never a
zero or a default. Death is end of evaluation record; cross-turn/session
persistence is runtime/session evidence outside this slice, exactly as
prior-turn binding visibility already is.

## Q2 — Computed denotations

Arithmetic produces denotations no capability ever emitted. They join the
**same i64 plane** as every other denotation, as **inline plain-int values
carrying membrane tag 1** — bit-for-bit the representation `literal-int`
already produces for source literals. The reasoning:

- plain values cross by value
  (`concepts/frag-plain-values-cross-by-value`): an integer **is** its
  denotation in this plane, not a token standing for it. Literals already
  behave this way; computed integers are the same kind of thing;
- there is nothing to mint. Token identity exists for opaque receipt
  payloads because the evaluator must not inspect them. A computed value
  is the opposite: the evaluator produced it by inspection and arithmetic.
  Giving it a token would invent an indirection with no owner;
- downstream consumers cannot tell the difference between a literal-fed
  argument and a computed argument, which is correct — there is no
  semantic difference to tell.

**Identity**: a computed denotation carries no identity beyond its value.
Two computations producing `4` are the same denotation `4`, indistinguishable
and interchangeable. Provenance lives in the evidence rows (dispatch
arguments, mutation rows), never in the denotation.

**Operand legibility**: arithmetic may only consume denotations with known
plain-int evidence:

- literal leaves — tag 1 by construction;
- computed values — tag 1 by construction;
- capture/store cell contents — whatever was stored, checked per read;
- receipt/delivery payloads — **only** when tag evidence crosses in the
  execution context (`deliverytags` already exists; receipt kind evidence
  does not cross the evaluator signature yet — a documented seam
  extension, one added input row parallel to `receiptdenotations`).

An opaque or unknown-tagged operand is not reinterpreted, not treated as
zero, not truncated — it is a loud failure (class 6 below). The current
slice's rule that receipt-backed references are opaque survives intact
until receipt kind evidence crosses; arithmetic over delivery payloads is
admissible immediately because `deliverytags` is already input evidence.

This is the point where the evaluator stops being purely opaque-passage —
and it is honest about it: the header comment of `src/evaluator.k` today
says denotations are opaque tokens **at this seam**. Arithmetic is the
first seam where evaluation itself produces and inspects values. That is
not scope creep; it is what the native-computation lane is for
(SPEC §10.1: arithmetic belongs to the separate native-computation
expression lane, which is exactly this one).

## Q3 — Width, overflow, and what the evidence row records

**Width: i64 everywhere.** The evidence plane is i64 end to end; there is
no narrower arithmetic in the evaluator. Narrower source-level types
(i32 pressure in SPEC examples) are a value-model ruling Lars has not made;
the evaluator does not simulate widths it cannot verify. If a narrowing
ruling arrives, it lands as explicit narrow/widen operator identities in
lowering's `expropers` — visible operations, never implicit truncation.

**Signedness: two's-complement i64.** Arithmetic can produce negative
values even though source literals are currently unsigned-only — `0 - 4`
is legitimate computed arithmetic. Membrane transport of negative
plain-int values is downstream pressure the membrane lanes own; the
evaluator's denotation plane already carries `-1` as an absence key, which
is an evidence-encoding concern, not a value-restriction: absence keys
live in row slots, computed values live in denotation slots, and the two
never share a comparison. (Documented watchpoint: any future seam that
uses `-1` as absence inside a denotation slot must be revisited once
negative computed values flow. Current seams do not.)

**Overflow: loud, never wrapping.** Every arithmetic operator evaluates
with overflow detection; on overflow:

- no result denotation is produced — the computation does not partially
  succeed;
- a failure row is emitted at the evaluating instance:
  `failurenodes` = static node, `failureactivations` = current generation
  key, class 7 (lane-internal integer, not final SPEC vocabulary);
- item-local stopping applies exactly as for existing failure classes:
  the rest of the activation's handler chain is suppressed, the owning
  item's continuation is suppressed, siblings survive;
- if the overflowing expression was inside an update block's read phase,
  the atomicity rule applies — zero writes from that block.

Wrapping is forbidden because a wrapped value is a lie about arithmetic:
it would flow into comparisons, indices, and frequency counts and produce
confident wrong evidence — exactly the degraded-path shape the
no-fallbacks rule exists to prevent. Saturating is forbidden for the same
reason plus one: it is not even the operation that was written.

**Division**: lane-internal pinning — truncating division matching host
`@divTrunc` semantics, division by zero is its own loud failure class
(8). This pinning is vertical evidence subject to Lars's value-model
ruling, same status as the integer failure classes. Day 1's critical path
(`+`, `*`, comparison) does not depend on it.

**Division and remainder, evolved 2026-12-04** (lane: `divmod-arithmetic`,
oracle `capabilities/aoc-day1-native/l03_division_modulo_oracle.k`):
the pinning above is now measured end-to-end, not only lane-internal.
Three semantic decisions pinned honestly, each the hardware/Zig-parity
choice:

- **Truncation direction: toward zero.** `/` is exact integer division
  matching host `@divTrunc`: `(0 - 13) / 4` is `-3`, never the floored
  `-4`. Toward-zero is what every hardware division instruction and every
  C-family language does; a flooring division would silently disagree
  with the host the evidence plane is compiled against.
- **Remainder sign follows the dividend.** `%` is remainder matching host
  `@rem` (the C-parity choice), not `@mod`: `(0 - 13) % 4` is `-1`, never
  the divisor-signed `3`. The identity `a == (a / b) * b + a % b` holds
  for every nonzero `b` exactly because both operators choose the same
  truncating convention — mixing `@divTrunc` division with `@mod`
  remainder would break it.
- **A zero divisor is class 8 in either operator, always loud.** There is
  no silent zero, no saturating result, no wraparound: `13 / 0` and
  `13 % 0` both emit exactly one failure row, class 8, at the evaluating
  instance, with the atomicity rule suppressing the enclosing update
  block's writes. Class 8's table row below already read "division by
  zero"; this evolution widens it to mean **zero divisor in `/` or `%`**
  rather than multiplying a parallel class for the same failure fact.
  One overflow corner is pinned with the same honesty as multiplication:
  `MIN / -1` overflows (class 7, no result); `MIN % -1` is exactly `0`
  and is not a failure — the remainder of any division by `-1` is zero.

Precedence is parse-owned tree shape, unchanged in kind: `/` and `%` join
the multiplicative stratum with `*`, above `+`/`-`, left-associative
inside the stratum. By the time lowering rows exist the tree is the
precedence ruling; the evaluator never knows precedence exists.

**Bitwise operators and shifts, evolved 2026-12-04** (lane:
`bitwise-operators`, oracle
`capabilities/aoc-day1-native/l03_bitwise_oracle.k`): `&`, `|`, `^`,
`<<`, and `>>` join the same i64 evidence plane as bit-representation
operations, not arithmetic overflow surfaces. `&`, `|`, and `^` compose
the two's-complement representation directly and cannot overflow. `<<`
is bit movement: bits shifted out are gone, and shifting into the sign
bit is representation (`1 << 63` is MIN), never class 7. `>>` is
**logical** right shift over the 64-bit representation: measured host
Zig signed `>>` is arithmetic (`-8 >> 1 == -4`), so the evaluator
bitcasts to u64, shifts, and bitcasts back (`-8` logical-right `1` is
`9223372036854775804`). This is the unsigned-style bit manipulation MD5
and logic-circuit shapes need, honestly named as representation
semantics rather than a simulated narrower width.

Shift amounts are valid exactly in `0..63`. Negative or larger amounts
are loud failure class 13 before the host shift or narrowing cast
executes; there is no modulo-64 masking, because a masked amount would
be a different operation than the one written. Zig's runtime shift
amount type for i64 is u6, so 64 cannot even represent a valid host
shift amount; the guard is semantic evidence, not inherited crash
avoidance.

Precedence strata are traditional bit-manipulation strata, all
left-associative inside one stratum: multiplicative, additive, shift,
`&`, `^`, `|`. The tree remains parse-owned evidence; the evaluator
still never knows precedence exists. Infix `|` has no collision in the
admitted expression positions of this slice: write RHS expressions end
at physical end-of-line, index expressions close at `]`, for-bounds at
`..`/`)`, and guard operands at the comparison/`]`; no expression is
pipe-terminated. Chain and arm pipes live outside the expression
grammar. A future same-line expression-to-chain surface would be a new
Lars-ruling collision, not a latent ambiguity here.

**u32-width modular arithmetic, evolved 2026-12-04** (lane:
`u32-wrapping`, oracle
`capabilities/aoc-day1-native/l03_u32_wrapping_oracle.k`): u32-width
wrapping arithmetic is a **program-level discipline composed from the
already-ruled i64 plane operators, not an evaluator semantic**. The
evaluator gains nothing: no new operators, no width-suffixed spellings, no
capture/store field width declarations, no narrowing simulation. The
composition law, pinned by the oracle end-to-end:

- **Modular reduction mod 2^32 is the explicit mask `& 4294967295`.**
  This is not a fallback for a missing width feature and not a simulated
  narrower type: it is modular arithmetic written in primitive operations
  whose meaning is already ruled. Reduction is exact bit composition over
  the two's-complement representation. Values in the u32 plane are always
  non-negative i64 in `[0, 2^32)`; sign never enters the width.
- **Reduction may be deferred across additions within i64 headroom**,
  because reduction mod 2^32 is a ring homomorphism: masking once after a
  chain of additions is bit-exactly the step-masked accumulation whenever
  every unmasked partial sum stays inside i64. Four in-width addends reach
  at most 2^34 — fifty-nine bits of headroom. The oracle pins once-masked
  and step-masked evidence agreeing exactly (2515098112 both ways). The
  headroom analysis is part of the program's honesty: a lane deferring
  reduction past what i64 can carry has written an overflowing program,
  and class 7 correctly refuses it.
- **32-bit left rotation is shift/or/mask composition**:
  `((x << s) | (x >> (32 - s))) & 4294967295` for `x` in width and `s` in
  `1..31`. The ruled logical right shift is exactly what rotation needs;
  bits rotated out of the low 32 rise into bits 32..62 of the i64
  representation through `<<` (never the sign bit: maximum bit index is
  31 + 31 = 62) and the final mask discards them. `s == 0` is not an MD5
  shape and needs no ruling.
- **Bitwise NOT inside the width is `x ^ 4294967295`** — the complement
  in exactly the low 32 bits. High bits of an in-width operand are zero,
  so the XOR cannot manufacture out-of-width bits. The MD5 round-one
  boolean function `(b & c) | ((b ^ 4294967295) & d)` and its standard
  optimized form `d ^ (b & (c ^ d))` are pinned agreeing exactly.
- **The plane did not become wrapping.** Raw i64 overflow remains loud
  class 7 with no result (oracle U32-006), and — the decisive edge — the
  product of two full-width u32 operands overflows i64 *before any mask
  can reduce it* (4294967295² ≈ 1.8e19 > 2^63 − 1), so true mod-2^32
  multiplication of full-width operands is **not expressible** in this
  plane (oracle U32-007, class 7). MD5 never multiplies. If a future lane
  needs width-aware modular multiplication, or any narrowing the program
  cannot compose within i64 headroom, that is a Lars value-model ruling
  exactly as the narrowing paragraph below already pins — visible narrow/
  widen operator identities, never implicit truncation.

Why the rejected alternatives are rejected. Width-suffixed operators or
width-declared capture/store fields would be **new surface spellings —
Lars's territory** — buying exactly nothing for MD5: every operation MD5
performs (addition, rotation, boolean functions) composes inside i64
headroom with zero evaluator work, and a width declaration would only
automate the mask the program can already write explicitly. Modular-arithmetic
builtins would mint evaluator vocabulary for what is already expressible,
and worse would hide the width discipline inside evaluator magic rather
than leaving it as inspectable program structure. Silent evaluator-side
u32 wrapping — making class 7 width-dependent — is rejected for the same
reason wrapping was rejected at i64: a wrapped value is a lie about
arithmetic, and an implicit one doubly so. The honest shape is the one
where the program says exactly what it means: reduce where reduction is
meant, visibly.

**What the evidence row records**: the failure row's existing columns —
static node, class, generation — are sufficient. The failing operator and
operands are recoverable through the static node join into lowering's
expression rows plus the mutation/scan evidence already emitted. A
separate operand-dump column is rejected: evidence rows record what
happened, and nothing happened — that is the point of loud failure.

## Q4 — Store rows as evaluator state

A store is evaluator-owned mutable state under exactly the capture
ownership model, with collection semantics added:

```text
key:        static introduction node of the store construction — same
            program-unique root discipline (C-059/C-060)
capacity:   declared at construction; omitted capacity means 1 (C-050)
count:      live row count, mutated by insertion, read as an expression
            leaf kind
row state:  flat field-value cells per (row, field), row index explicit
```

Rulings:

- **Capacity-explicit, enforced at evaluation time.** Insertion at
  `count == capacity` is loud failure class 9 at the mutating instance.
  There is no silent growth — capacity is language surface (C-047), so
  growing past it would be a fallback path hiding a real limit — and no
  silent drop.
- **Indexed read** of a row at or above live count is loud failure
  class 10, never zero-row synthesis. Rows below count always exist:
  insertion is append-ordered and dense in this slice; removal/reordering
  semantics are SPEC-open and not needed by L02–L09, so the honest slice
  is append-only dense rows. When removal is ruled, this section evolves.
- **Structured writes** to store row fields follow the capture update
  block rules exactly: same snapshot semantics, same atomicity, same
  mutation evidence rows with `writepathkinds` distinguishing the target.
- **Insertion** is a write kind with its own evidence rows: it mutates
  count and the new row's fields as one atomic unit. An insertion's field
  values are read against the pre-insertion snapshot like any other RHS.
- **Permanence**: identical to captures — applied insertions and writes
  are permanent for the evaluation record; no rollback, failure stops
  future work only.
- **Grid**: same model with fixed dimensions and no count/insertion
  surface. Not on the L02–L08 path; noted so the row schema does not
  preclude it.

Interaction with activation generations is the capture answer verbatim:
one container, scan-order visibility, terminal body reads final state.
L08's capacity-overflow oracle and L09's scan composition derive directly:
the scan is bounded iteration over `0..count` reading rows in index
order, which is ordinary expression evaluation over cell state once
bounded `for` exists.

## Q5 — What lowering must carry beyond structure

The answer is: nothing beyond structure — but the structure itself gets
three new shapes. The boundary test stays the existing one: would owning
this fact make lowering depend on runtime values, bridge vocabulary, or
execution order? If no, it is legitimate carriage.

**Lowering carries:**

1. **Expression trees, fully resolved.** Operator identity (abstract,
   spelling-joined once), operand edges, leaf kinds, leaf resolution edges
   (same structural join as argument references today), exact provenance
   spans. Precedence and grouping are already tree shape — the evaluator
   never sees a flat token stream and never reparses.
2. **Mutation intents.** Write rows: target root resolution edge, path
   kind and path provenance, index expression edge, RHS expression edge,
   ordinal within block, block identity. Lowering owns *what* writes exist
   and *where they point structurally* — never whether they succeed, what
   they read, or what they store. Fully-qualified path enforcement
   (C-057/C-058) is a static structural check and belongs here as a
   lowering-originated composition refusal, not a runtime failure.
   Root-name collisions (C-059–C-061) are likewise static refusals —
   they are detectable without execution, so they never reach the
   evaluator as failure rows.
3. **Control-flow nesting.** Control construct rows parallel to arm rows:
   kind, guard expression edges in written order, iteration domain edges,
   body membership derived from edge structure exactly as arm bodies are
   derived today. Nesting is representable because membership is a row,
   not a position — a node inside a `for` inside an effect arm carries
   both its arm row and its control row.

**Stays evaluation-time:**

- every value computation: arithmetic, comparison, guard truth;
- every tag check and every operand-legibility verdict;
- overflow detection, division-by-zero;
- snapshotting, staging, and application of writes;
- capacity and index bounds enforcement;
- generation minting, instance expansion, iteration activation counts,
  budget enforcement;
- all ordering decisions.

The clean test that the split is honest: lowering's output for a program
containing `count + 1` must be identical in shape whether the program
eventually overflows or not. Structure is value-independent; anything
value-dependent does not cross.

One documented structural-honesty requirement: expression trees inside
update blocks, guards, indices, and iteration domains are **native
positions** — they are not invocation arguments, so the ruled prohibition
on rich expressions in invocation arguments (SPEC §10.1) is untouched.
L03 pins exactly this: expressions live in capture-update RHS, guards,
indices, and for-bounds; invocation argument posture is unchanged unless
separately ruled.

## Q6 — Failure-class taxonomy extensions

Lane-internal integer encodings, vertical evidence, not final SPEC
vocabulary — same status as classes 4/5 in the activation design. The
taxonomy splits on a sharper line first:

**Static composition refusals (lowering-owned, no instances exist):**

- unqualified capture field write (C-057);
- capture/store/grid root-name collision (C-059/C-060/C-061);
- malformed write path, write to non-container root;
- structurally impossible expression shapes the grammar refuses.

These never reach the evaluator. They parallel the existing
lowering-originated unbound-chain refusal.

**Dynamic evaluation failures (evaluator-owned, instance-keyed):**

| class | name | meaning |
|---|---|---|
| 1–5 | existing | unchanged from the activation design |
| 6 | operand-legibility mismatch | arithmetic/comparison over an opaque or unknown-tagged denotation |
| 7 | arithmetic overflow | i64 overflow in any operator; no result produced |
| 8 | zero divisor | division or modulo with a zero divisor — lane-internal division/remainder semantics, see Q3 |
| 9 | store capacity overflow | insertion at count == capacity |
| 10 | store index out of range | indexed access at or above live count |
| 11 | unseeded state read | read of a root whose seed never evaluated in this record — unresolved evidence, same family posture as class 2 |
| 12 | iteration budget exhaustion | bounded-iteration or scan work exceeding admitted evidence capacity — the honest loud edge behind L06's budget evidence |
| 13 | invalid shift amount | shift amount outside 0..63 — negative or too large; no modulo masking, no host trap |

All thirteen follow the existing propagation discipline: generation-keyed
when inside an activation, item-local stopping, siblings unpoisoned,
nonmatching arm/control bodies expose no latent failures. Classes 6–11
inside an update block's read phase additionally suppress the whole
block's writes (atomicity, Q1) — this is not a new failure behavior, it is
the read-phase failure ordering already pinned.

Deliberately absent: no "type error" class. Tag/legibility mismatch (6) is
the whole honest surface of type failure in this slice because plain-int
is the only value representation evaluation understands. When the value
model is ruled, class 6's meaning widens; it does not multiply into a
parallel taxonomy.

## Lane mapping — what L02–L08 implement against

| lane | uses of this design |
|---|---|
| L02 capture skeleton | Q1 ownership/keying/seed/death; single-write update blocks; class 11; static refusals for unqualified writes and collisions |
| L03 integer arithmetic | Q2 computed denotations; Q3 overflow/width; expression tree carriage (Q5.1); classes 6/7/8 |
| L04 comparison + switch | guard expression edges and written-order guard evaluation (Q5.3); comparison operators as ordinary arithmetic-class ops over the same operand rules |
| L05 capture in streamed activations | Q1 visibility ordering across generations; permanence; terminal-reads-final-state |
| L06 bounded integer-range for | control rows kind 1, domain expression edges; iteration activation is instance expansion over a computed — not static — count; class 12 |
| L07 nested control activation | control membership as rows (Q5.3) composed with generation-keyed instance expansion; the nested-expansion ordering work this design explicitly does **not** pin — L07's oracle must pressure it |
| L08 integer-row store core | Q4 entire; classes 9/10; insertion/write evidence rows |

L09/L10 are consequences: L09 composes L06+L08 mechanically, L10 is the
multi-field snapshot oracle already pinned semantically in Q1's read/apply
split — its oracle is the direct test of the Koru-emitter-fix parity.

## Explicitly not pinned here

- all surface spellings — Lars's ruling, Q2–Q7 of the lane-order document;
- nested-control instance expansion ordering: how control-body instances
  interleave with generation expansion when iteration nests inside effect
  arms. The single-producer vertical does not derive it. L07 exists to
  pressure exactly this; designing it now would invent semantics ahead of
  evidence, the same failure the activation design refused at its own
  ordering fork;
- narrowing/widening integer types, negative literal spellings, floats,
  text — value-model rulings;
- removal/reordering store semantics — append-only dense rows are the
  honest slice;
- cross-turn/session state persistence — runtime/session evidence outside
  this slice;
- while-loop budgeting beyond class 12's existence — not on the Day 1
  critical path.

## Implementation breakdown once spellings are ruled

1. **Expression tree carriage.** Parse projection of operator/leaf rows
   with exact spans; lowering reprojection plus leaf resolution joins.
   Pure structure — no evaluator change yet. Controls: all existing
   execution-red oracles green unchanged.
2. **State root rows.** Capture/store introduction recognition through
   parse/lowering as static rows; evaluator state-row allocation at
   introduction instances; seed mutation evidence.
3. **Expression evaluation walker.** Recursive operand walk over expr
   rows producing i64 + tag, with overflow detection and operand
   legibility checks; failure classes 6/7/8 wired into the existing
   item-local stopping discipline.
4. **Update block execution.** Read-phase staging of RHS values and
   write targets, apply phase in ordinal order, atomicity on read-phase
   failure, mutation evidence emission. L10's multi-field oracle is the
   direct pin.
5. **Store state.** Capacity/count/row cells, insertion, indexed access,
   classes 9/10.
6. **Control rows.** Guard evaluation in written order, bounded iteration
   domain evaluation, control body membership joins in the instance scan.
7. **Generation integration.** State reads/writes in the instance scan at
   scan-order position; no generation columns anywhere in state rows.
8. **Controls throughout**: every pre-state execution-red oracle stays
   green with state rows empty — the same discipline as the activationless
   `-1` columns in the activation lane.

Each step is independently testable against its lane oracle once spellings
exist, and no step requires reordering: the dependency order is the lane
order L02→L08, with L08 parallel after step 5 as the lane-order document
already rules.

## L07 nested-control expansion-ordering ruling

Nested control instances expand in **lexical completion order inside the
activation scan**:

1. Evaluate the bounded iteration domain once for the enclosing activation.
2. Expand the half-open range in ascending index order.
3. Execute the complete `each` body for one iteration — guards in written
   order, at most the first true guard's writes, otherwise the default —
   before starting the next iteration.
4. Execute the loop `done` body once after the final iteration completes.
5. Nested writes and continuations inside one body complete before any
   dependent continuation of that body.

The loop payload is bound only inside `each`; it is absent in `done`. An
outer arm payload remains bound throughout the loop. Iteration counts above
the admitted evidence capacity, negative ranges, or unreadable bounds fail
with the existing iteration/operand failure classes; after the first control
failure, later control bodies are suppressed rather than exposing latent
failures.

For this vertical, control body membership is structural lowering evidence
carried by exact arm provenance spans, guard-to-arm join rows, bounded-for
rows, and `armcontrolparents` — one parent edge per arm row, derived once by
lowering from lexical indentation. The evaluator consumes those parent edges
as ancestry; it does not derive membership from item order, runtime values,
or its own indentation scan. The `nodecontrols` row schema above remains the
wider design shape for explicit per-node control ownership, but L07's
admitted oracle contains only arm-bodied control and therefore needs no
additional per-node ownership column to execute honestly.
