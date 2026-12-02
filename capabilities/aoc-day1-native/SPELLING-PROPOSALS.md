---
artifact: aoc2026-day01-native-spelling-proposals
status: provisional-review-document
measured-tree: 7dc1c4fd386239125a3a2c01c20473adfe057683
measured-branch: spelling-proposals
created: 2026-12-03
---

# AoC Day 1 native Aburo — PROVISIONAL minimal-spelling proposals

**Nothing in this document is ruled.** Every spelling below is a proposal for Lars to accept, reject, or correct. It is not implementation permission, not a conformance oracle, and not evidence that the current parser accepts these programs. No oracle files are written here.

Review protocol: one **yes / no / correction** per L-section is enough. A yes approves only the minimal surface written in that section for the named lane; it does not approve anything listed as OPEN. Five-minute path: read the decision map, the one spelling block plus numbered rules in each L-section, then write the consolidated yes/no sheet; examples and oracle assertions are the pin-down detail behind each answer.

## Decision map

| question from `LANE-ORDER.md` §5 | lane section here | proposed answer needing ruling |
|---|---|---|
| Q1 input contract | none | Not ruled here. Examples use an abstract integer-line producer only so capture/control examples are concrete; a Q1 rejection does not invalidate L02-L08 spellings. |
| Q2 capture scope/lifetime | L02 | Program/session-scoped named capture roots; visible in later sibling items, effect handlers, and terminal arms; die at complete-program/session end. |
| Q3 capture update surface | L02 | Bare `captured { ... }` blocks; every read/write path fully qualified; multi-field writes use pre-update snapshot semantics. |
| Q4 integer expressions | L03 | Signed-i64 literals and `+`, `-`, `*` with parentheses in native positions only; invocation arguments do not become expression positions. |
| Q5 conditional form | L04 | `switch()` first, effect-position branch actions first; no `if` or `while` on the Day 1 critical path. |
| Q6 iteration/store/layout | L06-L08 | Half-open integer-range `for`; append-only integer-row store core; relative four-space nested-arm ownership. |
| Q7 effect mutation ordering | L05 | Deliveries activate handlers sequentially in emission order; each `captured`/`stored` block is atomic, and blocks inside one activation are ordered. |

## Shared spelling constraints

- Native structured blocks use braces and newline-separated fields or writes. These braces do not create control bodies.
- Control protocols remain leading-line arm protocols. In particular, block-bodied `for { ... }` stays refused under SPEC C-018 (`SPEC.md:698-699`).
- All examples are **provisional spelling illustrations**, not executable Aburo and not oracle source.
- Koru regression shapes below are references for pressure only. They are host-language evidence, not authority that Aburo has these spellings: `320_102` capture snapshot (`input.k:23-26`), `320_099` nested-loop indentation (`input.k:12-17`), `320_190` `switch()` guards (`input.k:13-18`), `320_138` effect-position exclusivity (`input.k:19-21`), and `320_184` bounded-for continuation (`input.k:17-19`).

## L02 — capture skeleton

**Review answer:** yes / no / correction: __________  — **PROVISIONAL**

### Proposed minimal spelling

```text
capture(acc) {
    count: 0
}

captured {
    acc.count: acc.count + 1
}

print-int(value: acc.count)
```

Exact proposed rules:

1. `capture(<root>) { ... }` introduces one named mutable capture cell and seeds every field.
2. `captured { ... }` is the only capture-write surface. Its write paths and every capture read are fully qualified as `<root>.<field>`.
3. One update may write several fields and several named capture roots. All right-hand sides read the pre-update snapshot; writes then apply together.
4. Capture roots share the state-container uniqueness discipline with store/grid roots. A collision is a refusal, not shadowing.
5. A capture is visible to later sibling items, `!` handlers, and terminal arms in the same complete program/session. It dies at the end of that program/session.

### Examples in that spelling

Example 1 — seed, update, terminal-position read:

```text
capture(acc) {
    count: 0
}

captured {
    acc.count: 7
}

print-int(value: acc.count)
```

Example 2 — two fields read from one pre-update snapshot:

