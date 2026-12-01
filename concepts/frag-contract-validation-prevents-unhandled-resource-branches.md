---
type: belief
id: frag-contract-validation-prevents-unhandled-resource-branches
provenance: complete-program branch validation ruling, 2026-12-01
ts: 2026-12-01
tags: [aburo, validation, outcome-branches, resources, custody]
---

A complete Aburo program must not start if its shape can produce an unhandled resource-carrying outcome. The strict parser cannot own this rule because parsing is vocabulary-blind; contract-aware shape/reference validation owns it after lowering and before first dispatch. This keeps parse evidence syntactic while making resource custody a pre-execution invariant rather than a runtime surprise.

The belief deliberately does not yet widen into total branch-coverage doctrine. Payloadless branches, plain-value branches, explicit discard, and predictive partial coverage still need their own algebra. The ruled core is custody: a resource produced by an unpredicted outcome is not an acceptable supported program behavior in complete-program mode. Defensive bridge recording still matters for contract/version skew or defective capabilities, but it is invariant-violation evidence, never a legal execution path.

This belief would be wrong if requiring pre-dispatch contract validation makes honest partial composition impossible. The answer then is not to weaken complete-program custody validation, but to separate complete and partial/session validation profiles explicitly.
