# Aburo language specification — draft 0

Status: **pre-implementation design contract**. This document distinguishes what is settled from what is inherited, proposed, or still open. It is not yet backed by an implementation or conformance suite in this repository.

## 0. Authority markers

- **RULED** — Lars explicitly endorsed this direction in the design discussion. These are fixed unless he reverses them.
- **INHERITED** — behavior measured in the prior Koru resource-bridge interpreter. Evidence, not destiny.
- **PROPOSED** — a coherent design recommendation awaiting explicit acceptance or implementation proof.
- **ASPIRATIONAL** — a desired future direction recorded to shape design choices, not a capability claim or committed roadmap.
- **OPEN** — unresolved. Do not treat prose here as permission to improvise.

The previous interpreter is reference material. This specification is the authority for the new implementation once pinned by executable conformance probes.

## 1. Purpose and boundary

Aburo is an interpreted composition language for partial programs operating persistent resource bridges.

Aburo is **RULED**:

- a separate language in the Koru family, not a Koru profile or wire encoding;
- implemented in pure Koru;
- small, inspectable, teachable, and bounded;
- lenient in execution while strict about dataflow and meaning.

Aburo's implementation contract is pure Koru. Aburo is not specified as a freestanding host-native interpreter; it runs through a Koru resource bridge. Lower-level implementation substrates are outside the Aburo language contract even when they remain relevant to Koru compiler engineering.

Aburo deliberately does **not** promise:

- Koru's comptime system;
- Koru's open compile-time extensibility;
- arbitrary user-defined control forms;
- complete subflow parity;
- full compiled-Koru semantics.

`Expression` and `Source` may exist as text-carrying surfaces. Their presence does not imply comptime evaluation or open metaprogramming.

### 1.1 Single-unit programs — RULED direction

Aburo has no import system and no module graph. A program is a single unit processed top to bottom. Resource capabilities enter through the bridge's vocabulary; they are not imported as source modules. User-defined verbs are part of the same unit and become available after their definition. Forward references are not part of the initial execution model.

This does not prevent growth through the resource bridge. Reusable implementation belongs in Koru-backed resource verbs, not in an Aburo source-import system.

**OPEN:** whether user-defined verbs persist across bridge turns or are scoped only to the program/turn in which they are defined.

### 1.2 Bridge-composed execution — RULED direction

Aburo does have runtime machinery: parser, evaluator, itemization, state engine, and custody checking. A worldless runtime is not impossible in principle, especially as Aburo gains more native computation. It is simply not the initial product center. Aburo is bridge-first: meaningful capability execution normally requires composition with a Koru resource bridge carrying a world vocabulary.

The dependency is asymmetric in the intended architecture: a Koru resource bridge may be used directly by a compiled Koru program or by Aburo, while Aburo's resource execution requires the bridge. The bridge is therefore more general than Aburo; Aburo is one language surface over it. Pure Aburo computation without a bridge may eventually be meaningful, but it is outside the initial milestone rather than architecturally impossible.

The mandate is sharper for effects and resources: Aburo has no FFI and no native host-resource interface outside the Koru resource bridge. Aburo cannot mint resources and cannot cause external side effects except through bridge dispatch. Local pure computation may eventually run without a bridge, but resource creation, mutation of external state, I/O, and other effects are bridge operations by definition in the supported architecture. Forked implementations may choose otherwise; they are outside this specification.

The resource bridge plays a role analogous to a foreign-function or host-capability interface, but it is stronger than a raw FFI boundary: it carries typed resource identity, outcome branches, effect delivery, phantom custody, drainability metadata, introspection, and machine-inspectable failures. A host-language binding could theoretically target the same bridge, but only an adapter that preserves those contracts would receive their guarantees.

Genericity is achieved by composing a sufficiently broad resource bridge, not by centering a worldless Aburo runtime. A command-line interface, web server, agent loop, or other host may accept Aburo source and feed it into such a composed bridge; those are interfaces around bridge-composed execution.

This follows the vocabulary-parametric bridge direction measured in Kopium: a register/declaration surface derives the operative grammar, enforcement, vocabulary, prompt/introspection, and lifecycle behavior rather than requiring a bespoke interpreter per domain. The Aburo version must additionally promote the Koru resource information required here: outcome branches, yield-only effects, base resource types, phantom custody, and drainability classification.

An Advent of Code runtime is therefore not “the Aburo implementation” and not a separate language. It is a small Koru program that composes Aburo with a bridge exposing the puzzle/domain capabilities as resource verbs. Twenty-line runtimes are an aspiration and design pressure, not a measured claim. The plumbing target is small because reusable implementation belongs in Koru resources and the Aburo evaluator machinery, not in repeated runtime-specific glue.

## 2. The execution model

An Aburo reply is a **turn**. A turn contains one or more **items**.

### 2.1 Items — RULED direction, inherited mechanics

A physical line that begins an invocation starts a new sibling item. A line beginning with `|` or `!` belongs to the outcome/effect structure of the preceding invocation.

```text
get-user(id: 7)
get-reservation(id: 9)
get-policy(name: "cancel")
```

These are three independent items in one turn.

```text
fetch-user(id: 7)
| found user |> inspect(user)
| missing _ |> report-missing()
```

This is one item with two outcome arms.

**RULED:** a trailing `|>` does not merge later physical lines into one continuation. Itemization is structural and happens before validation/execution. A trailing pipe may mark an open partial composition, but it is not an inter-line connective.

**OPEN:** the exact treatment of blank lines, comments, indentation, and lines beginning with effect markers before any invocation.

### 2.2 Failure isolation — RULED direction

Sibling items are failure-isolated. A parse, validation, dispatch, or unhandled-branch boundary in one item does not retroactively invalidate sibling items in the same turn.

Leniency means partial programs may run and failures become inspectable outcomes. It does not mean accepting semantically incoherent composition.

### 2.3 Runtime phantom custody — RULED direction

Aburo tracks phantom obligations as runtime custody state, not as surface type syntax. User-defined verb parameters may name a resource's base type, but do not annotate phantom state. A pressure form is:

```text
count-lines { file: *File } = ...
```

This means “a file resource,” not “a file in any particular phantom state.” Koru-style parameter annotations such as `*File<opened>` are not part of the initial Aburo surface.

Obligations originate in Koru-side resource contracts and are carried by the bridge as metadata associated with resource handles and bindings. Ordinary verb dispatch is the only discharge mechanism visible to Aburo. When a resource verb consumes or discharges a resource according to its contract, the bridge records that transition. Aburo authors cannot fabricate obligations, discharge them by syntax alone, or annotate phantom state manually.