```text
capture(best) {
    first_id: -1
    second_id: -1
}

captured {
    best.second_id: best.first_id
    best.first_id: 57
}
```

If yes, this leaves `best.first_id == 57` and `best.second_id == -1`; it never reads the just-written first field.

Example 3 — two capture roots in one atomic snapshot update:

```text
capture(left) {
    total: 1
}
capture(right) {
    total: 10
}

captured {
    left.total: right.total
    right.total: left.total + 1
}
```

If yes, the result is `left.total == 10`, `right.total == 2`.

### SPEC authority constraining it

- `capture` is first-class mutable state, with exact grammar open (`SPEC.md:478-482`).
- Updates in effect handlers require deterministic ordering/cancellation behavior (`SPEC.md:484`).
- Capture fields are always read/written through fully qualified paths; unqualified routing is ruled out (`SPEC.md:486-492`).
- Multi-root writes and pre-update snapshot reads are required direction (`SPEC.md:490`).
- C-045 requires seed/update/terminal-read shape; C-056/C-058 require nested named captures and snapshotting; C-057 refuses unqualified writes; C-061 refuses capture root collisions (`SPEC.md:726-727`, `SPEC.md:737-742`).

### Genuinely OPEN

- Exact nested-capture lifecycle grammar. This proposal covers multiple named roots, not per-iteration or lexically nested capture construction.
- Whether capture construction may appear inside a user-defined verb body once user-defined verbs exist.
- Cross-turn/session persistence. This proposal is only complete-program/session lifetime.
- Type ascription and non-integer capture fields.

### Smallest oracle assertions this spelling would pin

- `CAP-SPELL-001`: Example 1 is accepted and terminal output evidence is exactly `7`.
- `CAP-SPELL-002`: Example 2's final pair is `(57, -1)`, proving snapshot rather than sequential write visibility.
- `CAP-SPELL-003`: Example 3's final pair is `(10, 2)`, proving cross-cell pre-update snapshotting.
- `CAP-SPELL-004`: `captured { count: 1 }` is refused as an unqualified capture write.
- `CAP-SPELL-005`: two live `capture(acc)` roots are refused as a state-container collision.

## L03 — integer arithmetic in native positions

**Review answer:** yes / no / correction: __________  — **PROVISIONAL**

### Proposed minimal spelling

```text
acc.count + 1
(acc.first_count + acc.second_count) * 3
-1
```

Exact proposed rules:

1. Bare decimal integer literals are signed i64 values; an initial `-` writes a negative literal.
2. Operators in the first vertical are binary `+`, binary `-`, and `*`, plus parentheses. Unary negative is part of the literal spelling only.
3. Precedence is `*` before `+`/`-`; `+` and `-` associate left-to-right. Parentheses override.
4. Expressions may appear in capture seeds, `captured`/`stored` right-hand sides, store indices, `for` bounds, and comparisons in `switch` guards.
5. Invocation arguments remain the typed argument protocol: literals, binding references, and field access only. Fully qualified capture/store read paths are field-access-shaped arguments, not arithmetic; `print-int(value: 1 + 2)` is refused unless a later ruling expands that protocol.
6. Arithmetic is signed-i64 arithmetic. Overflow is a loud machine-readable evaluation failure, never wraparound.

### Examples in that spelling

Example 1 — capture increment program:

```text
capture(acc) {
    count: 0
}

captured {
    acc.count: acc.count + 1
}

print-int(value: acc.count)
```

Example 2 — precedence and parentheses are different results in one program:

```text
capture(acc) {
    plain: 0
    grouped: 0
}

captured {
    acc.plain: 2 + 3 * 4
    acc.grouped: (2 + 3) * 4
}

print-int(value: acc.plain)
print-int(value: acc.grouped)
```

If yes, the output evidence is `14` then `20`.

Example 3 — signed literal in a native seed:

```text
capture(best) {
    first_id: -1
    first_count: 0
}

print-int(value: best.first_id)
```

### SPEC authority constraining it

