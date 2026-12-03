---
type: belief
id: frag-activation-ordering-single-producer-vertical
provenance: ruled option 3 of the generation-keyed activation design fork, implemented 2026-12-03
ts: 2026-12-03
tags: [aburo, evaluator, activation, ordering, no-fallbacks, architecture]
---

Effect-activation ordering is ruled, not invented: the evaluator supports the
canonical single-producer vertical and loud-fails every effect topology
whose ordering cannot be derived, rather than freezing an unruled accident.
The derivable ordering is in-place instance expansion in static schedule
order — activationless static and terminal nodes yield one (node, -1)
instance in position, and a matched effect arm head expands at its static
position into generation groups ordered by matched delivery input order,
each generation's handler chain completing before the next begins. Sibling
static items keep their static positions; terminal outcome bodies remain
activationless and route after all activation instances because deliveries
precede the terminal outcome in the closed batch record.

The loud-fail boundary is exact and narrow: matched activations spanning
more than one distinct lowering arm — one producer or many — have no
derivable ordering because in-place expansion would violate global delivery
row order across arms, and regrouping would invent language ordering. A
terminal arm body statically preceding its producer's matched effect arm
body is underivable for the same reason in reverse. Both emit one
lane-internal class-5 failure row keyed -1 and an empty instance schedule:
no positive dispatch evidence is produced for a topology the language has
not ruled. Unmatched deliveries are a different class — lane-internal
class-4 activation-correlation mismatch rows, also keyed -1 — because they
are input/protocol mismatch evidence, not scheduler refusals; they never
poison an item. Both integer classes are vertical evidence encodings, not
final SPEC diagnostic vocabulary.

The belief would be wrong if a measured vertical shows sibling static work
causally interleaved with deliveries in a way the closed batch evidence can
already represent — in that case ordering ownership belongs in driver
admission evidence, not in evaluator batch ordering, and the loud-fail
boundary should narrow rather than the evaluator growing a scheduler.

Nested control refines the same ordering inside one activation instance:
control bodies are not a second scheduler interleaved with generation
expansion. A bounded iteration evaluates its domain once at the enclosing
instance position, expands the half-open index range in ascending order,
completes each `each` body before the next iteration begins, and runs the
loop `done` body once after the final iteration. The loop payload exists
only inside `each`; enclosing arm payloads remain visible throughout. This
is lexical completion order inside the already-ruled activation scan, never
a reordering of delivery generations.