The resource bridge must use Koru-side declarations to classify resource drainability when resource types and verbs are registered. Because Koru contracts carry phantom state on inputs, outputs, and branches, registration can know whether a resource state has a canonical discharge path, multiple valid discharge paths, or no discharge path visible to the bridge. This is bridge metadata, not Aburo surface syntax.

The drain classes are semantically distinct:

- **canonical drain** — exactly one safe discharge transition is available, so teardown may discharge automatically;
- **ambiguous drain** — multiple valid discharge transitions exist, such as commit versus rollback, so teardown must not choose silently;
- **no visible drain** — the bridge cannot discharge the resource state and must report it rather than dropping it silently.

The consequence is deliberate: resource custody errors are runtime failures rather than static guarantees. A double close, use-after-close, commit-then-rollback, or use of a resource in the wrong custody state must fail as a machine-inspectable runtime outcome. Aliases do not create independent custody; discharging a resource invalidates the shared handle for all aliases.

Discharged resources are no longer live or dispatchable. The bridge may retain tombstone/provenance information for inspection even when the live resource is gone; erasing all evidence is not required and would weaken diagnostics.

Aburo runtime teardown must drain live canonical-drain resources that were not explicitly drained. Teardown must use deterministic dependency-aware ordering. Ambiguous-drain resources require an explicit discharge decision before teardown, or an explicit drain policy supplied through a mechanism yet to be specified. If neither exists, teardown must produce a machine-inspectable undrainable-resource outcome rather than choosing commit, rollback, close, free, or any other ambiguous transition on the author's behalf. Exact drain-policy grammar and reporting surfaces remain **OPEN**. Automatic teardown is a safety boundary, not permission to hide outstanding-resource information.

This is not Koru's static phantom proof system. In particular, a base-typed user-defined verb does not by itself tell callers whether it borrows or consumes a resource. Runtime custody checking is the authoritative initial enforcement model. Static or inferred custody projection through user-defined verbs may become possible later, but is not required for the first implementation.

## 3. Invocation and direct values

The basic invocation spelling is:

```text
verb(field: value)
```

A direct `-> T` result may be explicitly bound with the canonical Koru-style spelling:

```text
produce(): payload
```

This binding is required when the value continues through a composition:

```text
produce(): payload |> consume(value: payload)
```

**RULED:** this is illegal:

```text
produce() |> consume(value: ...)
```

The pipe composes dataflow. If a produced value crosses a pipe, the program must name its disposition. Automatic bridge minting does not excuse hidden dataflow.

### 3.1 Bridge result memory and explicit runtime binding — RULED direction

A complete bare item is legal:

```text
produce()
```

Every dispatch produces bridge-owned invocation memory. Where the result is referenceable or custodied, the bridge mints or records an opaque reference/handle for it. Bridge reference names are always opaque implementation/custody identities, never semantic surface-language names.

**RULED:** in complete-program mode, the runtime never mints automatic language-visible binding names. Runtime-side binding introduction is explicit in the program. If a result is part of the program's meaning, the author names it with `: name`; explicit `: name` is therefore the only language-visible binding introduced for that invocation result. This does not erase the bridge-owned invocation record, custody state, or opaque reference/handle.

**RULED:** complete-program validation must prevent unhandled resource-carrying outcomes before execution starts. If an invocation contract can yield a branch carrying a resource or other custodied/referenceable payload, the program must account for that branch explicitly. Otherwise validation refuses the program before dispatch. The strict parser does not perform this check because it does not know verb contracts; a contract-aware shape/reference validation pass owns it.

Runtime invariant violations remain evidence, not semantics. If contract/version skew or a defective capability somehow produces an unhandled resource anyway, the bridge must still custody and record it behind an opaque reference with unhandled-branch outcome evidence. That defensive evidence never becomes a source-language binding and never makes the program valid.

**RULED direction:** automatic semantic minting is deferred stretch work for interactive/session profiles. It may later layer human/teachable names over already-existing opaque bridge references, but it is not part of the AoC complete-program nucleus. The two-step growth path is opaque references first, semantic minting second.

**OPEN:** exact validation behavior for an unbound non-void terminal direct result in complete mode — bridge-recorded deliberate non-binding versus contract/dispatch refusal — plus explicit discard spelling and semantics. This must not become hidden dataflow across a pipe.

### 3.2 Discard — PROPOSED

Explicit discard may be spelled with `_` where a binding would otherwise appear:

```text
produce(): _
```

The meaning is deliberate non-aliasing, not destruction. The bridge still owns and preserves the resource/result according to its durable semantics.

**OPEN:** whether `: _` is accepted for direct results, and whether it differs in any way from simply omitting a terminal binding.

## 4. Outcome branches

Branchful invocations use outcome arms:

```text
fetch-user(id: 7) | found user |> inspect(user)
```

Multiple arms may be written across lines in one item:

```text
fetch-user(id: 7)
| found user |> inspect(user)
| missing _ |> report-missing()
```

**RULED:** multi-arm handling is essential. A resource protocol cannot be predictive-only.

### 4.1 Predictive single-branch composition — RULED direction

A chain may predict one branch:

```text
fetch-user(id: 7) | found user |> inspect(user)
```

If `missing` fires instead, this chain stops at that boundary and reports `unhandled-branch`. The payload remains inspectable through bridge memory. Sibling items are not poisoned.

The correct term is **unhandled-branch**: the branch fired; the arm was absent.

### 4.2 Arm bindings

An arm binding is an alias:

```text
| found repo |> use(repo)
```

It does not own the resource independently of the bridge. The invocation result still exists in bridge memory according to the durable-binding rules.

The underscore form:

```text
| missing _ |> recover()
```

means the convenient alias is deliberately declined. It does not mean the result vanished, and it is not what makes the branch handled. The arm's existence is what handles the branch.

### 4.3 Branch payload access — RULED direction

An arm binding binds the whole payload. Aburo's initial surface does not import Koru's destructuring or forced-punning machinery into arm position. Payload fields are accessed explicitly through the binding:

```text
| branch binding |> use(a: binding.a, b: binding.b)
```

Koru-style destructuring such as:

```text
| branch { a, b } |> use()
```

is not initial Aburo surface. If encountered, it must be refused as unsupported rather than silently reinterpreted. Ordinary field access through a binding remains necessary; what is excluded is pattern destructuring, automatic punning, and implicit projection machinery in the binding position.

