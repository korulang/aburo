---
vertical: binding-reference-chain
status: seam-alignment trace
tracer: produce(): p |> consume(value: p)
date: 2026-11-30
---

# Tracer vertical 003 — `produce(): p |> consume(value: p)`

## Chosen vertical

The chosen vertical is the two-step explicit-binding chain:

```text
produce(): p |> consume(value: p)
```

This is the next smallest constraint after `001-bare-produce.md` and `002-direct-binding.md`: it adds exactly one dataflow edge and exactly one binding reference. It does not yet require sibling recovery, outcome arms, effects, file resources, native control flow, or AoC workload shape. It is also the first step explicitly required by the AoC oracle's tracer sequence (`capabilities/aoc-2015-oracle/day01-part1-final-floor.md:91-100`) and is conformance case C-003 (`SPEC.md:621`).

The vertical is small enough to isolate the first binding **reference** in argument position. The byte at `11..12` is the binding introduction; the byte at `31..32` is the first reference to that binding. Confusing those two occurrences is the central architectural error this tracer exists to prevent.

The tracer assumes two abstract reusable bridge capabilities: `produce` takes no arguments and produces one direct value, and `consume` accepts one field named `value` of the same value shape. Whether `consume` itself returns void or a direct value is explicitly called out below because it exposes an unruled result-disposition question. These are generic probe capabilities, not puzzle-shaped verbs.

## Existing executable evidence

`parse-api-red/c003_ordered_chain.k:1-18` already pins this exact source. The requested `c003_two_step_chain.k` name is not present; the existing oracle file is `c003_ordered_chain.k`. For the 33-byte source, the measured evidence is:

| evidence row | exact value for this tracer |
|---|---|
| item | item 0, one item total, no arms, no malformed row, no unbound-chain row |
| invocation rows | row 0 is producer, owner item 0, step 0, arm `-1`; row 1 is consumer, owner item 0, step 1, arm `-1` |
| producer verb/call | verb `source[0..7]` (`produce`); call `0..9` |
| producer binding | `bindstarts[0]=11`, `bindends[0]=12`; the bytes spell `p` |
| consumer verb/call | verb `source[16..23]` (`consume`); call `16..33` |
| consumer arguments | one flat argument span `24..32`; the bytes spell `value: p` |
| chain state | `chainstates[0]=0`, `chainstates[1]=0`, `itemunboundchain[0]=0` |
| overflow | no overflow evidence in this oracle |

The byte layout matters for this trace:

| bytes | meaning |
|---|---|
| `0..7` | verb `produce` |
| `7..9` | producer parentheses `()` |
| `9..11` | colon plus whitespace before the binding |
| `11..12` | binding introduction `p` — **not a reference** |
| `12..16` | whitespace, pipe bytes, whitespace |
| `16..23` | verb `consume` |
| `23..24` | consumer opening parenthesis |
| `24..29` | argument field-label bytes `value` |
| `29..31` | colon plus whitespace inside the argument text |
| `31..32` | **first binding reference** `p` in argument position |
| `32..33` | consumer closing parenthesis |

Only the outer argument span `24..32` is currently projected. The field-label span `24..29`, the interior separator/trivia `29..31`, and the reference span `31..32` are present in immutable source bytes but are not separate parse evidence rows (`src/parse_api.k:262-263`). The strict grammar currently accepts argument text as flat `[^()\n]+` (`src/itemizer.k:55-56`) and explicitly describes full invocation grammar as later work (`src/itemizer.k:10-13`).

## Seam alignment for this exact tracer

### 1. Itemization

**Owns.** Physical line layout, sibling boundaries, opacity, partial-tail classification, and verdicts (`src/itemizer.k:1-17`). For this one-line source it owns only the fact that the whole line is one complete item. The interior pipe is composition structure, but the itemizer does not decide what data flows through it.

**Crosses in.** Immutable source bytes and parse mode.

**Crosses out.** One source-global item envelope covering `0..33`, complete verdict, no refusal, no partial tail, no arm rows.