- `sum { a: i32, b: i32 } -> a + b` is only a pressure example, not ratified operator grammar (`SPEC.md:336-340`).
- Arithmetic, comparison, operators, and richer expressions are outside the initial invocation-argument protocol and belong to the native-computation expression lane (`SPEC.md:568`).
- Nested invocation inside argument expressions is already ruled illegal (`SPEC.md:552-564`).
- C-022/C-023 require direct verb-definition pressure and local type-ascription pressure, but do not pin this lane's operator surface (`SPEC.md:703-704`).

### Genuinely OPEN

- Division, remainder, bitwise operators, comparison-as-expression, boolean connectives, and mixed-width arithmetic.
- Whether postfix type ascription such as `32[i64]` is required in this lane or deferred to user-defined verbs.
- Exact public failure class/vocabulary for overflow and division-by-zero if division is later admitted.
- Whether invocation arguments ever widen to full expressions.

### Smallest oracle assertions this spelling would pin

- `INT-SPELL-001`: `2 + 3 * 4` evaluates to `14`; `(2 + 3) * 4` evaluates to `20`.
- `INT-SPELL-002`: `10 - 4 - 3` evaluates to `3`, proving left associativity.
- `INT-SPELL-003`: `-1 + 2` in a native position evaluates to `1`.
- `INT-SPELL-004`: `acc.count + 1` is legal in a `captured` right-hand side and terminal evidence observes the increment.
- `INT-SPELL-005`: `print-int(value: 1 + 2)` is refused as outside the invocation-argument protocol.
- `INT-SPELL-006`: an overflowing i64 addition produces machine-readable failure evidence and no partial capture write.

## L04 — comparison plus `switch` conditional

**Review answer:** yes / no / correction: __________  — **PROVISIONAL**

### Proposed minimal spelling

```text
switch()
| [acc.count == 0] |> captured {
    acc.count: 1
}
| [acc.count > 0] |> captured {
    acc.count: acc.count + 1
}
| default |> captured {
    acc.count: 0
}
```

Exact proposed rules:

1. `switch()` has no scrutinee. Each `[ ... ]` guard is a comparison expression evaluated in the ambient scope.
2. First-vertical comparisons are `==` and `>` between integer expressions.
3. Guards are evaluated in written order; the first true guard selects exactly one branch; later guards are not evaluated.
4. `default` is guardless and may appear only as the final arm.
5. The first oracle surface pins effect-position actions after `|>`. Value-producing `->` switch composition is not part of L04.

### Examples in that spelling

Example 1 — equality match program:

```text
capture(scan) {
    hit: 1
    marker: 0
}

switch()
| [scan.hit == 1] |> captured {
    scan.marker: 7
}

print-int(value: scan.marker)
```

Example 2 — first true guard wins even though both are true:

```text
capture(acc) {
    count: 5
    marker: 0
}

switch()
| [acc.count > 1] |> captured {
    acc.marker: 1
}
| [acc.count > 0] |> captured {
    acc.marker: 2
}
```

If yes, `marker == 1` only.

Example 3 — default closes:

```text
capture(acc) {
    count: 0
    marker: 0
}

switch()
| [acc.count == 1] |> captured {
    acc.marker: 1
}
| default |> captured {
    acc.marker: 9
}

print-int(value: acc.marker)
```

### SPEC authority constraining it

- `switch` is language-owned structured control, not user-space keyword machinery (`SPEC.md:373-390`).
- `switch` is scope-wide guard dispatch with no scrutinee, written-order guards, first true guard, and guardless final `default` (`SPEC.md:390-401`).
- C-086 says `switch()` guard dispatch is legal and first-true wins (`SPEC.md:767`).
- Koru passing reference: `320_190` uses `switch()` with bracket guards (`input.k:13-18`); `320_138` pins effect-position exclusivity when two guards are true (`input.k:19-21`).

### Genuinely OPEN

- `<`, `>=`, `!=`, boolean `and`/`or`/`not`, and comparisons over non-integers.
- Value-producing `->` branch composition and whether switch is expression-shaped.
- Whether `default` is required for exhaustiveness in any context. Koru's passing `320_138` has no default, so this proposal does not require one.
- `if` and pattern matching. They are deliberately not needed for Day 1 frequency upsert/top-three selection.

