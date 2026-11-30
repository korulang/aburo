---
vertical: bare-produce
traced: 2026-11-30
contestant: tracer-architecture-b
tree: aburo-tracer-b @ tracer-architecture-b
---

# Vertical: bare `produce()`

## Why this vertical

The catalog was empty at trace time; this is the first trace. Bare `produce()`
is the smallest entry in the challenge's pressure ladder, and it is not trivial:
it is the smallest program that forces the automatic durable minting ruling
(SPEC §3.1), verb resolution, bridge dispatch, custody bookkeeping, and teardown
to all fire at once, with zero surface syntax to hide behind. Everything the
larger verticals add — explicit bindings, chains, arms, effects — is additive
pressure on top of what this one already exercises. If the seams cannot carry
one word and a pair of parens without ownership drift, no larger vertical can
rescue them.

It is also the vertical that most sharply constrains the evaluator/bridge
architecture precisely because it carries no composition: every architectural
fact it produces — the durable name, the custody record, the teardown drain —
is invisible in the source. The source is one invocation; the architecture is
everything that happens because of it. That is the correct first tracer bullet.

## The program

```text
produce()
```

One physical line. One sibling item. One invocation, step 0, no direct binding,
no chain, no arms, empty argument text. Assumed composed against a Koru resource
bridge exposing a `produce` verb returning a direct value; the verb is a
stand-in for any zero-argument direct-producing bridge capability.

## Seam-by-seam ownership

### 1. Itemization — `src/itemizer.k`

Owns: sibling item boundaries, arm attachment, opacity, partial-tail
classification, mode verdicts (header comment lines 3–17).

For this program: one item, span 0..9, `refusal 0`, `partial 0`, verdict
`complete` (0) in both modes — no trailing pipe, no open opacity. The
`classify-line` tens-digit/trailing-pipe machinery (`itemizer.k:132-138`) fires
and finds nothing; the `closed-state` walker (`itemizer.k:140-143`) closes
trivially.

Data crossing out: item count, item span table, per-item refusal/partial rows,
arm tables (all empty), verdict, overflow counters — the `itemize` record shape
at `itemizer.k:211`.

Must never know: what `produce` means, whether the verb exists, what a binding
would be for, anything about resources or custody. Itemization is opacity and
boundaries only.

