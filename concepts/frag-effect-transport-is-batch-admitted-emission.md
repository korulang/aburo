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