### Smallest oracle assertions this spelling would pin

- `SWITCH-SPELL-001`: an equality-true guard runs its action exactly once.
- `SWITCH-SPELL-002`: with both `x > 1` and `x > 0` true, only the first action runs; the second capture write is absent.
- `SWITCH-SPELL-003`: with all guarded comparisons false, `default` runs exactly once.
- `SWITCH-SPELL-004`: guard-order evidence shows a later guard is not evaluated after an earlier true guard.
- `SWITCH-SPELL-005`: a non-final `default` is refused as malformed switch layout.

## L05 — capture inside streamed effect activations

**Review answer:** yes / no / correction: __________  — **PROVISIONAL**

### Proposed minimal spelling

```text
capture(acc) {
    count: 0
    last: -1
}

int-lines()
! each id |> captured {
    acc.count: acc.count + 1
    acc.last: id
}
| done |> print-int(value: acc.count)
```

Exact proposed rules:

1. `! each id` activates once per delivery, sequentially in producer emission order, before the terminal outcome is routed.
2. Capture roots declared in the program/session are visible inside the handler without capture aliasing.
3. Each `captured` block is atomic: either all its writes apply or none do.
4. Multiple write blocks inside one activation execute in composition order. Failure stops that activation/item loudly at the failure point; already-committed earlier blocks are not rolled back.
5. Terminal `done` is routed only after the producer's terminal receipt arrives and all admitted delivery activations before it have completed.

### Examples in that spelling

Example 1 — count three deliveries:

```text
capture(acc) {
    count: 0
}

three-ints()
! each id |> captured {
    acc.count: acc.count + 1
}
| done |> print-int(value: acc.count)
```

If the producer emits three deliveries, output evidence is `3`.

Example 2 — order evidence through `last`:

```text
capture(acc) {
    count: 0
    last: -1
}

three-ints()
! each id |> captured {
    acc.count: acc.count + 1
    acc.last: id
}
| done |> print-int(value: acc.last)
```

For emission order `7, 8, 9`, terminal evidence is `9` after exactly three activations.

Example 3 — snapshot write inside one activation:

```text
capture(acc) {
    previous: -1
    last: -1
}

three-ints()
! each id |> captured {
    acc.previous: acc.last
    acc.last: id
}
| done |> print-int(value: acc.previous)
```

For `7, 8, 9`, terminal evidence is `8`, not `9`.

### SPEC authority constraining it

- Effect arms are yield-only and may fire zero or more times before a terminal outcome (`SPEC.md:405-420`).
- Capture updates inside `!` handlers must have deterministic ordering and cancellation behavior; asynchronous/concurrent mutation is outside the initial surface (`SPEC.md:484`).
- C-037/C-039/C-042 cover zero-or-more delivery, consistent payload typing, and canonical multi-line mixed protocol (`SPEC.md:718-723`).
- C-046 requires deterministic capture updates inside yield-only handlers (`SPEC.md:727`).

### Genuinely OPEN

- Cross-producer interleaving and independent sibling-item ordering.
- Cancellation/rollback policy for external side effects already invoked inside an activation.
- Activation concurrency. This proposal is strictly sequential.
- Whether a later runtime exposes transactional rollback across multiple write blocks in one activation.

### Smallest oracle assertions this spelling would pin

- `EFFECT-CAP-001`: emissions `7, 8, 9` produce exactly three ordered generation activations before `done`.
- `EFFECT-CAP-002`: terminal capture evidence is `count == 3`, `last == 9`.
- `EFFECT-CAP-003`: the snapshot example ends with `previous == 8`, not order-dependent partial mutation.
- `EFFECT-CAP-004`: a failure inside a multi-write `captured` block leaves every target of that block unchanged and emits machine-readable failure evidence.
- `EFFECT-CAP-005`: `done` evidence is never routed before the final admitted delivery activation completes.

## L06 — bounded integer-range `for`

