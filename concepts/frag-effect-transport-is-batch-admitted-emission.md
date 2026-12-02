---
type: belief
id: frag-effect-transport-is-batch-admitted-emission
provenance: effect-transport red lane, 2026-12-02
ts: 2026-12-02
tags: [aburo, membrane, driver, effects, transport, architecture]
---

Membrane effect transport for the bounded single-producer vertical is
synchronous in-invocation emission with bounded closed-batch admission —
never pull/step. Pull/step is not the smaller protocol: it requires
producer frame suspension (no such substrate exists in the synchronous
ordinal dispatch plane) and a custodied stream handle living across
invocations (the custody/bridge-reference plane), two substrates that must
not be invented to serve the first integer delivery. Koru's own effect
semantics is synchronous in-order delivery with handlers completing before
production continues; nothing in the measured language iterates a producer
stepwise from outside.

Because emissions are enclosed in the producing invocation's evidence
envelope and ordinals are membrane-minted dense in emission order, the
load-bearing malformed-transport cases are impossible by construction:
orphan deliveries cannot be expressed without a producing invocation, and
out-of-order or duplicate ordinals cannot be represented by honest
minting. The driver still validates at admission as seam defense —
loud-refusing rather than repairing — because the evaluator trusts
delivery rows blindly and must never receive repaired input. This is the
same discipline as invoke-ordinal's panics: no failure vocabulary invented,
no fallback representation.

The open consequence, to be faced rather than hidden: batch admission runs
handler chains after the producer terminates, not interleaved between
deliveries. Yield-only effect branches make that unobservable inside the
ruled vertical, but unbounded producers, live cancellation, and
interleaving require a reentrant/incremental admission fork that is
deliberately unpinned. Any lane needing those must surface the fork
explicitly instead of stretching the batch shape until it lies.

The first vertical makes one narrow identity ruling rather than pretending
the contract seam exists: the substrate's capability-local dense effect
ordinal is the contract identity carried in evaluator `armeffects` rows.
That is not evidence for a general abstract-effect mapping. A single-effect
vertical cannot discriminate identity remapping, so the ruling is a scoped
contract simplification only; when the contract-validation lane lands, it
owns any real mapping and this simplification must be re-measured rather
than silently preserved.

Admission validation is seam defense, not normalization. The driver refuses
malformed ordinal evidence, duplicate ordinals, uncorrelated envelope
evidence, and delivery-capacity exhaustion into lane-internal driver failure
classes before evaluation. It never repairs, reorders, synthesizes, or drops
rows to make a batch admissible.

Measured extension from the file-lines host spike, same day: a resource-backed
producer does not change the protocol shape. A target-native host capability
can read a cwd-relative file line by line and emit plain-int deliveries through
the same invocation-local batch, but those deliveries still become visible to
handlers only after the producer terminates. A malformed line after a valid
line therefore leaves the valid prefix in the batch beside a terminal failure
outcome; failure does not retroactively erase deliveries. Capacity overflow is
a substrate invariant panic inside emission recording before admission, never
truncation. The producer's spelling carries no capacity parameter: scaling or
windowing batch, receipt, and schedule evidence belongs to transport, not to
every resource producer.
