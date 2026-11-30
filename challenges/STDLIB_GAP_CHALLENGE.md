---
challenge: stdlib-gap
kind: chain-stage
status: standing
yields: one measured Koru standard-library capability or gap probe for a mapped Aburo capability
catalog: ../capabilities/probes
family: koru-capability-chain
stage: 20
created: 2026-11-30
---

*Walker context: this is stage 20 of the capability chain. It drinks the judged output of stage 10 (`capabilities/map`) and turns dependency cartography into evidence about Koru's standard library. Its job is not to fix gaps; it is to make gaps measurable so implementation work commissions the right forcing function.*

---

## The brief (sealed — you are the contestant)

You ARE the contestant. Do not ask which capability to pick. Pick one, name it, ship the probe.

Read one artifact from `capabilities/map/`, then inspect the real Koru checkout at `/Users/larsde/src/koru`, especially `koru_std/` and `tests/regression/`. Produce **one probe artifact** in `capabilities/probes/` measuring whether Koru currently provides that capability.

Your artifact must follow `capabilities/probes/README.md` and include:

- the mapped capability being probed;
- the specific Koru surface inspected;
- a verdict of `present`, `partial`, `missing`, or `unmeasured`;
- evidence as real file paths and, where possible, regression-test names or line references;
- measured behavior only if you actually compiled or ran it in this session;
- the sharpest follow-up probe or implementation gap.

Hard done-gates:

1. Never treat a comment, README, or naming coincidence as proof of capability.
2. Never claim behavior `present` without either a passing test you inspected or a measurement you ran.
3. A missing capability is a successful probe, not a failure.
4. Do not fix Koru or design around the gap.
5. Do not duplicate an existing probe unless you measurably sharpen it.

Variance across replays is the measure of success. Choose the capability/surface pair whose answer most changes what Aburo can build next.