**Must never know.** That `p` is introduced at `11..12`, that `p` is referenced at `31..32`, what `value` means, whether either verb exists, whether the argument is typed, or whether a resource crosses the bridge.

**Failures originating here.** None in this tracer. In general: malformed structural lines, open layout, incomplete-tail verdicts, and table overflow. No dataflow failure originates here.

**Program-representation preservation.** Physical source structure is not copied into a parallel representation. The immutable source plus item span is sufficient to recover every byte of this one-line item. Itemization evidence transforms newline/sibling layout into spans; for this tracer nothing is irreversibly lost because there are no newlines, comments, blank lines, or arm lines. If the immutable source were dropped after itemization, byte-identical rendering would be impossible, so source lifetime is architectural input, not an implementation convenience.

### 2. Strict parsing

**Owns.** Whole-line shape acceptance. The line is accepted through the invocation production with root `call`, `bindsep`, `binding`, and recursive `tail` (`src/itemizer.k:47-51`, `65-68`). It knows that a binding-shaped token follows the producer colon and that a second call follows the pipe. It does not know that the bytes `p` inside the consumer argument are a reference.

**Crosses in.** The single line selected by itemization.

**Crosses out.** Acceptance evidence projected as ordered invocation rows: two calls, their verb spans, the producer binding span, the consumer's flat argument span, step ordering, and clean chain-state rows.

**Must never know.** Runtime scope, whether `p` is visible, whether `value` is a valid contract field, types, custody, dispatch, or bridge vocabulary. Strict parsing must not resolve the reference merely because its spelling matches the binding.

**Failures originating here.** Strict line-shape refusal. None occurs here. Importantly, an unknown binding is **not** a strict parse failure: `produce(): p |> consume(value: q)` has the same line shape and must fail later as a scope/validation outcome if `q` is invisible.

**Program-representation preservation.** The strict grammar retains the producer binding as a semantic leaf and the chain as ordered structure. It does **not** yet retain token-level structure inside arguments. The outer bytes survive in immutable source, so unchanged whole-program rendering remains possible; surgical citation of the first reference does not, because `31..32` is not exposed as evidence. This is the first concrete §15.0 pinch in the tracer.

### 3. Lowering

**Owns.** Composition validation and normalization into execution input. This is the seam where the two occurrences of `p` must become different node kinds:

- `source[11..12]` is a **binding introduction** owned by producer invocation row 0;
- `source[31..32]` is a **binding reference** inside consumer invocation row 1's argument.

Lowering must also convert step order into a dataflow edge: producer row 0 introduces the name visible along the chain; consumer row 1 contains a reference that must resolve against that chain-visible environment. This is normalization of parse evidence, not reparsing and not evaluation.

**Crosses in.** Immutable source, mode, complete verdict, the two invocation rows, the producer binding span, and the consumer's argument evidence.

**Crosses out.** Two executable schedule nodes plus one chain-local binding edge. Architecturally the consumer node's argument must be typed evidence at least as precise as:

```text
invocation row 1
field label: source[24..29] ("value")
argument value node: binding-reference
reference name: source[31..32] ("p")
reference provenance: exact source-global span 31..32
outer argument provenance: exact source-global span 24..32
```

This is an execution-input requirement, not new source syntax. The exact grammar and type model for argument expressions remain open (`SPEC.md:496-505`), so the representation cannot be finalized by implementation taste.

For the producer, lowering carries the already-ruled result disposition: explicit `: p` suppresses the automatic minted binding name but does **not** suppress the bridge-owned result record, custody state, provenance, or opaque reference (`SPEC.md:164-165`, `SPEC.md:709-710`; `concepts/frag-binding-name-is-not-bridge-reference.md:9-13`). For the consumer, lowering can only record “no explicit alias.” Whether an unbound terminal chain step receives an automatic minted binding is unruled; see the gating questions below.

