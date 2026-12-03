---
type: belief
id: frag-pos-fit-is-presence-not-truth
provenance: evaluator state-arithmetic lane, 2026-11 — measured while implementing mutable-state core
ts: 2026-11-30
tags: [aburo, substrate, koru]
---


pos-fit answers row-presence (m >= 0), never truth-of-nonzero. Using it for
failure-zero arithmetic silently annuls every downstream effect: a.fail == 0
and seedfail == 0 both fit, so writefit collapsed to zero everywhere and seeds
never fired — no error, just absent evidence. Failure-zero fits must be
explicit `if(m != 0) 1 else 0` constructions. The failure mode of confusing
presence with truth is total silent suppression, which is why it cost a
multi-probe bisection in the evaluator state lane (2026-11).