**Review answer:** yes / no / correction: __________  — **PROVISIONAL**

### Proposed minimal spelling

```text
for(0..3)
! each i |> captured {
    acc.count: acc.count + 1
}
| done |> print-int(value: acc.count)
```

Exact proposed rules:

1. `for(<start>..<end>)` iterates the half-open integer range `[start, end)` in increasing order, step one.
2. `start` and `end` are integer expressions evaluated once before the first activation.
3. If `start >= end`, there are zero `each` activations and `done` still fires.
4. `! each i` binds the current integer. `| done` is payloadless in this first vertical and may be omitted when no continuation is needed.
5. Block-bodied `for { ... }` remains refused. The loop body is the yield-only effect protocol, not a brace block.

### Examples in that spelling

Example 1 — ordered activation:

```text
capture(acc) {
    count: 0
    last: -1
}

for(0..3)
! each i |> captured {
    acc.count: acc.count + 1
    acc.last: i
}
| done |> print-int(value: acc.last)
```

If yes, visits are `0, 1, 2`; terminal evidence is `last == 2`, `count == 3`.

Example 2 — empty range:

```text
capture(acc) {
    count: 0
}

for(3..3)
! each i |> captured {
    acc.count: acc.count + 1
}
| done |> print-int(value: acc.count)
```

If yes, `count` remains `0` and `done` still runs.

Example 3 — expression bounds:

```text
capture(acc) {
    start: 0
    end: 2
    count: 0
}

for(acc.start + 1..acc.end * 2)
! each i |> captured {
    acc.count: acc.count + 1
}
| done |> print-int(value: acc.count)
```

If yes, the range is `[1,4)`, so the final count is `3`.

### SPEC authority constraining it

- `for` is language-owned core control and naturally bounded by its iterated input (`SPEC.md:373-388`).
- The canonical yield-only protocol is `for(1..4)` plus `! each` and `| done` (`SPEC.md:412-420`); C-017 declares that shape legal (`SPEC.md:698`).
- C-018 refuses block-bodied `for { ... }` as the initial surface (`SPEC.md:698-699`).
- Koru passing reference `320_184` shows `for(0..3)` with `! each` and a `done` continuation (`input.k:17-19`); its expected output confirms visits `0,1,2`.

### Genuinely OPEN

- Descending ranges, custom steps, inclusive-end spelling, early exit/`keep`, and `break`.
- Whether `done` can carry a payload in a later protocol expansion.
- Iterating stores directly rather than scanning integer indices.
- Budget accounting granularity beyond the fact that every iteration is budgeted/interruptible.

### Smallest oracle assertions this spelling would pin

- `FOR-SPELL-001`: `for(0..3)` activates `each` with ordered payloads `0,1,2`.
- `FOR-SPELL-002`: `done` fires exactly once after the final activation.
- `FOR-SPELL-003`: `for(3..3)` has zero activations and still routes `done`.
- `FOR-SPELL-004`: bounds are evaluated once; mutating a capture used in the end expression inside the loop does not change the trip count.
- `FOR-SPELL-005`: `for(0..3) { ... }` is refused as unsupported block-bodied control.

## L07 — nested control layout

**Review answer:** yes / no / correction: __________  — **PROVISIONAL**

### Proposed minimal spelling

```text
outer-lines()
! each id |> for(0..3)
    ! each i |> captured {
        acc.count: acc.count + 1
    }
    | done |> captured {
        acc.inner_done: acc.inner_done + 1
    }
| done |> print-int(value: acc.count)
```

Exact proposed rules:

1. At top level, a producer/control item and its leading `!`/`|` arms start at column zero. This preserves the canonical flat mixed-protocol shape in SPEC.
2. When an arm body introduces a nested control/producer after `|>`, that nested construct's arms must be indented exactly four spaces relative to the introducing arm line.
3. Deeper nesting adds another four spaces per nesting level. Returning to the parent's indentation closes the nested construct's arm ownership.
4. Tabs are refused in structural indentation. Brace interiors for `capture`, `captured`, `stored`, `store`, and `insert` are delimiter-owned, but canonical examples use four-space visual indentation.
5. Single-line mixed effect/outcome protocols remain outside the promised surface.