**Must never know.** Whether `p` is currently visible at runtime, whether the bridge value is plain or a resource, whether `consume` borrows or consumes custody, and how the bridge represents references. Lowering may validate chain shape but must not resolve names against session state.

**Failures originating here.** Composition/dataflow validation failures. The adjacent unbound-chain refusal is already pinned by `chain-state` (`src/parse_api.k:171-177`) and does not fire because the producer is explicitly bound. Once argument structure is ruled, malformed argument-shape validation also belongs here only insofar as it is source-structure validation; unknown names and contract/type mismatches do not.

**Program-representation preservation.** This is the seam most at risk of becoming a one-way shredder. Lowering may transform flat evidence into typed argument nodes, but it must preserve immutable source identity, exact source-global spans for field labels/references/verbs/bindings/calls, chain ordering, and punctuation/trivia evidence needed to reconstruct or surgically edit the program (`SPEC.md:559-563`; `concepts/frag-program-representation-must-survive-seams.md:9-13`). Evaluated values may be ephemeral; the program representation may not be. If lowering emits only `arguments: opaque text 24..32` or only a resolved runtime value, the first reference's exact provenance is irretrievably lost to execution and transformation consumers.

### 4. Evaluation

**Owns.** Execution semantics: schedule order, verb resolution, contract-shape checking, binding-reference resolution, value flow, and item-local stopping.

For this tracer evaluation must:

1. schedule producer row 0 before consumer row 1;
2. resolve `produce` in the visible vocabulary;
3. dispatch it with an empty argument tuple and explicit-alias disposition `p`;
4. introduce `p` into the chain-visible binding environment as ergonomic access to the result, not as ownership;
5. resolve the first binding reference at `31..32` through that environment;
6. check `consume`'s contract field `value` and the resolved value's representation;
7. dispatch `consume` with the resolved plain value or opaque bridge reference — never with the name `p` as if the bridge knew surface bindings.

The evaluator must distinguish three different things that are easy to collapse:

- the alias `p` in one runtime's binding environment;
- the plain value or opaque bridge reference that alias denotes;
- the bridge-owned invocation result record/custody memory.

That separation is already ruled conceptually (`SPEC.md:276-280`; `concepts/frag-binding-name-is-not-bridge-reference.md:9-11`). What is not yet ruled is whether non-resource plain values use the same reference machinery or a separate value representation (`SPEC.md:290`).

**Crosses in.** Lowered typed argument nodes, execution context, visible bindings, vocabulary/contracts, budget/cancellation context, and provenance tokens.

**Crosses out.** Two correlated bridge dispatch envelopes. Conceptually:

```text
dispatch 0:
capability: produce
arguments: empty tuple
result disposition: explicit alias p; suppress automatic minted binding name
provenance: call 0..9, verb 0..7, binding introduction 11..12

dispatch 1:
capability: consume
arguments: field value = resolved denotation of reference p
result disposition: no explicit alias; terminal-chain disposition UNRULED
provenance: call 16..33, verb 16..23, argument 24..32, reference 31..32
```

The binding name `p` does not cross as bridge input. If the denotation is a resource, what crosses is the opaque bridge reference plus contract/custody context. If it is a plain value, what crosses is the plain-value representation once that representation is ruled. A runtime-internal pointer must never cross (`SPEC.md:282-290`).

**Must never know.** Newline recovery, scanner mechanics, parser child topology, or world implementation. It must not re-scan `24..32` to find `31..32`; if that re-scan is necessary, parse/lowering evidence is defective. It must not treat the reference as a copy of the binding introduction, and it must not silently mint hidden dataflow.

**Failures originating here.** Unknown/unavailable verb, contract-shape mismatch, missing/extra/wrong argument field, unresolved binding reference, wrong value representation/type, and direct/outcome protocol mismatch. Exact public names and payloads remain open (`SPEC.md:521-532`). In the successful tracer none fires.

