---
type: belief
id: frag-stream-failure-evidence-is-terminal-not-readiness
provenance: overflow-loud stream accumulation blocker, 2026-12-03
ts: 2026-12-03
tags: [aburo, streaming, evaluator, failure-evidence, compaction]
---

A streaming evaluator row is not failure evidence merely because it appears in
one scan. Mid-stream scans see causal prefixes: downstream rows can be
unresolved only because upstream receipts have not yet been fed back, and
terminal static rows can be unresolved only because the producer terminal
receipt does not exist yet. Those readiness artifacts are transient scan
states. Treating them as accumulated evidence poisons the stream-control
failure count, inhibits generation compaction in a healthy stream, and turns
the live-instance boundary into a false overflow shape.

The stream accumulator must therefore classify evidence by regeneration
meaning, not merely copy every nonzero evaluator row. Generation-keyed write
failures are terminal evidence for the activation that produced them and must
survive across windows; stream-protocol correlation and ordering failures are
likewise evidence of the admitted window. Positive-node invocation-shape scan
rows are not mid-stream terminal evidence: if they remain after the producer
terminal receipt exists, the terminal drain re-evaluates the final state and
surfaces them there. Filtering readiness artifacts is not weakening failure
surfacing; it is what prevents repetition of a transient scan from destroying
the evidence shape of real terminal failures.

This belief would be wrong if mid-stream positive-node scan failures could not
be reproduced or refined by the terminal drain, or if generation compaction
were ruled irrelevant once any transient scan row appears. The open pressure
is activation identity in accumulated rows: node+class is enough for the
current write-terminal classes only because those rows are generation-keyed
write-scheduler evidence and mid-stream dedupe is deliberately not collapsing
distinct generations. A broader failure vocabulary may require carrying
activation identity in the accumulated evidence table rather than widening
the pair key again.