### Examples in that spelling

Example 1 — two outer generations times three inner visits:

```text
capture(acc) {
    count: 0
    inner_done: 0
}

two-lines()
! each id |> for(0..3)
    ! each i |> captured {
        acc.count: acc.count + 1
    }
    | done |> captured {
        acc.inner_done: acc.inner_done + 1
    }
| done |> print-int(value: acc.count)
```

If yes, inner visits are exactly six and `inner_done == 2`.

Example 2 — nested `switch` inside a loop activation:

```text
capture(acc) {
    zeroes: 0
    nonzeroes: 0
}

for(0..2)
! each i |> switch()
    | [i == 0] |> captured {
        acc.zeroes: acc.zeroes + 1
    }
    | default |> captured {
        acc.nonzeroes: acc.nonzeroes + 1
    }
| done |> print-int(value: acc.nonzeroes)
```

Example 3 — unindented arm returns to the parent:

```text
capture(acc) {
    count: 0
}

outer-lines()
! each id |> for(0..3)
    ! each i |> captured {
        acc.count: acc.count + 1
    }
| done |> print-int(value: acc.count)
```

The final `| done` is the outer producer's terminal arm, never the inner loop's. If the inner loop requires explicit `done` handling, it must be indented four spaces.

### SPEC authority constraining it

- Flat single-line mixed protocols are structurally ambiguous; arm ownership must be syntactic (`SPEC.md:422-428`).
- Canonical mixed protocol shape is multi-line leading arms (`SPEC.md:430-438`); C-042 confirms it (`SPEC.md:722-723`).
- Exact indentation/nesting rules are explicitly OPEN (`SPEC.md:438`).
- Koru passing reference `320_099` demonstrates the hazard: nested loop handlers must be more indented than the arm introducing the loop (`input.k:4-8`, `input.k:12-17`).

### Genuinely OPEN

- Whether a later grammar may relax the initial exact-four rule to any strictly greater indentation.
- Blank-line/comment interaction with nested ownership (C-016 is still open).
- Whether top-level control arms may be visually indented inside future user-defined verb implementations.
- Error-recovery shape for misnested partial programs in session mode.

### Smallest oracle assertions this spelling would pin

- `LAYOUT-SPELL-001`: two outer deliveries each activate a three-iteration inner loop exactly once, for six ordered inner visits.
- `LAYOUT-SPELL-002`: the inner `| done` at child indentation fires once per outer activation; the outer `| done` fires once at the end.
- `LAYOUT-SPELL-003`: an unindented `| done` after the nested loop is owned by the outer producer, not the inner loop.
- `LAYOUT-SPELL-004`: a tab-indented nested arm is refused as malformed structural layout.
- `LAYOUT-SPELL-005`: the oracle evidence proves nested activation rather than static unrolling or unsupported-topology refusal.

## L08 — integer-row store core

**Review answer:** yes / no / correction: __________  — **PROVISIONAL**

### Proposed minimal spelling

```text
store(freqs, capacity: 4) {
    id: i64
    count: i64
}

insert(freqs) {
    id: 57
    count: 1
}

stored {
    freqs[0].count: freqs[0].count + 1
}

print-int(value: freqs.count)
```

Exact proposed rules:

1. `store(<root>, capacity: <n>) { ... }` declares a dynamic, append-only integer-row store. Field entries use `<field>: i64` in this first integer-only vertical.
2. `insert(<root>) { ... }` appends one complete row at the dense end. It is atomic. If the store is at capacity, insertion fails loudly; no partial row is visible.
3. `freqs.count` is container metadata: the current row count. Row fields are reachable only through indexed paths such as `freqs[i].count`, so a row field named `count` is allowed.
4. Valid row indices are `0 <= index < freqs.count`. Out-of-range reads/writes fail loudly.
5. `stored { ... }` is the only structured write surface for existing rows. Write paths are fully qualified and indexed. Multiple writes in one block use the same pre-update snapshot/atomic-write discipline as `captured`.
6. Initial core has no removal, no holes, no reactivity/watch, no query machinery, and no heap-list fallback.