**Program-representation preservation.** Evaluation consumes typed execution input but must not become the owner of source reconstruction. It may use provenance tokens for diagnostics and dispatch correlation. It must preserve those tokens through outcomes. It may transform a reference node into a resolved runtime value for dispatch, but that transformation must not destroy the original reference node's provenance in the retained program representation.

### 5. Runtime/session

**Owns.** Binding-environment visibility, session/turn identity, sibling isolation, custody-checking posture, budgeting/interruption, and completion ordering.

For this tracer the runtime/session seam must make `p` visible along the continuation chain (`SPEC.md:266-269` describes item scope as inherited). The binding maps the language-visible name to the result's denotation or reference in this runtime. It does not own the resource and does not create a second custody handle. If `consume` contractually consumes a resource, the custody transition invalidates the shared handle for all aliases (`SPEC.md:116-118`).

This tracer does not exercise sibling or later-turn visibility. It does exercise the minimum visibility question: chain-local introduction-to-reference resolution. Without that, the pipe is structural decoration rather than dataflow.

**Crosses in.** Alias introduction facts, reference-resolution requests from evaluation, dispatch receipts, custody/transition metadata, and correlation/provenance tokens.

**Crosses out.** Binding-resolution results to evaluation and normalized completion/failure receipts. A successful session-visible fact is:

```text
item 0 completed
producer result record: retained bridge-side
explicit alias p: visible for the chain edge into consumer
first reference 31..32: resolved once for consumer argument value
consumer result: disposition depends on the unruled terminal-chain ruling
custody delta: contract-dependent; none inferable from syntax alone
```

**Must never know.** Argument grammar, token scanning, whether `p` appeared at byte 11 or byte 31 except through opaque provenance, or bridge-private implementation. It must not decide plain-value/reference representation unilaterally.

**Failures originating here.** Scope visibility/collision failures if ruled as session failures, use-after-discharge, double discharge, budget exhaustion, interruption/cancellation, and teardown custody outcomes. This tracer cannot fire collision because `p` is introduced once; it can fire use-after-discharge only if the abstract value is a resource and prior custody state makes it non-live.

**Program-representation preservation.** Runtime state is not the program representation. It must retain enough invocation/provenance correlation to cite failures back to source, but it must not depend on byte-span mechanics. If session state keeps only the resolved value and drops the fact that reference `31..32` was resolved through alias `p`, observability can still use the retained execution input only if lowering preserved that edge. Runtime cannot reconstruct it honestly by guessing.

### 6. Bridge/world

**Owns.** Ambient vocabulary registration, contracts, dispatch, direct/outcome truth, resource identity, custody transitions, durable invocation memory, opaque references, and external effects. It is a multi-runtime capability membrane, not an Aburo-private object (`SPEC.md:282-288`; `concepts/frag-resource-bridge-is-multi-runtime-capability-membrane.md:9-13`).

For the producer, the bridge owns the invocation result record and opaque reference/custody memory even though explicit `: p` suppresses the automatic minted binding name (`SPEC.md:164-165`, `SPEC.md:709-710`). For the consumer, the bridge receives the denotation, checks/performs the contract, performs any custody transition, and records the invocation result. The bridge never receives the surface alias `p` as a semantic key.

**Crosses in.** Capability key, typed argument values or opaque references, result disposition needed for memory/binding behavior, budget/capability constraints, correlation token, and opaque provenance token.

**Crosses out.** Dispatch receipts containing direct result or failure, bridge-owned result record identity, custody/transition metadata, and correlation/provenance tokens. If the value is plain and plain values are ruled separate from references, the receipt may carry the value representation directly. If the value is a resource or otherwise referenceable, the receipt carries an opaque bridge reference.

**Must never know.** Aburo source shape, itemization, binding grammar, chain layout, or the spelling `p`. Provenance may cross only as opaque correlation data. The bridge must not parse `value: p` and must not know that the first reference was at byte 31.

**Failures originating here.** Capability execution failure, contract/protocol violation, custody-transition refusal, resource failure, and bridge-memory/reference failures. Exact failure vocabulary remains open.

