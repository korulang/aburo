---
artifact: aoc2026-day03-native-input-shape
status: measured-lane-note
created: 2026-12-03
---

# Day 3 native input shape

Chosen membrane shape: one integer effect stream. Width is delivered once as its negative; each row bitmap is delivered as a nonnegative integer.
Bit `c` of the bitmap is exactly the positional representation of `#` at
column `c`.

Assessment: separate `width` and `row` effect branches are the cleaner ideal
membrane, but the current Aburo evaluator explicitly loud-fails activations
spanning distinct effect arms as unsupported ordering topology. Per-cell
values would avoid power-of-two bit extraction, but they need the same width
framing and turn every row into width separate admissions; that exercises
transport volume rather than the bitmap square-counting pressure this lane is
meant to measure. The negative-width stream is therefore the most honest shape the
mainline membrane currently executes: representation/framing cross as plain
ints, while width use, power doubling, row storage, flat iteration, bounds,
bit extraction, corner conjunction, and counting remain Aburo program logic.

Limit: width at most 62 because a row bitmap and its tag must fit one signed
plain-int. The lane's store/cell evidence is fixed-width and the public-vector
oracle is not a full-input scalability claim.