### Examples in that spelling

Example 1 — construction and insertion:

```text
store(freqs, capacity: 2) {
    id: i64
    count: i64
}

insert(freqs) {
    id: 57
    count: 1
}
```

If yes, `freqs.count == 1`, `freqs[0].id == 57`, and `freqs[0].count == 1`.

Example 2 — indexed read plus structured write in one program:

```text
store(freqs, capacity: 2) {
    id: i64
    count: i64
}

insert(freqs) {
    id: 57
    count: 1
}

stored {
    freqs[0].count: freqs[0].count + 1
}

print-int(value: freqs[0].count)
```

If yes, output evidence is `2`.

Example 3 — scanning dense rows through bounded `for`:

```text
store(freqs, capacity: 2) {
    id: i64
    count: i64
}
capture(scan) {
    hits: 0
}

insert(freqs) {
    id: 57
    count: 1
}
insert(freqs) {
    id: 43
    count: 1
}

for(0..freqs.count)
! each i |> switch()
    | [freqs[i].id == 57] |> captured {
        scan.hits: scan.hits + 1
    }
| done |> print-int(value: scan.hits)
```

If yes, output evidence is `1`.

### SPEC authority constraining it

- `store` is first-class, capacity-explicit, dynamic mutable collection machinery; exact insertion/indexing/iteration/ownership grammar is open (`SPEC.md:496-522`).
- Canonical construction pressure is `store(name, capacity: 40) { ...shape... }`; omitted capacity is one (`SPEC.md:500-507`, C-047/C-050 at `SPEC.md:728-731`).
- Store/grid roots are unique in one program/session (`SPEC.md:511-513`; C-059/C-060 at `SPEC.md:739-740`).
- `stored` structured writes are the ruled direction (`SPEC.md:511`; C-054 at `SPEC.md:735`).
- Indexing and iterating stores are required but exact grammar is pending (C-052/C-053 at `SPEC.md:733-734`).
- Koru's store evidence uses `std/store:insert(arena) { ... }` for dynamic insertion, but Aburo must not import the `std/store` namespace because SPEC first-classes the construct.

### Genuinely OPEN

- Removal/take, sparse insertion, row handles, direct store iteration, non-integer fields, and store ownership/custody across verbs or sessions.
- Whether insertion should grow a branchful `| row` / `| full` protocol later. This proposal chooses loud overflow because Day 1 sample capacity failure is a defect, not a branch the puzzle logic should handle.
- Exact representation of row shape for structured/non-scalar fields.
- Whether `.count` remains container metadata or is replaced by a more explicit intrinsic spelling.

### Smallest oracle assertions this spelling would pin

- `STORE-SPELL-001`: construction creates root `freqs`, capacity `2`, initial count `0`, and no readable row `0`.
- `STORE-SPELL-002`: one insertion yields count `1` and exact indexed row evidence `(id: 57, count: 1)`.
- `STORE-SPELL-003`: `stored` increments `freqs[0].count` from `1` to `2` without changing `freqs[0].id`.
- `STORE-SPELL-004`: inserting a third row into capacity `2` fails loudly and leaves count/rows unchanged.
- `STORE-SPELL-005`: reading or writing `freqs[2]` while count is `2` fails loudly.
- `STORE-SPELL-006`: duplicate live `store(freqs, ...)` roots are refused as collisions.

## Consolidated yes/no sheet

| section | write one of: yes / no / correction |
|---|---|
| L02 capture skeleton | __________ |
| L03 integer arithmetic positions | __________ |
| L04 comparison + `switch()` | __________ |
| L05 capture in effect activations | __________ |
| L06 bounded integer-range `for` | __________ |
| L07 nested control layout | __________ |
| L08 integer-row store core | __________ |

A yes is narrow: it freezes only the spellings and behavior explicitly numbered in that section so red-first oracle files can be authored without inventing syntax. Everything under "Genuinely OPEN" remains unruled.