**Program-representation preservation.** Bridge memory must preserve invocation provenance and result/custody history as operational evidence, but it is not the owner of source/token/trivia evidence. It may store opaque provenance tokens. It must not become a dependency for byte-identical rendering; requiring the bridge to reconstruct Aburo source would invert the seam.

### 7. Observability

**Owns.** Structured correlation and rendering of evidence produced by the other seams.

For this tracer observability must be able to show all of the following as distinct facts:

- binding introduction `p` at `11..12`;
- first binding reference `p` at `31..32`;
- the chain edge from producer row 0/step 0 to consumer row 1/step 1;
- the resolved denotation's classification as plain value or opaque bridge reference;
- the producer result record despite suppressed automatic minting;
- the consumer result disposition once ruled;
- custody transition, if any;
- exact source citations without reparsing source.

**Crosses in.** Parse/lowering provenance, typed argument evidence, resolution facts, dispatch receipts, custody receipts, runtime completion state, and correlation tokens.

**Crosses out.** Machine-readable observation events sufficient for an agent to explain exactly what data crossed the pipe and exactly which source bytes introduced versus referenced `p`.

**Must never know.** How to mutate execution, resolve references itself, infer type contracts, or repair missing parse evidence. It renders; it does not reparse or originate semantics.

**Failures originating here.** No language failures originate here. Observer transport/rendering failures are harness facts only.

**Program-representation preservation.** Observability is a consumer of preserved representation, not a replacement for it. If observability can render byte-identical source only by keeping the original text in a side channel while execution input loses structure, the architecture has not satisfied §15.0; it has merely hidden the shredder behind a mirror.

## Is `parse_api`'s flat evidence sufficient as execution input?

**Ruling: sufficient for chain ownership/order and binding-introduction evidence; insufficient for typed argument execution and insufficient for surgical provenance at the first binding reference.**

Sufficient as structural evidence:

- one item owns both invocations;
- row order and `invocationsteps` establish producer-before-consumer;
- `bindstarts[0]=11`, `bindends[0]=12` establishes the explicit producer alias;
- `chainstates` and `itemunboundchain` establish that the pipe is legal because the producer result was named;
- verb/call spans and immutable source identify both capability spellings without copied token strings;
- absent arm rows are complete evidence for this tracer because there are no arms.

Insufficient as execution input:

1. **No typed argument representation.** `24..32` is one flat byte span. It does not distinguish field label `value`, separator/trivia, literal text, or binding reference. Evaluation cannot honestly resolve `p` without either typed lowered evidence or forbidden reparsing.
2. **No first-reference provenance.** The exact span `31..32` is not projected. That is the first surgical-transformation citation required by §15.0 for this vertical.
3. **No value/reference classification.** Nothing in parse evidence can or should say whether `p` denotes a plain value or bridge reference. That is runtime/type evidence.
4. **No execution context.** Session identity, visible bindings, vocabulary/contracts, custody state, budget, correlation, and durable-memory context remain outside parse evidence, as in traces 001/002.
5. **No result-disposition semantics for the consumer.** Parse evidence can say only that no explicit alias is present. It cannot decide whether terminal chain results are automatically bound, merely recorded, or refused.

The correct conclusion is not “make `parse_api` the evaluator.” It is narrower: parse evidence must expose enough argument/token structure for lowering to build typed execution input without becoming a second parser, and lowering/execution input must preserve exact provenance. The current flat projection is the right ownership join for invocation rows but not yet enough for this vertical's argument semantics.

## Program-representation preservation matrix

