---
type: belief
id: frag-midstream-observability-requires-generation-dispatch
provenance: execution-trace lane midstream print probe, 2026-12-03
ts: 2026-12-03
tags: [aburo, trace, observability, activation, host-output, evidence]
---

Mid-stream observability is not merely host-capability legality. A capability
invocation chained inside a streamed generation must be scheduled as a
generation-keyed dispatch inside admission drain before its host effect can
exist. Terminal host output through the membrane is already green, so stdout
transport is not the missing seam.

Mutation evidence is the stronger observability surface because the evaluator
already emits generation-keyed write rows. Driver retention is a separate seam:
unless those rows are appended across admission windows before compaction and
carried out of the driver, post-pass rendering can inspect only one evaluator
window or a recomputation, never the execution's retained testimony. Trace
renderers must print interpolated evidence rows; fixture-shaped strings or
recomputed state are not execution trace evidence.
