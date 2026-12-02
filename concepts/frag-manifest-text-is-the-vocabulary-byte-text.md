---
type: belief
id: frag-manifest-text-is-the-vocabulary-byte-text
provenance: vocabulary-derivation lane, 2026-12-03
ts: 2026-12-03
tags: [aburo, driver, vocabulary, scope-manifest, derivation, architecture]
---

Evaluator vocabulary rows — capability count, capability name spans, field
bases, counts, and name spans — are driver-derived from the served scope
manifest, never probe-fed and never evaluator-owned. The evaluator keeps its
explicit-row contract; derivation lives entirely upstream in the driver.

The key narrowing: no runtime byte concatenation exists anywhere in the lane.
The manifest text itself is the flat byte text every span indexes, because
every capability and argument spelling already appears in it exactly as the
served encoding emitted it. A span row is located by exact-spelling scan —
the full literal "name":"<spelling>" with its closing quote — and the match
IS the verification. String values cannot false-key because every quote byte
inside them is escaped in the served encoding; longer names cannot
false-match because the closing quote is part of the verified literal.

Position is never identity in either direction. Rows are not selected by
manifest order, and the selected occurrence position carries no meaning
either: the evaluator only ever compares spelling bytes, so any
exactly-verified occurrence is a sound witness for that spelling. This is
what makes the scan honest rather than positional inference — inference
guesses identity from position; here identity comes from the parse tree and
the scan only verifies that exact bytes exist at the cited span. A scan that
cannot verify refuses loudly before evaluation; capacity overflow and
malformed evidence are refusals, never repairs.

Open pressure: the scan depends on the served encoding escaping quote bytes
inside string values, which is a substrate emission contract, not an Aburo
invariant. If the manifest encoding ever emits raw quotes inside strings or
renames the "name" key, derivation must refuse rather than adapt — the
failure would surface as class 26 against real verticals. Whether a future
substrate should serve span evidence directly (retiring the scan the way
typed parse evidence would retire lowering's byte comparisons) is unresolved;
the belief is about where derivation ownership lives and what counts as
verification, not about scanning being the permanent mechanism.
