---
type: belief
id: frag-host-output-is-harness-scored-evidence
provenance: aoc-day1-native lane L01 print-int output oracle, 2026-12-03
ts: 2026-12-03
tags: [aburo, oracle, host-output, effects, evidence, harness]
---

# Host output is harness-scored evidence

An outward host effect — bytes a host capability writes to fd 1 — never
crosses the membrane as in-band evidence, and no in-band record can testify
for it: a receipt proves the invocation returned, never that the bytes
became host-visible. The honest observer of an outward effect is the
regression harness itself, which already captures the produced program's
stdout and stderr and substring-scores `//~ expect:` pins against it. The
host-visible output IS the oracle evidence; the harness capture is the
capture/verification harness for outward effects, not a missing mechanism
waiting to be built.

What the harness pin can and cannot carry, measured in lane L01:

- **Presence** is harness-pinnable: `expect: <bytes>` scores the externally
  observable stream. The pin is only as strong as the oracle's silence — no
  other line the oracle itself emits may contain the pinned bytes, or the
  pin is satisfied by noise.
- **Exactly-once is not harness-pinnable** (substring presence ignores
  count). It is pinned by the composition of two machine-checked facts: the
  driver's invocation-count evidence (exactly one invocation) and the
  fixture's shape (exactly one write per invocation). A third fact closes
  it structurally: the oracle program must run the driver exactly once,
  because repeating the probe chain — which receipt-only oracles do freely —
  would itself multiply the effect under measurement. Outward-effect
  oracles are single-run oracles.
- **Ordering is not harness-pinnable** (capture concatenates streams). It
  is observable by construction when both the capability write and the
  oracle verdict lines are unbuffered fd-1 writes from one single-threaded
  program: effect inside the driver run, verdict after it returns. The
  claim is the structural one and is directly inspectable in the raw
  stream; no stronger machine pin exists in the harness vocabulary, and
  inventing one is harness work, not oracle work.

The consequence for oracle authoring: outward-effect oracles are weaker
composites than receipt oracles by nature, and the honest move is to say so
in the header — which fact is machine-pinned, which is structural — never
to backfill the gap with a store/capture of the output inside the program
under test. Capturing the effect in-band to "verify" it replaces the
outward effect with a recording of it and pins the recording, not the
effect.
