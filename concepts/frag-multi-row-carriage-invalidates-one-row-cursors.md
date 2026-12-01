---
type: belief
id: frag-multi-row-carriage-invalidates-one-row-cursors
provenance: multi-argument lowering/evaluator red oracle lane, 2026-12-02
ts: 2026-12-02
tags: [aburo, lowering, evaluator, execution-input, ownership, architecture]
---

A moving-cursor join over scan-ordered flat rows is valid only while each
owner key carries at most one row. The moment a projection widens to multiple
rows per owner — multi-argument invocations being the measured case — the
cursor becomes silently wrong in two directions at once: rows past the first
of one owner are never consumed, and every later owner's rows are stranded
behind them because the cursor never advances past the unconsumed rows.
There is no partial-correctness reading: the join shape itself is invalid,
not merely incomplete.

Measured 2026-12-02 against the now-implemented multi-argument parse surface:
lowering's one-row-per-invocation cursor drops the second argument of
`consume(a: p, b: p)` entirely (argcount stays 1) and misaligns every
downstream invocation in a chain, because the stranded row's owner never
matches the next node. The evaluator inherits the same shape. The fix
pressure is ownership-aware carriage — consume every row whose owner key is
the current node, in ordinal order — never a wider single-row assumption.

The generalizable ruling: when a seam projection's multiplicity per owner
key widens, every downstream join over that projection must be re-examined
before any other work, and the re-examination is behavioral, not textual.
A cursor that still compiles and still passes single-row probes is exactly
the dangerous case, because the conformance slice that greened it cannot see
the rows it drops. Widening the surface without re-pinning the carriage is
how silent evidence loss ships behind a green board.

Open pressure: the same ownership-widening question applies to any future
projection that attaches multiple rows to one owner — deep-access segments
already crossed this once and were normalized with explicit owner rekeying;
argument rows are the second instance. A third instance should be read as a
pattern requiring a shared carriage discipline, not three independent fixes.
