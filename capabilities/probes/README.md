# Capability probe catalog

Artifacts here measure Koru standard-library surfaces against entries in `../capabilities/map`. One file per capability/surface probe. A probe is evidence, not aspiration: cite real source and tests, and mark behavior `unmeasured` unless it was compiled or run in the probing session.

Required artifact shape:

```markdown
---
capability: dynamic-values
surface: std/data
verdict: present | partial | missing | unmeasured
source: stdlib-gap challenge
created: YYYY-MM-DD
---

# <Capability> — <surface>

## Verdict
## Evidence
## Measured behavior
## Gap
## Follow-up probe
```
