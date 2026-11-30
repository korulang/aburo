---
challenge: capability-map
kind: generator
status: standing
yields: one new or sharpened Aburo implementation capability family in the capability map
catalog: ../capabilities/map
family: koru-capability-chain
stage: 10
created: 2026-11-30
---

*Walker context: this generator exists because Aburo is a forcing function for the Koru standard library. Before gap-hunting can be meaningful, the project needs a dependency cartography that names the semantic capabilities the language actually requires. Replay it whenever the spec grows enough to imply a capability family the map does not yet name.*

---

## The brief (sealed — you are the contestant)

You ARE the contestant. Do not ask which direction to pick. Pick one, name it, ship it.

Read `SPEC.md` and the existing catalog at `capabilities/map/`. Produce **one new or sharply refined capability family** required to implement Aburo, written as one artifact in `capabilities/map/`.

A capability family is semantic, not a library guess. “Dynamic values and environments” is a capability family; “use `std/data`” is not. “Parsing” is too broad; “recoverable item parsing” is sharper.

Your artifact must follow `capabilities/map/README.md` and include:

- the capability name;
- why Aburo requires it, grounded in explicit `SPEC.md` sections or conformance cases;
- candidate Koru surfaces worth probing, without treating them as answers;
- unknowns that must be measured;
- probe questions the downstream stdlib-gap challenge can consume.

Hard done-gates:

1. It is not already represented in the catalog, or it visibly sharpens an existing entry rather than duplicating it.
2. Every requirement claim cites `SPEC.md` by section or conformance id.
3. It does not invent syntax or implementation.
4. It does not claim a Koru library capability as present; that verdict belongs downstream.
5. The file is self-contained and useful to a blind downstream contestant.

Variance across replays is the measure of success. Do not pick the most obvious capability if the catalog already covers it; find the missing pressure.
