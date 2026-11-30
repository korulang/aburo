---
vertical: bare-produce
status: seam-alignment trace
tracer: produce()
date: 2026-11-30
---

# Tracer vertical 001 — bare `produce()`

## Chosen vertical

The chosen vertical is the bare complete item:

```text
produce()
```

This is the next smallest constraint because the catalog contains no prior executable vertical, and the challenge orders bare `produce()` before explicit binding, chaining, outcome dispatch, effects, files, native control, or AoC pressure. Small does not mean trivial: this one item already forces the evaluator/bridge boundary to represent a zero-argument capability dispatch, a direct result rather than an outcome branch, automatic durable binding, turn/session correlation, and observability without any binding or continuation noise.

The tracer assumes only an abstract bridge capability named `produce` whose contract takes no arguments and produces one direct value. That is pressure from the specification's canonical bare-item example, not a proposed puzzle-shaped world verb (`SPEC.md:152-165`).

## Existing executable evidence

`parse-api-red/c001_bare_item.k:1-18` already pins this exact source as one complete item and one invocation. For source-global byte coordinates in `"produce()"`, the measured evidence is:

| evidence row | exact value for this tracer |
|---|---|
| item | item 0, span `0..9`, complete, malformed `0`, unbound-chain `0` |
| turn verdict | `0` complete in partial/session mode; this finished source is also complete in complete mode |
| invocation | row 0, owner item 0, step 0, arm `-1` |
| call | span `0..9` |
| verb | span `0..7` (`produce` in the caller's source) |
| arguments | `argstarts[0] == -1`, `argends[0] == -1` because the argument text is empty |
| explicit binding | `bindstarts[0] == -1`, `bindends[0] == -1` |
| chain state | `chainstates[0] == 0` |
| arms | none |

That evidence is produced through the ownership split documented in `src/itemizer.k:1-17` and `src/parse_api.k:1-17`: itemization owns line/sibling/recovery evidence; strict parsing is the line-shape oracle; the parse API joins them into source-global flat rows. The fixed table bounds are conformance-slice bounds with explicit overflow counts, not language limits (`src/parse_api.k:183-186`).

## Seam alignment for this exact tracer

### 1. Itemization

**Owns.** Physical line splitting, sibling item boundaries, leading arm attachment, delimiter/string opacity, trailing-pipe partial classification, per-item recovery, open-layout evidence, and complete-vs-partial mode verdicts. This is the itemizer's documented ownership in `src/itemizer.k:1-17` and the structural newline ruling in `SPEC.md:66-88`.

**Crosses in.** The immutable source text `"produce()"`, the parse mode, and no prior parse state. For this tracer the source is one physical line with no newline, no opacity open at end, and no trailing pipe.

**Crosses out.** One item ownership envelope: item index 0, source-global span `0..9`, arm count 0, refusal count 0, partial flag 0, final closed state, verdict complete, and overflow counts 0. Itemization may carry line slices/base offsets inward to the strict line oracle, but downstream consumers receive source-global evidence only.

**Must never know.** Verb meaning, argument types, whether `produce` exists, direct-result versus resource semantics, durable names, custody, budgets, world state, or whether the item will ever execute.

**Failures originating here.** Layout/recovery failures: open layout/opacity state, partial-composition boundary, complete-mode refusal of an incomplete tail, item-table overflow, and arm-table overflow. The current machine encoding is numeric (`verdict`, `open_layout`, `overflow`, `armoverflow`); final public names and payloads remain open under `SPEC.md:511-522`. This tracer originates none of them.

### 2. Strict parsing

**Owns.** Whole-shape acceptance or refusal of one physical structural line. The current strict slice is deliberately narrow: kebab-case verbs, flat call arguments, direct bindings, chains, and arm heads/bodies as described in `src/itemizer.k:10-17` and declared at `src/itemizer.k:43-82`.

**Crosses in.** Exactly one line-shaped text region selected by itemization: here the bytes spelling `produce()`. Strict parsing does not receive the turn, sibling layout, session, or bridge vocabulary.

**Crosses out.** Acceptance evidence for the line shape. For this tracer it accepts one `invocation` containing one empty `call`; there is no bind separator, no binding, no pipe tail, and no arm. Through the parse API projection, the exact semantic evidence crossing downstream is the invocation/call/verb spans and explicit `-1` absences listed above. The API is a flat projection, not a heterogeneous AST and not stdout (`src/parse_api.k:1-8`; `concepts/frag-parse-api-is-source-global-projection.md:9-13`).

**Must never know.** Newline sibling recovery, cross-line opacity consequences, execution order, capability contracts, direct-result durability, runtime custody, or world effects. It also must not leniently repair malformed invocation text.

**Failures originating here.** A strict line-shape parse error, projected into per-item malformed evidence. In the existing implementation `shape-code` maps parser rejection to the machine refusal value used by itemization (`src/itemizer.k:84-87`). This tracer originates no parse error.

### 3. Lowering

**Owns.** Composition validation and normalization of parse evidence into the evaluator's invocation schedule. Lowering is the first seam that may interpret presence/absence structurally: empty argument text becomes an empty argument tuple; absent explicit binding becomes the ruled bare-item result disposition; step/arm indices become a schedule; provenance remains attached. It does not evaluate values and does not dispatch.

**Crosses in.** The immutable source, its mode, and the complete parse projection. For this tracer the structurally relevant input is exactly: item 0 `0..9`; invocation row 0 owned by item 0 at step 0; verb span `0..7`; empty arguments; explicit binding absent; no continuation; no arms; complete verdict; no overflow.

**Crosses out.** One executable schedule node, minimally:

```text
item: 0
invocation: 0
step: 0
arm: none
verb reference: source[0..7]
arguments: empty tuple
continuations: none
explicit result alias: none
result disposition: bare item, therefore automatic durable bridge binding is required
provenance: item 0..9, call 0..9, verb 0..7
```

The representation may keep the verb as immutable source plus span rather than copying a token string; copying or interning is an implementation representation choice, not additional semantic evidence. No pipe dataflow edge exists in this tracer.

**Must never know.** Whether `produce` is available in a particular world, how the world implements it, what value it will produce, how durable names are minted, observer rendering, or host substrate details. It must also never re-itemize or become a second parser; if the projection is insufficient, the parse seam is defective.

**Failures originating here.** Validation failures of composition/dataflow rather than line shape: the ruled unbound direct-chain refusal is the adjacent example, because parse evidence can expose a chain step whose root direct result was never named (`src/parse_api.k:171-177`; `SPEC.md:144-151`). Lowering must also refuse to treat overflow-clipped evidence as complete executable input. This tracer originates no lowering failure.

### 4. Evaluation

**Owns.** Execution semantics over the lowered schedule: invocation order, resolution of `produce` against the currently visible vocabulary, contract-shape checking, empty argument evaluation, direct-result versus outcome-arm protocol treatment, and item-local stopping without poisoning siblings (`SPEC.md:90-95`). Evaluation is the language-semantics owner, not a world implementation.

**Crosses in.** The lowered schedule node plus execution context supplied by runtime/session: turn/session identity, currently visible bindings, bridge vocabulary/contracts, budget/cancellation context, and an invocation correlation token. For this tracer no prior binding is needed and no argument evaluation occurs.

**Crosses out.** One bridge dispatch request:

```text
capability: produce
arguments: empty tuple
expected result protocol: direct value
invocation correlation: item 0 / invocation 0 / step 0
provenance token: call 0..9 in this turn's source
result disposition: no explicit alias; automatic durable binding required
```

The capability key may be interned from `source[0..7]` before dispatch. What crosses is not the whole source and not parser machinery.

**Must never know.** Physical newline recovery, byte-scanning details, strict parser child indices beyond the normalized provenance it is handed, bridge-private resource representation, or observability rendering. It must not silently convert an absent arm, a branch outcome, or a direct result into another protocol shape; the no-implicit-`ok` ruling is explicit (`SPEC.md:244-258`).

**Failures originating here.** Scope/capability refusal when `produce` is not visible, and contract-use validation failure when the visible contract is not the zero-argument direct-result shape required by the lowered node. Exact public failure names/payloads are still open (`SPEC.md:511-522`). A successful tracer originates neither.

### 5. Runtime/session

**Owns.** The execution envelope: turn identity, session continuity, sibling isolation, visibility of prior and newly produced names, execution budgeting/interruption, deterministic completion ordering, and the runtime custody-checking posture ruled in `SPEC.md:96-123`. Runtime/session is state coordination, not world behavior.

**Crosses in.** From evaluation: requests for session context and dispatch envelopes. From bridge/world: dispatch receipts carrying the produced value or failure, the durable binding minted for this bare invocation, custody/transition metadata when applicable, and the same invocation correlation token.

**Crosses out.** To evaluation: session context and normalized dispatch outcome receipts. To bridge/world: the correlated dispatch envelope within the current turn/session. For the successful tracer, the session-visible completion fact is:

```text
turn: current turn
item 0: completed
invocation 0: direct result received
explicit alias: none
durable binding: one bridge-minted canonical name, exact spelling open
custody delta: none unless the produced value is itself a resource
```

**Must never know.** Strict grammar productions, line-local scanner states, parser recovery mechanics, world-private implementation, or rendering choices. It must not invent the durable minting algorithm locally: automatic minting is bridge memory (`SPEC.md:152-165`), and the exact algorithm is explicitly open.

**Failures originating here.** Budget exhaustion, interruption/cancellation, session-scope inconsistency, and runtime custody outcomes such as use-after-discharge when resource values are involved. These are runtime failures by the custody ruling (`SPEC.md:116-123`). Bare `produce()` does not exercise custody unless its direct result is a resource; no such contract is assumed here.

### 6. Bridge/world

**Owns.** Capability registration and contracts, actual dispatch, direct/outcome/effect protocol truth, resource identity and transitions, durable invocation-result memory, drainability metadata, and all external side effects. Aburo has no resource/effect path outside this bridge (`SPEC.md:46-60`). The bridge is more general than Aburo and must remain independent of Aburo grammar.

**Crosses in.** The evaluator/runtime dispatch envelope above: capability key `produce`, empty arguments, expected direct-result protocol, result disposition, correlation token, and any explicit capability/budget constraints. It does not receive the turn source as a thing to parse.

**Crosses out.** For success, a direct-result receipt containing the produced value or value handle, the bridge-minted durable binding, custody/transition metadata when the value is a resource, and the invocation correlation token. For failure, a machine-inspectable dispatch outcome rather than prose alone. Durable names are canonical bridge-owned names; neither durable nor alias names transfer resource ownership (`SPEC.md:272-280`).

**Must never know.** Aburo tokenization, newline itemization, parser recovery, lowering table layout, sibling ordering, or observer presentation. Provenance tokens may cross as opaque correlation data, but the bridge must not depend on their byte-span meaning.

**Failures originating here.** Capability execution failure, result-protocol violation by a capability, bridge-memory/durable-binding failure including collision if the eventual minting algorithm permits one, and resource/transition failures internal to the world contract. Exact mint collision behavior is open (`SPEC.md:164-165`). None occurs on the successful tracer path.

### 7. Observability

**Owns.** Machine-inspectable rendering and correlation of evidence that already exists: source provenance, item/invocation schedule, evaluation decision, bridge receipt, durable binding receipt, runtime completion/failure, and turn summary. It serves agents and humans but is not a second control channel; `SPEC.md:524-535` separates declared vocabulary, runtime introspection, observability, and harness diagnostics.

**Crosses in.** For this tracer: item/call/verb provenance spans, the lowered schedule identity, capability resolution fact, direct-result receipt, durable-binding mint receipt, custody delta if any, and final item/turn status. Each event carries the same invocation correlation token.

**Crosses out.** An ordered machine-readable observation stream sufficient to answer: which source bytes invoked which capability, with what arguments, what protocol result returned, which durable binding was minted, and whether item 0 completed. Rendering may be human-facing downstream, but the crossing evidence remains structured.

**Must never know.** How to mutate execution, mint bindings, repair parse failures, retry dispatch, or supply hidden doctrine. It must never originate language semantics or turn harness diagnostics into fake language output.

**Failures originating here.** No language failures originate in observability. Observer loss, rendering failure, or transport failure is harness/operator infrastructure evidence only and must not masquerade as an Aburo parse, validation, dispatch, custody, or capability outcome.

## Is `parse_api` evidence sufficient as execution input?

**Ruling: yes for the structural invocation slice of this vertical, no as the whole execution input.**

For bare `produce()`, the flat parse evidence is sufficient structural input when paired with the immutable source and mode. There are no non-empty argument expressions, no explicit binding, no chain, no arm payload, and no branch-specific continuation. The exact rows pinned by `parse-api-red/c001_bare_item.k:15-18` carry everything needed to lower one invocation schedule node without grammar-specific tree topology or copied token strings. This confirms the limited slice already believed in `concepts/frag-parse-api-is-source-global-projection.md:15`.

It is not sufficient as total execution input. Execution also requires data that parse evidence must never own: immutable source identity/lifetime, session/turn identity, visible prior bindings, the composed bridge vocabulary and capability contracts, budget/cancellation policy, invocation correlation, durable-memory context, and observability correlation. It also requires a lowering decision about incomplete evidence: explicit overflow counts mean the fixed parse tables can be incomplete, and execution input must either carry complete rows through another representation or refuse rather than silently execute a clipped prefix. Finally, this vertical does not test value/expression structure: non-empty argument text is still only flat source evidence in the current parse API, so nothing here licenses assuming the same flat evidence is sufficient for argument evaluation in larger verticals.

## Open questions requiring user ruling

1. The deterministic automatic durable-binding minting algorithm, collision behavior, display format, and same-chain visibility remain open exactly as marked in `SPEC.md:164-165`.
2. The exact mechanical relationship among explicit aliases, bridge-owned durable names, turn visibility, and cross-turn visibility remains open (`SPEC.md:272-280`).
3. The exact execution-input representation remains unresolved: immutable source plus spans is enough for this tracer, but whether interned keys, typed values, or first-class program values enter the lowered representation is a user-level language/runtime ruling, not an implementation detail (`CONTEXT.md:15-21`).
4. Exact public names, payloads, and rendering for parse/validation/dispatch/capability/custody failures remain open (`SPEC.md:511-522`).
5. Exact budget, interruption, and cancellation surfaces remain unruled even though `while`, loops, effects, and remote side effects make them mandatory (`SPEC.md:342-345`, `SPEC.md:396-408`).
6. The observability event schema and correlation vocabulary are open; the tracer requires correlation, but does not authorize inventing a schema here (`SPEC.md:524-535`).

## Seam verdict

The interface is sane for this tracer if the boundary is stated precisely: `parse_api` supplies the complete structural invocation evidence for bare `produce()`; lowering derives an executable schedule; runtime/session supplies context; evaluation resolves and dispatches; bridge/world owns the capability, direct result, durable binding, custody metadata, and effects. The bad seam would be treating the flat parse projection itself as the whole execution input or letting the bridge learn about source shape. That seam is rejected here, before evaluator implementation hardens.
