---
vertical: direct-binding
status: seam-alignment trace
tracer: produce(): p
date: 2026-11-30
---

# Tracer vertical 002 — `produce(): p` direct binding

## Chosen vertical

The chosen vertical is the direct-bound complete item with no continuation:

```text
produce(): p
```

This is the next smallest constraint because the canonical seam map already ruled it so (`000-canonical-seam-map.md:47`): it is the smallest vertical that pressures explicit aliases against automatic durable names and begins the value/binding representation question without yet requiring chain dataflow. The trace is deliberately the binding alone — no `|> consume(...)` continuation — because the alias/durable-mint ownership question must be settled before any consumer of the binding exists. If the architecture cannot say who owns the name `p` and whether the bridge still mints when the author names the result, adding a chain step only multiplies the ambiguity.

The tracer assumes the same abstract bridge capability as 001: `produce` takes no arguments and produces one direct value. That is the specification's canonical spelling (`SPEC.md:132-142`), not a puzzle-shaped verb.

## Existing executable evidence

`parse-api-red/c002_explicit_binding.k:1-17` already pins this exact source. For `"produce(): p"` (12 bytes), the measured parse evidence is:

| evidence row | exact value for this tracer |
|---|---|
| item | item 0, span `0..12`, verdict `0` complete, malformed `0`, unbound-chain `0` |
| invocation | row 0, owner item 0, step 0, arm `-1` |
| call | span `0..9` |
| verb | span `0..7` (`produce`) |
| arguments | `argstarts[0] == -1`, `argends[0] == -1` |
| explicit binding | `bindstarts[0] == 11`, `bindends[0] == 12` — the bytes spelling `p` |
| chain state | `chainstates[0] == 0` |
| arms | none |

The binding grammar is already exact: `binding` is its own leaf in the strict line grammar (`src/itemizer.k:59-60`), the colon and its whitespace live in a separate `bindsep` node (`src/itemizer.k:57-58`), and the flat projection carries the name as a source-global span with no copied string (`src/parse_api.k:122-142` — the `bind-walk`/`scan-binding` phase scanner). The delta from tracer 001 is exactly one fact: `bindstarts/bindends` move from `-1/-1` to `11/12`. Everything else in the parse evidence is identical. That single-bit delta is the entire input to this vertical's architectural question — which is what makes it the right tracer.

## Seam alignment for this exact tracer

### 1. Itemization

**Owns.** Unchanged from 001: physical layout, sibling boundaries, opacity, partial classification, verdicts (`src/itemizer.k:1-17`). The `: p` bytes are interior line content; itemization never sees them as structure. Notably the colon is not composition syntax at all — the opacity scanner tracks only delimiters, quotes, and `|>` (`src/itemizer.k:97-125`), so a colon inside an unterminated string would be opacity evidence, never binding evidence. Binding structure is invisible to this seam by construction.

**Crosses in/out.** Identical to 001 except item span `0..12`. One item, complete, no arms.

**Must never know.** What a binding is. The itemizer's correct ignorance of `: p` is load-bearing: if itemization ever needed to understand bindings, the strict-parser ownership split would have already failed.

**Failures originating here.** None for this tracer.

### 2. Strict parsing

**Owns.** Whole-line acceptance. For this tracer the `invocation` production matches its second alternative — `call`, `bindsep`, `binding`, no tail (`src/itemizer.k:47-51`). The binding leaf accepts `[a-z_][a-z0-9_]*`; `p` is one byte of it.

**Crosses out.** Acceptance plus the exact binding span evidence projected downstream. The strict parser knows the *shape* of a binding — a name after a colon — and nothing about what binding means.

**Must never know.** Whether `p` collides with any other name anywhere, whether the result is a resource, whether the name will ever be referenced, what scope the name enters. A strict parse of `produce(): p` in isolation is identical whether or not a sibling item already bound `p` — collision is not a line-shape property and must never become one.

**Failures originating here.** Shape refusal for malformed binding syntax (e.g. `: 9x` fails the binding leaf; `produce():` with nothing after the colon fails the production). None for this tracer.

