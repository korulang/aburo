---
challenge: implementation-hardening
kind: generator
status: standing
yields: one implementation-hardening artifact for the Aburo parser/evaluator nucleus
catalog: ../capabilities/hardening
family: aburo-runtime
stage: 15
created: 2026-11-30
---

*Walker context: the spec is intentionally frozen after the bridge/custody/runtime rulings. This generator turns the spec into implementation pressure before bridge plumbing begins. Its question is not “what library seems nice?” but “what exactly must the parser/evaluator prove before Aburo first has to touch the Koru resource bridge?” Koru-libs is adjacent pressure: its Koru-based regression surface can expose toolchain friction while Aburo is built. Kopium is explicitly out of scope until December 25.*

---

## The brief (sealed — you are the contestant)

You ARE the contestant. Do not ask which seam to pick. Pick one, name it, ship it.

Read `SPEC.md`, `SCENE.md`, and the existing catalogs under `capabilities/`. Then inspect the real Koru checkout at `/Users/larsde/src/koru` and the adjacent `/Users/larsde/src/koru-libs` repository. Produce exactly **one** artifact in `capabilities/hardening/` following `capabilities/hardening/README.md`.

Pick one implementation-hardening seam required for the first Aburo runtime nucleus. Examples of seams include, but are not limited to:

- recoverable item parsing;
- lexical/item boundary diagnostics;
- dynamic value representation;
- explicit binding environments;
- direct invocation evaluation;
- outcome/effect arm ownership;
- structured control evaluation;
- capture/store/grid state machinery;
- runtime custody tracking before dispatch;
- conformance harness architecture.

Your artifact must include:

- the seam and why it is load-bearing, citing `SPEC.md` sections or conformance IDs;
- the smallest honest vertical slice that would prove it;
- the exact point at which the seam first requires resource-bridge interaction, if it does;
- what can be implemented and tested **before** any bridge dispatch exists;
- candidate Koru surfaces worth probing, with real file/test references;
- how `/Users/larsde/src/koru-libs` regression/package surfaces could exercise the same toolchain pressure;
- the sharpest implementation risk or unknown.

Hard done-gates:

1. Do not use Kopium as evidence or architecture; it is explicitly parked until December 25.
2. Clearly separate pure evaluator/runtime work from bridge-dependent work.
3. Never claim a Koru or koru-libs capability is present without inspecting a real test or running it.
4. Do not implement code or invent syntax.
5. Do not duplicate an existing capability-map/probe artifact unless you visibly sharpen it into implementation order.
6. Prefer the seam that most changes what can be built first.

Variance across replays is the measure of success. Different replays should attack different seams and disagree about the first bridge boundary where the spec permits disagreement.