General pattern matching is likewise deferred. Outcome branches already perform the important sum-like discrimination at continuation boundaries, so the initial language does not need a second pattern-matching machinery merely to handle branchful results. This does not rule out pattern matching forever; it means the pressure must come from first-class variant/data requirements that outcome branches cannot already express.

### 4.4 Contract-aware shape/reference validation — RULED direction

Strict parsing is vocabulary-blind and remains so. Complete-program validation is a later contract-aware pass over lowered schedule evidence plus bridge-visible capability contracts. It owns questions parsing cannot own: outcome coverage, payload custody shape, reference use, explicit binding presence, and whether resource-carrying branches are accounted for.

For complete programs, validation runs before execution. A program that can produce an unhandled resource-carrying outcome is refused before the first dispatch. This is not a parse error and must not be reported as one; it is a machine-inspectable validation refusal with branch, invocation, contract, and provenance evidence.

The exact coverage algebra remains **OPEN**: whether payloadless branches may remain unpredicted, how explicit discard participates, and whether branch coverage is all-or-nothing per invocation or refined by payload type. The ruled part is narrower and firm: unhandled custodied/resource payloads are not a legal complete-program outcome.

## 5. No implicit `ok` doctrine — RULED direction

The prior bridge used a synthetic `ok` outcome so direct `-> T` returns could be chained as:

```text
produce() | ok payload |> consume(value: payload)
```

That spelling is rejected as the taught Aburo surface. A direct result is not a branch outcome. Aburo's canonical spelling is:

```text
produce(): payload |> consume(value: payload)
```

**OPEN:** whether legacy `| ok` remains temporarily accepted for migration, or is refused immediately once `): name` exists. It must not remain equally taught doctrine.

## 6. Binding lifetimes

Aburo has three distinct binding scopes.

### 6.1 Item scope — INHERITED

Bindings created inside one continuation chain are available along that chain according to the composition structure.

### 6.2 Turn scope — INHERITED, PROPOSED to preserve

Explicit aliases produced by an item may be visible to later sibling items in the same turn. This allows independent items to compose through bridge memory without requiring one physically nested chain.

### 6.3 Durable bridge scope — INHERITED, RULED direction

Durable memory is what makes partial, incremental agent-authored programs possible. A dispatch therefore produces bridge-owned memory of its result even when no language-visible binding name is minted. That memory includes invocation provenance, custody state, and an opaque bridge reference/handle where the result is referenceable.

**RULED:** explicit aliases and automatic minted bindings are names in a language runtime's binding environment. Opaque references are bridge-owned identity/custody handles. A reference is not a binding, and a binding is not ownership. Explicit `: name` suppresses the automatic minted binding name but does not suppress the bridge-owned result record or reference.

Neither aliases, minted bindings, nor references imply resource ownership transfer by themselves. Ownership and custody transitions remain contract-governed bridge operations.

### 6.4 Shared bridges and opaque references — RULED north-star direction

The resource bridge is a multi-runtime capability membrane, not an Aburo-private object. Multiple language runtimes in one process — initially Aburo runtimes, potentially Lua, Python, compiled Koru, or other embeddings — may connect to the same bridge and cooperate through its capabilities. A resource or result produced under one runtime must be transferable to another runtime only as an explicit opaque bridge reference, never as a runtime-internal pointer or imported module object.

This direction makes the bridge a sandbox boundary as well as a composition substrate. A Lua or Python runtime exposed only through bridge capabilities can be locked down to the vocabulary, resources, budgets, and custody rules the bridge chooses to expose. The same is true for a second Aburo runtime.

Serializable references are attractive because they make cross-runtime transfer, inspection, and controlled delegation possible within the authority and lifetime of the issuing bridge. They are also dangerous for the same reason: a reference is a capability. Serialization, transmission, revocation, expiration, and authority amplification must therefore be explicit bridge semantics rather than accidental byte encoding.

**RULED:** plain immutable values are not bridge resources merely because they cross a runtime boundary. Integers, booleans, characters, immutable text, and immutable data structures cross by value/serialization or ordinary call representation. They may be interned or shared as an implementation optimization, but semantically they are copied data, not custodied authority.

**RULED:** custodied or capability-bearing entities — files, sockets, processes, transactions, connections, stateful host objects, and other non-copyable world objects — live in the bridge as first-class resource activations behind opaque references. A resource activation carries its contract state machine, phantom/custody obligations, transition history, provenance, and operational metadata such as creation and last-touch evidence where available.

**RULED:** the bridge does not generically persist or reconstitute the intrinsic state of a resource activation. A file handle, socket, process, or connection is a live host capability, not durable data. A serialized reference is an opaque authority token valid only within the lifetime, scope, and policy of the issuing bridge; bridge/process death invalidates or tombstones it. Audit logs, transition history, and provenance may be persisted as evidence, but they do not recreate the resource. Domain-specific checkpointing or reacquisition must be explicit capability behavior, never generic bridge persistence.

The bridge may support lifecycle policies such as idle expiration, memory-pressure eviction, or time-based auto-discharge. These are operator/bridge policies, not hidden language semantics. They must be explicit, observable, contract-respecting, and machine-inspectable. Auto-discharge must never silently fabricate success, erase evidence, or violate a visible obligation; subsequent use of a discharged reference must produce the ruled custody failure.

**OPEN:** reference representation, serialization format, identity lifetime, revocation/expiration, cross-runtime custody transfer, conflict resolution, lifecycle-policy surface, history retention bounds, memory-pressure behavior, and the exact taxonomy of which opaque world objects count as resource activations.

### 6.5 Bridge attachments and grammar profiles — RULED direction

One resource bridge may serve multiple runtime attachments. Each attachment has one active grammar/vocabulary profile at a time; different attachments may use different grammars even when they share the same bridge. This is deliberately a `1:N` bridge-to-grammar/runtime relationship.

**RULED:** grammar shapes expression but is not the enforcement root. A grammar/profile controls what a runtime can conveniently parse, write, and understand. Dispatch authority is enforced by the bridge against the attachment/session, its vocabulary profile, its reference custody, and explicit transfer rules. A runtime must not gain power merely by guessing, copying, scraping, serializing, or constructing a verb name or resource reference outside its grammar.

This preserves both deployment shapes: bridge-per-runtime for strong isolation, and shared-bridge/separate-profiles for cooperating runtimes with partitioned authority. Security boundaries live in bridge policy and reference custody; grammar remains a teaching and expression surface.