### 3. Lowering

**Owns.** This is the seam the vertical most constrains, because lowering is where presence/absence of the binding span first becomes *semantics*. For bare `produce()` the absent binding meant "automatic durable minting required" (`001-bare-produce.md:83`). Here the present binding means something different, and lowering must state precisely what:

**Crosses in.** The same flat rows as 001 plus `bindstarts[0]=11`, `bindends[0]=12`.

**Crosses out.** One executable schedule node:

```text
item: 0
invocation: 0
step: 0
arm: none
verb reference: source[0..7]
arguments: empty tuple
continuations: none
explicit result alias: present, name = source[11..12] ("p")
result disposition: explicit alias binding required;
                    durable-mint interaction EXPLICITLY UNDECIDED (see below)
provenance: item 0..12, call 0..9, verb 0..7, binding 11..12
```

The disposition field is the architectural payload of this vertical. Lowering can know three things mechanically: the alias exists, its exact name text, and its provenance span. Lowering cannot know — and must not decide — whether the explicit alias suppresses, accompanies, or renames the automatic durable mint. That is a bridge-memory ruling (`SPEC.md:152-165`, `SPEC.md:272-280` both explicitly open). What lowering must do is carry the disposition as a *typed fact* in execution input, not as an evaluator-side convention of re-reading `bindstarts` and improvising.

**Must never know.** Whether `p` is already bound in the session, how the bridge mints durable names, whether alias-and-mint coexist. Lowering normalizes composition structure; name resolution state is runtime/session data it never sees.

**Failures originating here.** None new for this tracer. The adjacent refusal class — unbound-chain — is already pinned as parse evidence (`src/parse_api.k:171-177`) and does not fire here because there is no chain step. Note carefully what does *not* originate here: alias collision. See runtime/session.

### 4. Evaluation

**Owns.** Execution semantics: resolution of `produce`, contract-shape checking, dispatch, and — new in this vertical — introduction of the explicit alias into the visible binding environment.

**Crosses in.** The lowered schedule node plus execution context. New requirement versus 001: evaluation must receive the alias as part of execution input (name text or interned key plus provenance), and it must know the ruled relationship between alias introduction and durable minting. Today that relationship is unruled, which means **evaluation cannot yet be fully specified for this tracer** — that is a finding, not a gap in this artifact.

**Crosses out.** One bridge dispatch envelope, differing from 001 in exactly one field:

```text
result disposition: explicit alias "p" (provenance: binding 11..12)
```

versus 001's "no explicit alias; automatic durable binding required." What must *not* cross is any evaluator-invented durable name. SPEC §3.1 places minting in bridge memory; the evaluator introducing its own parallel naming machinery would be exactly the ownership theft this catalog exists to prevent.

**Must never know.** How the bridge mints, what the durable name will be, byte-scanning mechanics. And a sharper constraint this vertical adds: the evaluator must not treat the alias as a *variable assignment*. Aburo has no general assignment (`SPEC.md:480-483`); the alias is a binding-environment introduction governed by the alias/durable rules, not a mutable cell. An evaluator that implements `: p` as "set variable p" has already grown into the wrong shape.

**Failures originating here.** Scope/capability refusal, contract-shape mismatch — unchanged. Potentially new: if alias collision is ruled a validation/evaluation failure rather than a session one, this is where it would originate. That placement is itself unruled (open question 2 below).

### 5. Runtime/session

**Owns.** Visibility of names — and this vertical is the first one where that ownership is exercised at all. Bare `produce()` produced a durable name the runtime merely carried; `produce(): p` produces a name the *author chose*, and the runtime/session seam owns the questions:

**Crosses in.** From evaluation: the alias introduction fact. From the bridge: the dispatch receipt, which per SPEC §6.3 may carry a durable bridge-minted name *in addition* — "every dispatch may receive a durable bridge-minted name that survives the turn" (`SPEC.md:272-274`), and arm bindings are explicitly aliases that do not replace the durable record (`SPEC.md:216-217`: "The invocation result still exists in bridge memory according to the durable-binding rules"). The strongest textual evidence therefore points toward **both names existing**: the alias as ergonomic session-visible name, the durable mint as canonical bridge-owned name, neither implying ownership transfer (`SPEC.md:276-280`). But "may receive" and the exact mechanical relationship are unruled — see open questions.

