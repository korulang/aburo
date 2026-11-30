# Canonical seam map synthesis — bare `produce()`

This synthesizes the two independent traces `001-bare-produce.md` and `bare-produce.md` before follow-on verticals harden their differences into architecture.

## Agreed canonical seams

1. **Itemization** owns physical layout, sibling boundaries, arm attachment, opacity, recovery, partial tails, and mode verdicts. It never knows verb meaning or execution.
2. **Strict parsing** owns whole-line grammatical acceptance/refusal. It never owns newline recovery, session state, vocabulary, or execution.
3. **Lowering** owns composition validation and normalization into executable schedule evidence. It may interpret structural presence/absence, reject invalid composition, and preserve provenance. It must not become a second parser and must not know whether a verb exists.
4. **Evaluation** owns execution semantics: schedule order, vocabulary resolution, contract-shape checking, value flow, direct/outcome protocol treatment, and item-local failure stopping. It must not know parser internals or world implementation.
5. **Runtime/session** owns turn/session identity, visibility of names, sibling isolation, budgeting/interruption, completion ordering, and custody-checking posture.
6. **Bridge/world** owns ambient vocabulary registration, capability contracts, dispatch, direct/outcome/effect truth, durable invocation memory, resource transitions, custody metadata, and external effects. It must never parse or depend on Aburo source shape.
7. **Observability** owns structured correlation and rendering of already-produced evidence. No language failure originates there and it is never a second control channel.

## Parse API ruling

The two traces are compatible when stated precisely:

- `parse_api` is sufficient **structural evidence** for the bare `produce()` invocation slice when paired with immutable source and mode.
- `parse_api` is not execution input as a whole.
- Execution input is the lowered executable schedule plus execution context.
- Even bare `produce()` requires facts parse evidence must never own: session/turn identity, visible vocabulary/contracts, prior bindings, budget/cancellation policy, durable-memory context, correlation identity, and result/custody receipts.
- Larger verticals additionally require a value-parsed argument/binding representation that the current flat argument spans do not yet provide.

Therefore the seam is real: parse evidence feeds lowering; lowering produces execution input; runtime/session supplies execution context; evaluation never reparses source.

## Durable minting ruling

Both traces preserve the spec placement: automatic durable minting of bare invocation results belongs to bridge memory, not local evaluator convenience. The exact deterministic minting algorithm, collision behavior, display format, and visibility rules remain user-ruling-level OPEN questions.

## Provenance constraint

Source provenance must survive through lowering as opaque correlation/citation evidence. Runtime and bridge may carry provenance tokens, but neither may depend on parser internals or byte-span mechanics. This is required for teachable machine-inspectable failures without letting downstream seams become parsers.

## Immediate open rulings

1. Verb resolution precedence among language constructs, user-defined verbs, and ambient bridge vocabulary.
2. Durable minting algorithm, collision behavior, display format, and visibility **for unnamed results**. Explicit `: name` now suppresses the automatic minted binding name while the bridge-owned result record/reference remains.
3. Exact argument expression structure and plain-value representation details. The plane split is now ruled: plain immutable values cross by value/serialization; custodied or capability-bearing entities use opaque bridge references.
4. Whether bare invocation of a branchful verb is zero-branch prediction or validation refusal.
5. Public machine failure vocabulary and payloads.
6. Budget/interruption/cancellation surface.
7. Observability event/correlation schema.
8. Serializable reference format, lifetime, revocation, cross-runtime transfer, custody ownership, lifecycle-policy surface, and history retention bounds.

## Consequence

The next trace should be `produce(): p` direct binding, not AoC Day 1. It is the smallest vertical that pressures explicit aliases versus automatic durable names and begins the value/binding representation question without yet requiring full chain dataflow.