### 6.6 Drain substrate — RULED direction

`std/store` is drain-discipline evidence, not the literal activation substrate of the resource bridge. The bridge should copy its discipline — canonical discharger discovery, explicit drain behavior, deterministic participant ordering, drain-refusal diagnostics, and machine-inspectable teardown evidence — while implementing its own dynamic heterogeneous activation registry.

For the initial AoC nucleus, deterministic teardown/drain is required; Orleans-style generational drain, idle timers, and memory-pressure eviction are future policy work rather than current requirements.

## 7. User-defined verbs — RULED direction

Aburo verbs are defined directly by their implementation head and result marker. No separate declaration keyword is required when the implementation shape is unambiguous. The implementation is the source of truth; the public verb declaration is a derived projection that remains introspectable.

The three implementation markers are semantic, not decorative:

- `=` introduces a subflow implementation;
- `->` produces one direct value;
- `=>` produces a named outcome branch.

Canonical pressure examples:

```text
sum { a: i32, b: i32 } -> a + b
```

```text
answer {} -> 32[i64]
```

```text
forward {} => branch-b
```

A definition with no `->` or `=>` result production is void-shaped. Result *shape* is always inferable from these markers: void, direct value, or outcome-producing. Exact result *type* is inferable where the implementation is mechanically closed; otherwise it may require explicit local ascription. The contract must be computed without executing the verb.

Postfix type ascription such as `32[i64]` is the canonical pressure form for attaching type information locally to a produced value. This keeps type information at the value-producing site instead of requiring a redundant remote declaration. Its exact grammar remains subject to conformance pinning, but the direction is ruled.

Branch-producing implementations obey a small outcome algebra:

- one implementation cannot mix direct `->` production with outcome `=>` production;
- distinct branch names may carry distinct payload shapes;
- every production of the same branch name must agree in payload shape and type;
- branch payloads may be simple values or structured values;
- `=> branch-name value` and `=> branch-name { complex: value, other: thing }` are the canonical pressure forms.

Aburo inherits Koru's canonicalization rules for degenerate wrappers:

- **Unary product collapse.** A complex/record type containing exactly one value collapses to that value's type. `{ illegal: i32 }` is canonically `i32`; the wrapper adds no discriminating power.
- **Unary outcome collapse.** A verb with exactly one continuation branch must use direct `->` shape instead. A singleton outcome is not meaningfully an alternative outcome set.

Together these rules make projected contracts deterministic. Without them, two implementations with the same meaning could expose different public shapes merely because one carried a unary wrapper.

The initial user-defined verb surface deliberately excludes Koru's broader bidirectional control machinery: no effect production with values returned into the producer, optional branches, panic branches, or arbitrary compile-time control forms. Simple consume-side yield-only effect branches are part of the initial language and are ruled in §8.2. `when`-style guards versus pattern matching remain **OPEN** and must be decided from executable pressure, especially the Advent of Code workloads, rather than imported merely because Koru is expressive enough to support them. Structured control is separate from that question and is ruled below.

## 8. Control forms

### 8.1 Language-owned structured control — RULED direction

Aburo does not inherit Koru's user-space keyword machinery for its initial control forms. Implementing that machinery would import precisely the open compile-time/control-form complexity Aburo is deliberately avoiding. Instead, `if`, `switch`, `for`, and `while` are language-owned structured control constructs.

This is an ownership ruling, not yet a final grammar ruling. Their exact spellings, block structure, expression/statement status, and relationship to wire items must be pinned by conformance probes. The ruling is that these forms belong to the core language rather than to user-defined control-flow machinery.

The reasons are structural:

- interpreted Aburo needs a small, direct way to express native computation;
- closed core forms are easier to analyze, budget, introspect, and teach than open user-space control forms;
- Advent of Code-style workloads require conditional execution and iteration before they require guards or pattern matching;
- keeping these forms core prevents the language from depending on Koru's compile-time control machinery merely to express ordinary programs.

`for` is naturally bounded by its iterated input. `while` is not. Therefore `while` is language-owned but never a license for unaccountable execution: the interpreter must have execution budgeting, interruption, or cancellation semantics capable of stopping runaway loops. Remote side effects inside loops remain especially cost-sensitive and must not be hidden by syntax.

Koru's additional `@`/`#` looping machinery and its recursion-to-`while` rewriting machinery are not part of the initial Aburo surface. This defers the transformation/optimization machinery; it does not by itself rule whether recursive verb invocation is legal. If recursion is admitted, it must remain depth- and resource-budgeted like every other potentially unbounded execution form.

`switch` is ruled into the initial control surface as scope-wide guard dispatch with no scrutinee. It walks pattern branches in written order; each branch guard is evaluated in the ambient binding scope; the first true guard wins; `default` is the guardless final arm. Semantically it is the flattened form of the nested `if` / `else if` / `else` staircase, with the same ordering and short-circuiting discipline.

The branch-name substrate behind this is ruled as well. A quoted branch name may be spelled either:

```text
| [pattern] binding |> ...
| `pattern` binding |> ...
```

The two spellings are equivalent source encodings of one arbitrary branch-name string. The glyphs never enter the semantic branch name. Backtick form is verbatim text; bracket form uses balanced-bracket scanning so nested bracketed text remains part of the name. This substrate exists because transform-like dispatch surfaces need branch names that are data rather than identifiers. It does **not** by itself admit general pattern matching.

General destructuring pattern matching remains deferred for the initial surface because outcome branches already discriminate branchful results. Guarded `switch` dispatch is now ruled because it answers ordinary multi-way native computation without requiring a scrutinee or nested `if` chains.

`if`, `switch`, `for`, and `while` answer the prior question: how native Aburo computation controls execution at all.

### 8.2 Yield-only effect branches — RULED direction

Koru distinguishes terminal outcome arms (`|`) from effect branches (`!`). The distinction is fundamental and Aburo preserves it:

- `| branch` selects or predicts a terminal outcome;
- `! effect` receives repeated or open-ended delivery.

Aburo includes simple consume-side effect branches in the initial language. An effect arm may fire zero or more times before a terminal outcome fires:

```text
for(1..4)
! each i |> use(i)
| done d |> use(d)
```

The same shape serves streaming resources as well as language-owned iteration. Lines from a file, regex matches, socket messages, progress events, chunks, and other resource deliveries are not special control forms; they are `0..N` effect deliveries followed by terminal outcomes.

Mixed effect/outcome protocols expose a real layout constraint. A flat single-line spelling such as:

```text
for(1..N) ! each i |> print(i) | done |> finish()
```

is structurally ambiguous: `| done` could belong to the outer `for`, or to a branchful invocation inside the `! each` handler. Aburo cannot resolve that ownership through type or vocabulary information, because partial programs must remain parseable before dispatch and before the meaning of every verb is known. Arm ownership must therefore be syntactic.

The canonical mixed-protocol shape is multi-line, with effect and outcome arms appearing as their own leading lines:

```text
for(1..N)
! each i |> print(i)
| done |> finish()
```

This is consistent with Aburo's existing newline itemization. The exact indentation and nesting rules for branchful handlers remain **OPEN** and must be pinned before the grammar is implemented. Single-line mixed effect/outcome protocols are not a promised surface.

Initial Aburo effect branches are **yield-only**. The handler receives each typed delivery, but cannot return a value or continuation back into the producer. Koru's bidirectional generator shape:

```text
! some-effect a |> do-something(a): c => branch-result c
```

is explicitly outside the initial surface. It is powerful Koru machinery, not an Aburo admission ticket. A later Aburo may deserve it, but only after the simple streaming/iteration protocol is honest.

Payload typing mirrors outcome consistency: every delivery through the same effect name must agree in payload shape and type. Distinct effect names may carry distinct payload shapes.

Initial effect producers are language-owned constructs such as `for`, or host/resource verbs exposed through the bridge. Arbitrary user-defined effect-producing verbs are not part of the initial surface. This keeps consumption simple without yet requiring Aburo to implement general effect production.

Effect branches do not remove budgeting requirements. A producer may be long-running or effectively unbounded even when it is yield-only, so interruption, cancellation, and execution budgets remain mandatory. Remote side effects inside loops and effect handlers remain especially cost-sensitive and must not be hidden by syntax.

## 9. State, naming, and collections — RULED direction

Aburo does not provide general mutable variables. State is explicit and containerized. The initial state model separates four kinds of names:

- **const** — immutable naming of values;
- **capture** — scoped mutable accumulator/state cells;
- **store/grid** — mutable collection structures;
- **bridge bindings** — durable names for invocation results and resources, distinct from local computation state.

### 9.1 `const` — immutable naming

`const { ... }` is inherited as a pressure form for immutable naming. It introduces names for values; it is not a mutable assignment mechanism and does not permit rebinding.

Canonical pressure shape:

```text
const {
    name: "Claude"
    count: 42[i32]
}
```

The exact scope rules are **OPEN**: module scope, verb-local scope, and turn/session scope must not be conflated. The ruling is semantic: `const` names are immutable after introduction.

### 9.2 `capture` — explicit mutable state

`capture` is a first-class language concept in Aburo rather than a user-space control-library construct. It is the canonical mechanism for accumulator-style mutable state. This is deliberately narrower than general variables: mutation has a container, a scope, and an observable protocol.

The exact grammar and update protocol remain **OPEN**, but the design pressure is Koru's capture model: seed the state, update it explicitly, and read the terminal value explicitly. Snapshot-style updates are the desired direction because they avoid casual ordering-dependent partial mutation.

Capture semantics must be reconciled with yield-only effect branches. Updates inside `!` handlers must have deterministic ordering and cancellation behavior. Asynchronous or concurrent mutation semantics are not part of the initial surface.

Nested captures are part of the required semantic direction. Without them, independent accumulators cannot compose across nested loops and subcomputations without being manually merged into one monolithic cell. Aburo's routing rule is explicit rather than implicit: every capture is named, and capture fields are always read and written through fully qualified capture paths. A `captured` block never infers its target cell from an unqualified field name.

Because qualification is mandatory, nested captures may reuse field names. The capture root name — not the field name alone — determines the target. Capture root names participate in the same program/session uniqueness discipline as store and grid root names: collisions are refused rather than resolved through shadowing or pass order.

A single `captured` update may span multiple named captures when its write paths are fully qualified. All field expressions are read against the pre-update snapshot before any writes are applied. This preserves cross-cell consistency and avoids ordering-dependent partial mutation.

This model makes capture structurally similar to store and grid: a named mutable container with explicit structured writes. Koru's `! as` capture aliasing and terminal capture-read machinery are therefore not presumed to be necessary in Aburo. The exact lifecycle grammar remains **OPEN**, but implicit unqualified capture routing is ruled out.

`capture`/`captured` and `stored` blocks are native Aburo language forms even though Koru implements much of this machinery through user-space `Source`-parameter control constructs. Their simplicity in Koru is evidence that the semantic surface is small; first-classing it in Aburo removes the need to reproduce Koru's user-space control machinery.

### 9.3 `store` and `grid` — first-class collection constructs

`store` and `grid` are first-class Aburo language constructs, not user-space library modules and not merely builtin verbs. Together with `capture`, they form the initial state/collection keyword family.

Canonical construction pressure:

```text
store(name, capacity: 40) { ...shape... }
grid(name, dimensions) { ...shape... }
```

A store declares capacity up front. If capacity is omitted, the capacity is `1`, making the store effectively a singleton instance of its shape. Koru's strict SOA layout is implementation machinery and is not part of Aburo's language contract.

Grid dimensions may be expression-shaped text. A spelling such as `4x5` is canonical pressure for dimension expressions: the `grid` construct owns the collection semantics, while `Expression` carries the dimension notation and is interpreted locally by that construct.

Both stores and grids require explicit indexing and iteration. Both use the `stored` keyword for structured writes, paralleling capture's explicit update discipline. Koru evidence uses spellings in the family of `std/grid:stored { cells[i].v: value }`; Aburo inherits the semantic shape, not the library namespace. Exact grammar remains subject to conformance pinning, but first-class `stored` writes are the ruled direction.

Store and grid root names are unique within one Aburo program/session. This is intentionally stricter than a general lexical-shadowing model. Aburo is meant for small composition programs, and the cost of choosing distinct state-container names is low compared with the cost of ambiguous or resolution-dependent `stored` writes. The rule applies to store/store, grid/grid, and store/grid collisions alike. Independent programs or sessions may reuse the same names; a future module/library system may revisit the boundary, but the initial language refuses collision rather than inventing qualification machinery.

Their initial Aburo versions deliberately exclude Koru's advanced machinery:

- no reactivity/watch machinery;
- no proto support;
- no compiler-level type-state machinery;
- no strict SOA layout guarantee as language surface.