**Crosses out.** Session-visible completion fact:

```text
turn: current turn
item 0: completed
invocation 0: direct result received
explicit alias: "p" introduced into binding environment
  scope: item scope certain (SPEC §6.1);
         turn-scope visibility to later siblings INHERITED/proposed (SPEC §6.2);
         no sibling exists in this tracer to exercise it
durable binding: bridge-minted name IF the coexistence ruling lands that way —
                 exact spelling and whether minting is suppressed by an
                 explicit alias both OPEN
custody delta: none unless the produced value is a resource
```

**Must never know.** Binding grammar, the colon syntax, byte spans except as opaque provenance. Critically: the runtime must not re-derive the alias from source text — it receives the introduction fact from evaluation. And it must not invent collision policy: whether a second `produce(): p` in a later item or turn is a rebinding refusal, a shadowing, or a silent replacement is unruled anywhere in SPEC. The const-family ruling that names are immutable after introduction (`SPEC.md:431-432`) applies to `const` names; whether bridge-binding aliases inherit that immutability is exactly the kind of question that must not be answered by implementation convenience.

**Failures originating here.** Potentially alias-collision/rebinding refusal — if ruled a session-scope failure rather than evaluation validation. The placement question is real: collision detection requires session state (runtime owns it) but the refusal is about name introduction semantics (evaluation-adjacent). This tracer cannot fire it — `p` is introduced exactly once — but the seam assignment must be ruled before the sibling-visibility vertical.

### 6. Bridge/world

**Owns.** Dispatch, the direct result, durable memory, custody metadata. The new pressure: **does the bridge mint when the author named the result?**

The evidence for coexistence: SPEC §4.2 says arm-binding aliases coexist with the durable record; §6.3 says aliases are ergonomic and durable names are canonical, "neither implies resource ownership transfer" — a sentence that only makes sense if both exist. The evidence for suppression: §3.1 describes automatic minting as the mechanism for *bare* items ("A complete bare item is legal: `produce()`. The bridge automatically mints..."), which can be read as minting being the bare-item consolation. The conservative reading consistent with all citations: minting is unconditional and uniform — every dispatch produces a durable record; explicit aliases are session-ergonomic names layered over it. Uniform minting is simpler bridge machinery, keeps bridge memory complete for observability, and matches the Kopium-inherited durable-memory doctrine (`SPEC.md:274`). But this trace does not rule it; it is user-ruling OPEN, and it is now the sharpest open question in the catalog because it gates the evaluator's disposition contract.

**Crosses in.** The dispatch envelope with explicit-alias disposition. The bridge must receive the disposition as fact, not infer it — and the question of whether the bridge even *needs* to know the alias name is live: if aliases are purely session-ergonomic and durable names are the canonical memory keys, the bridge arguably never needs the alias text at all. That would be a clean seam: alias visibility is language-side, durable memory is bridge-side, and the two names never meet. The alternative — the bridge records the alias as part of the durable receipt for observability — is a small coupling with real diagnostic value. Unruled; see open question 3.

**Must never know.** Unchanged: nothing about source shape, itemization, or composition. Whether the author wrote `: p` is language-side ergonomics unless ruled otherwise.

**Failures originating here.** Unchanged in kind. If minting is uniform, collision behavior on durable names remains the open minting question from 001; explicit aliases do not collide at the bridge because the bridge never keys on them (under the clean-seam reading).

### 7. Observability

**Owns.** Correlated rendering. New in this vertical: the observer must be able to answer *two naming facts* where 001 had one — which alias the author introduced, and which durable name (if any) the bridge minted — and render their relationship honestly. If both names exist for one value, observability is where an operator learns that `p` and the durable name denote the same invocation result. If the architecture instead allows the two naming systems to drift apart in presentation, observability has failed its one job.

