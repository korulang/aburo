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
2. Validation behavior for unbound non-void terminal results and explicit discard. Bridge result records/opaque references are always retained; complete-program mode has no automatic language-visible minting. Semantic minting is deferred interactive/session work layered over opaque references, so spelling/collision mechanics are not on the AoC critical path.
3. Exact plain-value representation details. The plane split and initial argument protocol are now ruled: plain immutable values cross by value/serialization; custodied or capability-bearing entities use opaque bridge references; invocation arguments begin as named fields, literals, binding references, and field access with no nested invocation. Typed strict-parse evidence for labels, separators, references, and field access is now executable, but lowering/execution-input projection remains unresolved.
4. Exact branch-coverage algebra. Complete-program validation now rules out unhandled resource-carrying outcomes before first dispatch, but payloadless/non-resource prediction and explicit discard behavior remain open.
5. Public machine failure vocabulary and payloads.
6. Budget/interruption/cancellation surface.
7. Observability event/correlation schema.
8. Serializable reference format, lifetime, revocation, cross-runtime transfer, custody ownership, lifecycle-policy surface, and history retention bounds.

## Consequence

The direct-binding and binding-reference traces are now complete. Typed strict-parse evidence for the initial argument protocol is executable, including field access and nested-invocation recognition boundaries. The next architectural gate is not more argument parsing: it is lowering/execution input — especially terminal chain-step result disposition, value representation, and how typed parse-tree evidence becomes consumable schedule data without turning the evaluator or projection into a second parser.