The desired semantic split is simple: a store is a capacity-explicit dynamic mutable collection; a grid is a dimension-explicit fixed structured collection. Exact insertion, removal, iteration, indexing, and ownership semantics must be derived from real workloads, especially Advent of Code. A general heap-based list is not part of the initial collection surface.

### 9.4 No general assignment

Aburo does not need ordinary variable assignment to be a useful interpreted language. Immutable `const` naming, explicit capture cells, mutable collections, and bridge bindings cover distinct state responsibilities without making every name potentially mutable.

This is not a purity posture. It is an explicitness posture: mutation exists, but it is visible, scoped, and containerized.

## 10. Values, expressions, and source text — MIXED

The exact initial value model is open. It must be specified before implementation. Expected candidates include scalar values, structured values, resource references, and text values, but no type list is ratified here.

**RULED:** `Expression` and `Source` are part of the Aburo language. They are first-class text-carrying forms, valued for their syntax as well as their implementation utility:

- `Expression` captures expression-shaped text;
- `Source` captures source/prose/block text.

They do not import Koru's compile-time transformation semantics merely by existing. Their exact literal spellings, evaluation rules, and relationship to program values remain **OPEN**.

### 10.1 Typed argument protocol — RULED direction

Initial invocation arguments are a small typed protocol grammar, not a general expression language. The initial node kinds are:

- named fields such as `value: p`;
- literals as ruled by the value model;
- binding references such as `p`;
- field access such as `payload.floor`.

Every node must carry exact source-global provenance, with punctuation and trivia recoverable through immutable source evidence. This representation exists so lowering can construct typed execution input without reparsing and so surgical program transformation can cite introductions, references, fields, and separators precisely.

**RULED:** nested invocation is illegal inside argument expressions. This shape is refused:

```text
consume(value: other-verb(p))
```

The required composition shape is explicit sequencing:

```text
other-verb(p): binding |> consume(value: binding)
```

This is a language-shaping rule, not a temporary parser limitation. It keeps invocation order and side effects visible in composition structure, prevents hidden evaluation order, and preserves a flatter program representation that is easier to inspect, transform, and execute honestly.

Closures and anonymous function values are outside the initial argument surface. This avoids Koru-style lexical escape/capture machinery in the first evaluator nucleus. It does not eliminate binding visibility questions: resource custody belongs to the bridge, but whether a name is visible still belongs to the runtime/session and evaluation seams.

Arithmetic, comparison, operators, and richer expression forms are outside the initial argument protocol. They belong to the separate native-computation expression lane when capture updates, `if`, `switch`, `for`, and `while` verticals force them. The argument protocol may expand later through its own tracer vertical rather than silently becoming a general expression language.

## 11. Parsing architecture — PROPOSED direction

Aburo should use layered parsing:

1. `std/regex` for terminal recognition;
2. `std/parser` for structural grammar where practical;
3. Aburo-specific itemization/recovery for partial programs and turn semantics.

This is not a fallback arrangement. Regex is the terminal layer; parser machinery is the structural layer. The open problem is that current `std/parser` is strict and whole-input-oriented, while Aburo requires partial-input operation, per-item recovery, and useful boundary diagnostics.

**RULED:** the parser must have a complete-program mode in addition to its partial/session mode. Complete mode demands a complete syntactic program and rejects incomplete composition boundaries. Partial/session mode remains the normal resource-bridge posture; complete mode exists for files, generated programs, conformance oracles, and any context where an unfinished tail is a defect rather than an open continuation.

The grammar must become machine-readable. The conformance corpus must pin both accepted and refused programs.

## 12. Error and outcome vocabulary — OPEN shape, RULED posture

Errors are surface, not afterthought. The minimum semantic classes are expected to include:

- parse errors;
- validation errors;
- dispatch errors;
- unhandled branches;
- partial compositions;
- scope/capability refusals.

Exact names, payloads, and rendering are open. They must be teachable and machine-inspectable rather than prose-only.

## 13. Introspection and observability — OPEN

The prior bridge exposed vocabulary, grammar, state, bindings, and observer channels. Those are useful pressures but not automatically Aburo doctrine.

The new surface must distinguish:

- declared application vocabulary;
- bridge/runtime introspection;
- observability for agents and humans;
- harness diagnostics that must never masquerade as language.

No fetch-a-manual escape hatches. The surface must compute what the operator needs.

## 14. Relationship to Koru — RULED

Aburo is not compiled Koru. It may reuse canonical-Koru spelling where that spelling serves Aburo's semantics, but transfer is a benefit rather than a promise.

The accurate formulation is:

> Aburo uses Koru-family invocation and composition shapes, interpreted as partial programs over persistent resource bridges.

An agent fluent in Aburo will find parts of Koru familiar. A Koru programmer will find parts of Aburo familiar. Neither is a complete substitute for the other.

## 15. Compile-time potential — PROPOSED

### 15.0 Program representation preservation — RULED architectural constraint

No architecture seam may irreversibly discard information required for program introspection, transformation, or source reconstruction. Parse evidence, lowering, execution input, and any later first-class program values must preserve enough structure, token/trivia evidence, and provenance for an unchanged program to render byte-identically and for a surgical transformation to cite exactly what it changed.

This is not a license for unconstrained self-modifying execution. The long-term surface is an explicit, capability-controlled program-building and transformation protocol: structural constructors and destructors, lossless source/token evidence, node provenance, replacement/splice operations, and deterministic rendering. The constraint is architectural now because a one-way lowering pipeline that destroys source structure would make the later Lisp-like surface impossible to retrofit honestly.

Aburo's smallness creates a possible compile-time role, but interpretation alone does not create metaprogramming power. The Lisp lesson is precise: self-manipulation becomes powerful when programs are manipulable as first-class data. Aburo must not assume that merely being interpreted makes it macro-capable.

The long-term opportunity is real. Koru compile-time transforms currently manipulate ASTs primarily through Zig procs and compiler-internal objects. If Aburo gains a deterministic evaluation lane and a first-class program/AST representation, user-space transforms could increasingly become Aburo programs rather than Zig code. Zig would remain the host boundary and performance substrate, while language-level transformation logic moves into Aburo.

Required capabilities before that is real:

- a deterministic, resource-limited pure evaluation mode;
- first-class program/AST values with constructors and destructors;
- a staged quotation/evaluation or explicit program-building protocol;
- compiler capability objects such as program, invocation, type, scope, and diagnostic;
- deterministic expansion ordering and cacheable results;
- hygiene and provenance rules for generated syntax;
- error reporting that carries source locations through transformation.