**Crosses in.** Everything from 001 plus the alias introduction fact and its provenance span (`binding 11..12`).

**Must never know / failures.** Unchanged: no language failure originates here, and observability must never reconcile the two naming systems by inventing policy — it renders what the other seams produced.

## Is `parse_api`'s flat evidence sufficient as execution input?

**Ruling: the binding evidence slice is sufficient structurally; the execution-input gap widened in exactly one place.**

Sufficient: the explicit binding is fully described by `bindstarts/bindends` spans into immutable source. No copied token, no tree topology, nothing else is needed to lower the disposition fact. The c002 oracle (`parse-api-red/c002_explicit_binding.k:15`) pins exactly this and nothing more is needed. The single-bit delta from `-1/-1` to `11/12` carries the entire structural content of this vertical, which confirms the projection design rather than straining it.

Widened gap: this is the first vertical where execution input must carry a **name-introduction fact** — typed, not implicit. In 001 the result disposition was static ("bare item, therefore mint"). Here the disposition is data: alias present, name text, provenance span, and the alias/durable-mint interaction marker once ruled. That is the first appearance of anything binding-shaped in execution input, and it is the thin end of the value/binding representation wedge: the next vertical (`produce(): p |> consume(value: p)`) will additionally need *references* to bindings in argument position, which flat argument spans cannot yet express. This vertical does not require solving that — but it is where the execution-input representation either gains a principled binding-name channel or accumulates the first hack.

Everything else from 001's insufficiency list stands unchanged: session identity, vocabulary, budget, durable-memory context, correlation, and typed refusal gating remain execution context, not parse evidence.

## Open questions requiring user ruling

1. **Alias/durable-mint interaction** — the sharpest open question this trace produces. Does an explicit `: p` suppress automatic durable minting, accompany it (uniform minting; the reading best supported by `SPEC.md:216-217` and `SPEC.md:272-280`), or rename it (the alias becomes the durable name)? This gates the evaluator's disposition contract and cannot be settled by implementation.
2. **Alias collision and rebinding** — is a repeated `: p` in the same turn, a later turn, or a sibling item a refusal, a shadowing, or silent replacement? And which seam owns the refusal: evaluation (name introduction semantics) or runtime/session (visibility state)? SPEC's immutability ruling covers `const` names only (`SPEC.md:425-432`); bridge-binding aliases are unruled.
3. **Does the bridge ever see the alias name?** Clean-seam reading: aliases are language-side ergonomics, durable names are bridge keys, the two never meet. Diagnostic reading: the durable receipt records the alias for observability. The choice constrains both the dispatch envelope and the observability schema.
4. **Binding-name representation in execution input** — interned key, copied string, or immutable source plus span? Same question class as 001's open question 3, but now forced rather than hypothetical: the alias is the first name that must cross lowering into execution.
5. **Turn-scope visibility of aliases** (`SPEC.md:268-270` — INHERITED, proposed to preserve) — this tracer has no sibling to exercise it, so the question is carried rather than pressured here; it becomes executable pressure the moment a two-item vertical references `p` from a sibling.
6. All of 001's open questions stand, especially the durable minting algorithm itself (`SPEC.md:164-165`) — this vertical multiplies the cost of leaving it open, because now two naming systems need the ruling at once.

## Seam verdict

The interface remains sane, and this vertical earns its place by producing one precise architectural fact: **the result disposition must be typed data in execution input, and its alias/durable-mint interaction is unruled, which means the evaluator cannot yet be fully specified even for this two-token program.** That is a successful tracer outcome — the seam map now names exactly which ruling gates evaluator implementation, and it is a user ruling, not an implementation detail. No bad seam discovered: the parse projection carries the binding exactly, lowering's ownership of disposition normalization is clean, and the bridge's correct ignorance of alias ergonomics holds under the clean-seam reading. The one soft spot is observability's dual-name rendering, which becomes dishonest if either naming system drifts — worth watching when the sibling-reference vertical arrives.
