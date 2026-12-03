---
type: belief
id: frag-arithmetic-is-host-parity-loud-never-degraded
provenance: division/modulo arithmetic lane, 2026-12-04
ts: 2026-12-04
tags: [aburo, evaluator, arithmetic, division, remainder, failure-evidence]
---

Arithmetic over the i64 evidence plane is host-parity semantics with loud
failure, never a degraded arithmetic. Every operator evaluates behind
guards so the machine operation only ever executes on inputs where its
result is exact; every input shape where no exact result exists is a
machine-readable failure row at the evaluating instance — overflow class
7, zero divisor class 8 — with no result denotation, no partial write,
and no silent continuation of the owning item.

The semantic choices are the hardware's choices, because the evidence
plane is compiled against the hardware and any other choice is a silent
disagreement with the host: division truncates toward zero
(`@divTrunc`: `(0 - 13) / 4` is `-3`, never floored `-4`); remainder
carries the dividend's sign (`@rem`, the C-parity choice: `(0 - 13) % 4`
is `-1`, never divisor-signed `3`). The two choices are one choice —
`a == (a / b) * b + a % b` holds for every nonzero divisor exactly
because both operators truncate the same way; mixing truncating division
with floored remainder would break the identity arithmetic users
reason with. The corner cases are pinned rather than inherited: `MIN /
-1` is overflow (class 7), `MIN % -1` is exactly 0 — no failure — and
both corners are answered before the host operation executes, because the
safety-checked backend would trap on them and a trap is not evidence.

A zero divisor is one failure fact in either operator. Class 8 means
"zero divisor in `/` or `%`" rather than multiplying a parallel class per
operator, because the failure rows record what happened — nothing — and
the failing operator is recoverable through the static node join into
lowering's expression rows.

Measured 2026-12-04 end-to-end in
`capabilities/aoc-day1-native/l03_division_modulo_oracle.k`: real Aburo
source text through parse, lowering, driver, membrane, and evaluation —
the bit-extraction shapes 2026 Day 3 needs (`13 / 4 == 3`, `13 % 4 ==
1`), multiplicative-stratum precedence joint with `*` above `+`/`-`,
left-associativity inside the stratum, both sign pins, and both
zero-divisor failure pins. Before the lane the same programs measured
class-2 unresolved evidence at evaluation — the grammar admitted nothing
after the first operand, so the write path never resolved.

This belief would be wrong if Lars rules a value model with flooring or
Euclidean division semantics — in which case `/` and `%` either change
meaning together or the language admits both families under distinct
spellings, but never silently — or if a future wrapping/unchecked
evidence plane is ruled for performance, which would have to be a ruled
semantic fork rather than an implementation detail.