The compile-time lane must not silently gain resource-bridge side effects. Effects available to ordinary Aburo sessions are not automatically available during compilation; compilation requires explicit capabilities and reproducibility.

This is a north-star compatibility goal, not an initial implementation requirement. The first Aburo nucleus remains resource-bridge interpretation. Compile-time use becomes credible only after the core evaluator, value model, and program representation are stable.

### 15.1 Compiler bootstrap trajectory — ASPIRATIONAL

The longer arc is not merely “Aburo can run during compile time.” It is a migration path for Koru's implementation itself.

Koru's frontend parser is currently hand-written Zig. Aburo's parser work is a stepping stone toward replacing that arrangement incrementally: first prove regex terminals plus `std/parser` structure on Aburo, then use the same machinery to specify and implement larger Koru-family grammars. The existing Zig parser remains the behavioral oracle while the new parser is brought up beside it.

This is plausible because Koru's compiler is already partly arranged as a Koru program. `koru_std/compiler.kz` models backend compilation as explicit compiler flows — for example `coordinate` composes context creation, elaboration, and analysis, while `analysis` composes release-gate and validation passes. The beautiful part of that architecture is that compiler passes are already visible as Koru composition. The ugly part is that too much of their meaningful work still escapes into Zig procs.

The target is not “no Zig.” The target is a smaller Zig boundary:

- Zig performs host effects, memory/runtime primitives, and performance-critical substrate work;
- Koru/Aburo expresses compiler semantics, passes, transformations, and program manipulation;
- compiler objects are exposed as structured capabilities rather than raw implementation details;
- migration happens one pass, one transform, or one grammar fragment at a time;
- the existing compiler and parser remain the oracle until the replacement is proven.

The experimental `ccomp` backend widens this trajectory: C can become a portable compiler artifact rather than a hand-written implementation language. A future chain may be Zig-hosted Koru/Aburo development, C emission through `ccomp`, then compilation through CompCert or another C toolchain. CompCert is attractive because verified compilation, small dependency surfaces, and bootstrap portability may matter as much as raw compile-time speed. Its use carries no automatic performance claim: compile-speed and generated-code performance must be gated against correctness first and then measured. CompCert verifies compilation of the C input within its semantics; it does not prove that the generated C correctly implements Koru.

A central missing capability is first-class program manipulation. Koru can already pass a `*Program` into compile-time tors, but the language does not yet provide a humane way to inspect, decompose, transform, and reconstruct that program. Aburo's compile-time subset should be designed around exactly that gap. If Aburo can manipulate programs as values, it becomes the missing user-space layer between Koru's composition model and the compiler's Zig internals.

This must not become a big-bang rewrite. The migration order is deliberately incremental:

1. Aburo evaluates its own small language kernel;
2. Aburo gains first-class program values and deterministic evaluation;
3. selected compile-time transforms move from Zig into Aburo;
4. parser fragments are generated or interpreted through the shared regex/parser machinery;
5. compiler passes migrate only where the oracle proves semantic parity.

The measure of success is not how little Zig exists. It is whether Zig has been reduced to the honest host boundary while language semantics are written in the language family itself.

## 16. Initial conformance matrix

These cases must become executable probes before implementation choices harden.