| seam | preserved | transformed | currently missing or at risk |
|---|---|---|---|
| itemization | immutable source bytes as input; item span `0..33`; complete verdict | physical line layout → item envelope | punctuation/trivia are not separately classified, though bytes survive in source |
| strict parsing | verb/call spans, explicit binding introduction `11..12`, ordered chain shape | grammar shape → acceptance evidence | argument interior structure `24..32`, especially reference `31..32`; exact pipe-token span `13..15` is not a semantic row |
| parse projection | source-global flat rows, stable ordering, ownership, absence sentinels | line-local evidence → source-global spans | no token rows for field label, argument separator, reference, pipe, or interior whitespace |
| lowering | must preserve immutable source identity, exact node spans, chain edge, introduction/reference distinction, and trivia/provenance channels | structural rows → typed schedule/argument nodes | current evidence cannot support typed argument lowering without reparsing; dropping trivia would violate §15.0 |
| evaluation | must carry provenance tokens through resolution/dispatch/outcomes | reference node → resolved value/reference for execution | resolved values must not replace the retained program representation |
| runtime/session | binding visibility and custody state with invocation correlation | language binding → runtime denotation/reference | alias-to-reference resolution provenance can be lost if only final values are stored |
| bridge/world | invocation result record, opaque reference/custody memory, operational provenance | typed values/references → resource effects and receipts | source/token evidence must not cross; bridge is not the lossless program store |
| observability | correlated citations and renderings of all preserved evidence | evidence → inspection events | must not reparse or reconstruct missing token structure heuristically |

Byte-identical rendering of the unchanged 33-byte program is trivially possible only while the immutable source itself is retained. That does not satisfy the whole ruling: surgical transformation also needs exact semantic provenance. For this tracer the narrowest missing citation is the first reference `31..32`; the chain punctuation `13..15` and argument separator/trivia `29..31` are the adjacent missing structural citations.

## User rulings that gate evaluator implementation

1. **Typed argument representation and minimal argument grammar.** What are the exact node kinds for named fields, literals, binding references, field access, and expression-shaped text? SPEC §10 explicitly leaves the initial value model open (`SPEC.md:496-505`). This is the primary gate: without it, evaluation cannot consume `value: p` honestly.
2. **Plain-value versus bridge-reference boundary.** Do non-resource plain values share bridge reference machinery or use a separate value representation (`SPEC.md:290`)? This gates dispatch envelopes, contract checking, observability, and cross-runtime semantics.
3. **Terminal chain-step result disposition.** Explicit `: p` on the producer is already ruled: it suppresses automatic minted binding but retains the bridge result record (`SPEC.md:164-165`, `SPEC.md:709-710`). The consumer has no alias. Is an unbound terminal chain step automatically minted like a bare item, only bridge-recorded, explicitly discard-shaped, or refused? This cannot be inferred from the bare-item ruling and gates the second dispatch envelope.
4. **Alias visibility and collision semantics.** Item-scope visibility along the chain is inherited (`SPEC.md:266-269`), but exact resolution, shadowing/collision, rebinding, and same-chain/later-turn boundaries remain implementation-blocking. This tracer requires only the narrow chain edge; it does not pressure sibling visibility.
5. **Program-representation channel ownership.** Which seam owns token/trivia evidence inside arguments, and in what representation does it survive lowering? This is not license to invent syntax; it is a representation ownership ruling required by §15.0 before a one-way evaluator pipeline hardens.
6. **Failure vocabulary.** Unknown reference, wrong field, type mismatch, representation mismatch, and custody failure need machine-inspectable public names/payloads (`SPEC.md:521-532`). Evaluation can be architected before final spellings, but not conformance-hardened.
7. **Verb resolution precedence** remains open from prior traces. It is not stressed by these two disjoint probe names, but it gates a real evaluator.

## Seam verdict

The tracer discovers one real evidence gap, not a collapsed architecture: chain ownership, explicit-binding suppression of automatic minting, alias/reference separation, and bridge ignorance of surface names are aligned. The bad seam is inside argument evidence. `parse_api` currently carries `value: p` as one opaque span, so the first binding reference at `31..32` cannot be typed, resolved, observed, or surgically cited without reparsing. That is exactly the pressure this vertical was meant to apply. The evaluator should not be implemented around the gap; the argument representation, plain-value/reference boundary, terminal-chain disposition, and provenance channel require user ruling first.