Failures originating here: none for this program. In general: malformed-item
refusal rows, `refused-incomplete` verdict (complete mode), item/table overflow
counts. The itemizer is the *sole* owner of the sibling-boundary decision
(`parse_api.k:43-45` — `item-hit` reads the itemizer's table, never redecides).

### 2. Strict parsing — the `aburo-line` grammar, `itemizer.k:43-82`

Owns: whole-input shape acceptance of one physical structural line.

For this program: `call` matches via the empty-argument alternative
(`` `[a-z][a-z-]*` x |> std/parser:lit("()") ``), `shape-code` returns 0
(accept). The invocation production is the bare `call c` alternative — no
bindsep, no binding, no tail.

Data crossing out: accept/refuse per line (`shape-code`, `itemizer.k:84-87`),
plus the tree topology the projection scanners re-derive byte-locally.

Must never know: cross-line state, partial input, recovery, session mode. The
strict parser is a whole-input oracle over one line; partial input is the normal
case of a session language and is not its problem (this is the layer ruling in
`concepts/frag-opacity-owns-composition-syntax`).

Failures originating here: `parse-error` shape (shape-code 1) — for this
program, none.

### 3. Lowering — currently `src/parse_api.k`, the projection join

This is the seam this vertical most constrains, because for bare `produce()`
the lowering is *nearly identity* — and that is a finding, not an absence.

What parse_api actually produces for this program (reading `parse_api.k:186`
and the capture-fold semantics): one invocation row with `invocationitems[0]=0`,
`invocationsteps[0]=0`, `invocationarms[0]=-1`, `callstarts[0]=0`,
`callends[0]=9`, `verbstarts[0]=0`, `verbends[0]=7`, `argstarts[0]=-1`,
`argends[0]=-1` (empty `()` — the `openpos + 1 < i` guard at line 262 fails),
`bindstarts[0]=-1`, `chainstates[0]=0`. All spans source-global, end-exclusive,
into the caller's source (`parse_api.k:1-8`).

Owns: the *one* join of itemization evidence with strict line shape evidence,
rebasing line-local offsets to source-global coordinates, stable integer row
identity, overflow honesty (`concepts/frag-parse-api-is-source-global-projection`).

Must never know: verb resolution, dispatch order semantics, values, bridge
vocabulary. The projection is machine evidence arranged by rows; it is not a
program representation with opinions.

Failures originating here: none of its own — lowering introduces no failure
classes. It carries upstream refusal/verdict evidence through and counts its
own table overflows (`invocationoverflow`). A lowering that *invents* failures
is a smell; a lowering that *drops* upstream failures is a bug.

**Architectural consequence for this vertical:** because the lowering is nearly
identity for bare `produce()`, this vertical is the cheapest possible test of
the CONTEXT.md ruling that parse evidence is not automatically execution input.
If even this vertical's execution input needs something the flat record does
not have, the seam is real. It does — see the sufficiency judgment below.

### 4. Evaluation — unimplemented, traced here as architecture

Owns: turn execution order, verb resolution, binding environment, dispatch
decisions.

For this program the evaluator must:

1. Gate on verdict: a `refused-incomplete` turn in complete mode never reaches
   dispatch. Here verdict is complete; proceed.
2. Walk invocation rows in item-then-step order (row 0: item 0, step 0).
3. Slice the verb text (`produce`, bytes 0..7 — the evaluator holds the source;
   spans are references, not copies, per the frag).
4. Resolve `produce` against the resolution order: language-owned construct,
   user-defined verb in this unit, bridge vocabulary. Here: bridge verb.
5. Evaluate zero arguments — trivially empty.
6. Dispatch through the bridge with no client-supplied binding name.

Must never know: itemization mechanics, opacity scanning, byte-level line
shape. The evaluator consumes rows and the source text; if it ever re-scans for
`|>` or quotes, the seam has failed. It also must never know resource contract
internals — that is the bridge's custody metadata (SPEC §2.3).

Failures originating here: unknown-verb / scope-capability refusal (SPEC §12's
expected classes), validation errors on argument shape. These are machine-
inspectable outcome classes, not prose.

### 5. Runtime/session — unimplemented, traced here as architecture

Owns: turn lifecycle, sibling failure isolation (SPEC §2.2 — trivial here, one
item), execution budgeting, session scope of bindings, teardown.

For this program: the turn contains one item; the binding produced is
durable-scoped (SPEC §6.3), so the runtime must carry it past the turn's end.
Teardown at session end must drain canonical-drain resources still live
(SPEC §2.3) in deterministic dependency-aware order — here, whatever `produce`
returned, if it is a resource with obligations.

Must never know: surface syntax, parse evidence shape, item spans. The runtime
sees execution input and bridge records, never source coordinates — with one
exception: diagnostics provenance. If runtime failures must cite source spans
(teachability, SPEC §12), the runtime needs span provenance carried *through*
execution input, not access to parse internals. That is a requirement on the
lowering seam: spans must survive into whatever execution input is, at least as
provenance. This is the first concrete architectural constraint the vertical
produces.

Failures originating here: custody violations (use-after-close class — not
reachable in this program but owned here), undrainable-resource teardown
outcomes (reachable: if `produce` returns an ambiguous-drain or no-visible-drain
resource and the session ends, SPEC §2.3 mandates the machine-inspectable
undrainable outcome rather than a silent choice).

### 6. Bridge/world — unimplemented, traced here as architecture

Owns: verb dispatch into Koru resource implementations, resource contracts,
phantom custody recording, drainability classification (computed at
registration from Koru-side declarations, SPEC §2.3), **automatic durable
minting** — SPEC §3.1 says the *bridge* mints the durable invocation-derived
binding for a bare item. That is a load-bearing placement: minting is not a
runtime or evaluator behavior, it is bridge memory.

For this program, the bridge must: dispatch `produce()` with no arguments;
receive a direct result; mint a durable name for it under an algorithm that is
**OPEN** (SPEC §3.1: exact deterministic minting algorithm, collision behavior,
display format unruled); record custody/obligations if the result is a
resource; make the binding inspectable.

Must never know: Aburo surface syntax, itemization, chains, arms, sibling
structure. The bridge sees one dispatch at a time with its argument values and
contract context. Composition is opacity-owned by the language side
(`concepts/frag-opacity-owns-composition-syntax`); the bridge's generality
(SPEC §1.2 — usable directly by compiled Koru) *depends* on it never learning
Aburo's wire shape.

Failures originating here: dispatch failures internal to the resource verb,
custody-transition refusals (double-discharge class), contract mismatches.
For this program: whatever `produce` itself can fail as, plus the minting
collision behavior that is currently unruled.

### 7. Observability — unimplemented, traced here as architecture

Owns: rendering of all of the above for agents and humans — vocabulary,
bindings, custody state, failures — as machine-inspectable surface (SPEC §13),
distinguishing declared vocabulary, bridge introspection, and harness
diagnostics.

For this program the observer must be able to answer: what was minted, under
what name, in which custody state, with what verdict evidence — without a
fetch-a-manual escape hatch (SPEC §13, and the no-fallbacks posture).

Must never know: anything it had to compute itself. Observability renders what
the other seams produced; **no failure class originates here**. A diagnostic
invented at the observability seam is harness masquerading as language — SPEC
§13 names exactly this as the thing that must never happen.

## Is `parse_api`'s flat evidence sufficient as execution input?

**No — and bare `produce()` is sufficient to prove it, which is why this
vertical constrains the architecture.** The gaps, in order of severity:

1. **No failure/verdict gating contract.** The flat record carries verdict and
   refusal rows, but nothing in the record type distinguishes "executable"
   from "evidence about why not executable." That distinction is currently
   interpretive: the evaluator must know that `verdict == 2` gates dispatch and
   that items with `itemmalformed` rows are failure-isolated rather than
   dispatched. Execution input must make refusal semantics *typed*, not
   convention. CONTEXT.md's warning is exactly this: the record is parse
   evidence; the execution-input seam is real even where the rows coincide.

2. **No value representation.** Even here, with zero arguments, the *result*
   of dispatch needs a value model the parse layer correctly knows nothing
   about (SPEC §10 — the value model is OPEN and must be specified before
   implementation). For any larger vertical the gap is worse: argument text is
   one opaque span (`argstarts/argends`, flat `[^()\n]+` text — the itemizer
   header says full invocation grammar is later work). Nothing in the flat
   record parses `field: value` structure, literals, or binding references.
   Execution input needs a value-parsed argument layer that does not exist yet
   and must not be confused with parse evidence.

3. **No resolution inputs.** Verb resolution requires bridge vocabulary and
   user-defined verb tables — runtime facts, not parse facts. The flat record
   cannot and must not carry them.

4. **Provenance only by accident.** The spans in the flat record happen to be
   exactly what runtime diagnostics need for teachable failure citation — but
   nothing in the architecture yet *rules* that execution input carries span
   provenance through dispatch into failure outcomes. This vertical is the
   cheapest place to pin that rule.

Where the flat evidence **is** sufficient as-is: item ownership, invocation
ordering, arm ownership/kind/name/payload rows, source-global coordinate
joining, and overflow honesty are all execution-ready in shape — the frag
`parse-api-is-source-global-projection` stands. The ruling is therefore narrow:
execution input *includes* the flat projection plus the source text, but is not
identical to it; lowering must additionally produce typed refusal gating and a
value-parsed invocation representation. The seam survives even the smallest
vertical. Had bare `produce()` needed nothing more than the flat rows, the
CONTEXT.md dialogue could have been closed as coincident seams; it cannot.

## Open questions requiring user ruling

1. **Durable minting algorithm** (SPEC §3.1 OPEN). Bare `produce()` is the
   minimal pressure for it: deterministic naming, collision behavior, display
   format. Nothing smaller can force it. This is now the blocking OPEN for the
   bridge seam.
2. **Verb resolution order** — language-owned construct vs user-defined verb
   vs bridge vocabulary collision: unruled anywhere in SPEC. `for` is both a
   language construct and a plausible verb name; the resolution order must be
   ruled before evaluation hardens.
3. **Span provenance in execution input** — is carrying spans through
   evaluation into failure outcomes ruled-in as a requirement, or is
   diagnostics-span-mapping a separate observability join? Cheap to rule now,
   expensive to retrofit.
4. **Bare invocation of a branchful verb** — if `produce` were branchful, does
   the bare item predict nothing and always report unhandled-branch, or is
   bare invocation of a branchful verb a validation refusal? SPEC §4.1 implies
   the chain stops at the boundary; whether a zero-arm item is a prediction of
   zero branches or a refusal is unruled.
5. **Whether `: _` discard and minting interact** — SPEC §3.2 is PROPOSED with
   OPEN acceptance; irrelevant to this exact program but adjacent to the same
   minting machinery.

## What this trace does not do

No evaluator, bridge, or runtime was implemented. No syntax invented. The
traced evaluator/runtime/bridge/observability seams are ownership claims cited
against SPEC and the two existing implementation files, not designs. A
discovered bad seam would have been reported as success; none was found — the
seams held for this vertical, with the execution-input seam confirmed as real
rather than coincident.