| id | case | expected status |
|---|---|---|
| C-001 | bare `produce()` as complete item | legal; durable mint |
| C-002 | `produce(): p` | legal; explicit binding |
| C-003 | `produce(): p |> consume(value: p)` | legal chain |
| C-004 | `produce() |> consume(...)` | refused; missing direct binding |
| C-005 | `produce() | ok p |> ...` | rejected or legacy-only; never taught |
| C-006 | newline-separated invocations | sibling items |
| C-007 | leading `|` lines | same item's outcome structure |
| C-008 | `fetch(...) | found x |> use(x)` | predictive branch chain |
| C-009 | multi-line `| found` / `| missing` arms | one item, alternative handling |
| C-010 | unpredicted admitted non-resource branch fires | chain boundary `unhandled-branch`; siblings survive |
| C-011 | `| branch _` | explicit alias discard; result still bridge-preserved |
| C-012 | trailing `|>` before newline item | does not merge items |
| C-013 | void tor followed by bare `|>` | legal if truly no result/outcome |
| C-014 | arm on void tor | refused; nothing to arm |
| C-015 | terminal `: _` | open pending explicit ruling |
| C-016 | blank/comment/indentation combinations | open pending grammar |
| C-017 | `for(1..4) ! each i |> use(i) | done d |> use(d)` | legal yield-only iteration protocol |
| C-018 | block-bodied `for { ... }` loop shape | refused as unsupported initial surface |
| C-019 | `Expression` and `Source` forms | accepted as language forms; exact spellings pending |
| C-020 | complete-program mode with incomplete tail | refused as incomplete |
| C-021 | partial/session mode with incomplete tail | admitted as partial composition boundary |
| C-022 | `sum { a: i32, b: i32 } -> a + b` | keywordless direct verb definition; projected contract |
| C-023 | `answer {} -> 32[i64]` | direct verb definition with local type ascription |
| C-024 | `name {} = ...` | keywordless subflow verb definition |
| C-025 | `forward {} => branch-b` | outcome-forwarding verb definition |
| C-026 | direct `->` mixed with outcome `=>` in one implementation | refused |
| C-027 | same branch name produced with inconsistent payload types | refused |
| C-028 | unary complex payload `{ illegal: i32 }` | canonically collapses to `i32` |
| C-029 | unary continuation-only verb shape | refused; direct `->` required |
| C-030 | distinct branch names with distinct payload shapes | legal when each branch is internally consistent |
| C-031 | language-owned `if` control | required; exact spelling and composition status pending |
| C-032 | language-owned `for` control | required; exact spelling and iteration domain pending |
| C-033 | language-owned `while` control | required; must remain interruptible/budgeted |
| C-034 | `| branch binding |> use(a: binding.a)` | explicit payload field access legal |
| C-035 | `| branch { a, b } |> use()` | refused as unsupported destructuring/punning surface |
| C-036 | Koru-style `@`/`#` loop spellings | outside initial surface; must not be accepted by analogy |
| C-037 | effect arm firing zero times followed by `done` | legal; terminal outcome still fires |
| C-038 | `! effect a |> do(a): c => branch c` | refused; bidirectional effect return unsupported |
| C-039 | same effect name with inconsistent delivery payload types | refused |
| C-040 | arbitrary user-defined effect-producing verb | outside initial surface |
| C-041 | flat single-line mixed effect/outcome protocol | open pending layout grammar; ownership must not be guessed |
| C-042 | multi-line `! each` plus `| done` protocol | canonical mixed-protocol shape |
| C-043 | `const { ... }` immutable naming | required; exact scope grammar pending |
| C-044 | rebinding a `const` name | refused |
| C-045 | capture seed/update/terminal-read shape | required; exact grammar pending |
| C-046 | capture update inside a yield-only effect handler | deterministic ordering required; exact semantics pending |
| C-047 | `store(name, capacity: 40) { ... }` | required first-class construct; exact shape grammar pending |
| C-048 | `grid(name, dimensions) { ... }` | required first-class construct; exact shape grammar pending |
| C-049 | store/grid reactivity or proto machinery | outside initial surface |
| C-050 | omitted store capacity | canonical capacity `1`; singleton-shaped store |
| C-051 | `grid(name, 4x5) { ... }` | dimension expression pressure; exact `Expression` grammar pending |
| C-052 | indexing into store/grid | required; exact indexing grammar pending |
| C-053 | iterating store/grid | required; exact iteration protocol pending |
| C-054 | `stored { ... }` structured write | required for store/grid; exact grammar pending |
| C-055 | heap-based list type | outside initial surface |
| C-056 | nested named captures reusing field names | legal when fully qualified |
| C-057 | unqualified capture field write | refused |
| C-058 | one `captured` update spanning multiple named capture cells | legal when fully qualified; pre-update snapshot semantics |
| C-059 | store/grid root-name collision in one program/session | refused |
| C-060 | same-kind store/store or grid/grid root-name collision | refused |
| C-061 | capture root-name collision with another live state container | refused |
| C-062 | source import/module syntax | outside language; no import system |
| C-063 | use of a user-defined verb before its definition | refused as unknown/unavailable in top-to-bottom unit |
| C-064 | surface syntax for issuing/discharging phantom obligations | outside language |
| C-065 | bridge-issued obligation carried through explicit binding | required; runtime representation pending |
| C-066 | ordinary resource verb discharging an obligation by contract | required; enforcement boundary pending |
| C-067 | `count-lines { file: *File }` base-typed resource parameter | legal pressure shape; exact grammar pending |
| C-068 | phantom annotation such as `*File<opened>` in Aburo verb head | outside initial surface |
| C-069 | double discharge of one resource | machine-inspectable runtime failure |
| C-070 | use-after-discharge through any alias | machine-inspectable runtime failure |
| C-071 | runtime teardown with live canonical-drain resources | deterministic dependency-aware automatic drain required |
| C-072 | user-defined verb borrow/consume custody in projected contract | not statically guaranteed initially |
| C-073 | resource registration drainability classification | canonical/ambiguous/no-visible-drain metadata required |
| C-074 | commit-then-rollback through one resource handle | machine-inspectable runtime failure |
| C-075 | ambiguous-drain resource explicitly discharged before teardown | legal; no undrainable-resource outcome |
| C-076 | ambiguous-drain resource live at teardown without policy | machine-inspectable undrainable-resource outcome |
| C-077 | teardown choosing between ambiguous dischargers | refused; no silent domain choice |
| C-078 | resource state with no visible drain path | reported; must not be silently dropped |
| C-079 | Koru program composing Aburo evaluator machinery with a vocabulary bridge | required architecture; exact registration API pending |
| C-080 | worldless Aburo execution of pure language subset | outside initial milestone; not impossible in principle |
| C-081 | compiled Koru program using the same resource bridge without Aburo | required bridge independence |
| C-082 | resource dispatch without a composed resource bridge | refused/impossible |
| C-083 | FFI/native host interface outside the Koru resource bridge | outside language |
| C-084 | minting a resource without bridge dispatch | impossible in supported architecture |
| C-085 | external side effect without bridge dispatch | impossible in supported architecture |
| C-086 | `switch()` guard dispatch | legal; first true guard wins, `default` closes |
| C-087 | `| [pattern] binding` and ``| `pattern` binding`` | equivalent opaque branch-name encodings |
| C-088 | unterminated or unbalanced quoted branch name | refused as malformed branch syntax |
| C-089 | unchanged program re-rendered from program representation | byte-identical output required |
| C-090 | surgical program transformation | only intended source/provenance regions change |
| C-091 | explicit `: name` direct binding | sole language-visible runtime binding for that invocation result |
| C-092 | bridge result record after explicit binding | retained as opaque reference/custody memory |
| C-093 | same opaque reference shared by two connected runtimes | required north-star behavior; exact protocol pending |
| C-094 | runtime-internal pointer crossing bridge/runtime boundary | refused/impossible |
| C-095 | plain immutable value passed between runtimes | crosses by value/serialization, not custody reference |
| C-096 | file handle represented through bridge | opaque reference to contract-stateful resource activation required |
| C-097 | resource activation lifecycle evidence | state/history/provenance/last-touch metadata machine-inspectable where available |
| C-098 | use after policy-driven auto-discharge | machine-inspectable custody failure; no fabricated success |
| C-099 | nested invocation inside argument expression | refused |
| C-100 | explicit chain decomposition of nested invocation pressure | required |
| C-101 | closure or anonymous function in argument expression | outside initial surface |
| C-102 | serialized bridge reference after issuing bridge/process death | invalid or tombstoned; no generic resource reconstitution |
| C-103 | one bridge serving multiple runtime attachments/grammars | required north-star behavior |
| C-104 | verb outside attachment grammar/profile dispatched by crafted path | refused by bridge authority enforcement |
| C-105 | reference guessed/copied without legal transfer | refused or invalid under bridge custody rules |
| C-106 | bridge teardown with live activations | deterministic drain orchestration required |
| C-107 | unbound terminal chain step producing non-void direct result | bridge result/opaque-reference memory without automatic language-visible mint; exact validation behavior open |
| C-108 | complete program with potentially unhandled resource-carrying outcome branch | contract-aware validation refusal before first dispatch |

## 17. Immediate implementation order

The first implementation milestone is not the old interpreter ported. It is a nucleus:

1. implement the machine-readable lexical/item grammar;
2. implement direct invocation and `: name` binding;
3. implement outcome arms and predictive continuation;
4. implement sibling itemization and failure isolation;
5. implement one host-dispatch seam;
6. implement durable bridge result memory and opaque references;
7. run the conformance matrix against real execution.

Only after that nucleus exists should control forms, richer expressions, subflow-like definition, introspection, or comptime use be considered.
