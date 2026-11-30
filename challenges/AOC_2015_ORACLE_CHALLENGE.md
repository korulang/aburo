---
challenge: aoc-2015-oracle
kind: generator
status: standing
yields: one AoC 2015 oracle extraction ready to drive an Aburo vertical
catalog: ../capabilities/aoc-2015-oracle
family: aoc-aburo
created: 2026-11-30
---

*Walker context: Koru already carries real AoC 2015 solutions in `tests/regression/810_AOC_2015/`. This generator extracts their external truth — input shape, expected output, and minimum behavioral requirements — so Aburo does not design its runtime from imagination.*

---

## The brief (sealed — you are the contestant)

You ARE the contestant. Read the existing catalog, then choose one AoC 2015 day/part or smallest meaningful slice not already extracted. Ground every claim in the real Koru regression directory: `input.k`, `input.txt`, `expected.txt`, markers, and comments.

Produce exactly one artifact in `capabilities/aoc-2015-oracle/` containing:

- puzzle identity and workload shape;
- exact oracle data needed to test independently of the Koru implementation;
- what the existing Koru solution actually uses, with file references;
- the minimum honest Aburo vertical implied by it;
- what may be bridge capability versus what must remain puzzle logic;
- smallest tracer sequence required before attempting the full oracle;
- whether the workload is suitable now, test-maxable, or blocked by a named seam.

Hard done-gates:

1. Do not copy puzzle logic into a proposed bridge verb.
2. Do not invent Aburo syntax.
3. Do not implement the port.
4. Do not blur orchestrating Koru logic with Aburo natively solving the puzzle.
5. Prefer Day 1 slices first unless the catalog already covers them.

Variance means broad workload coverage over time: character iteration, line scanning, arithmetic reduction, search, grids, string rewriting, parsing, and register machines.
