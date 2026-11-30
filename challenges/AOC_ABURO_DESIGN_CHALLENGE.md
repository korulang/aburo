---
challenge: aoc-aburo-design
kind: generator
status: standing
yields: one Aburo capability or design-pressure artifact derived from a real Koru Advent of Code regression solution
catalog: ../capabilities/aoc-designs
family: aoc-aburo
created: 2026-11-30
---

*Walker context: Koru already carries Advent of Code 2015 in its regression suite under `/Users/larsde/src/koru/tests/regression/810_AOC_2015/`. Those solutions are real external workloads already expressed in Koru. This generator turns them into design pressure for Aburo: what would it honestly take to orchestrate them, and eventually to implement their logic natively?*

---

## The brief (sealed — you are the contestant)

You ARE the contestant. Do not ask which puzzle to pick. Pick one, name it, ship the artifact.

Choose one AoC 2015 day/part — or one sharply related cluster — from `/Users/larsde/src/koru/tests/regression/810_AOC_2015/`. Read the real `input.k` solution, its `input.txt` shape where useful, and its expected-output/test shape. Then create exactly one artifact in `capabilities/aoc-designs/` following `capabilities/aoc-designs/README.md`.

Your artifact must include:

- a compact description of the puzzle workload;
- the Koru mechanisms the existing solution actually uses, grounded in file references;
- an honest orchestration decomposition: which bridge verbs could implement or expose the workload while Aburo merely composes them;
- the native Aburo pressure: what would be required for Aburo itself to implement the puzzle logic;
- the minimum bridge-verb surface for an early orchestration proof;
- gaps and open questions, especially where the spec is silent.

Hard done-gates:

1. Clearly separate **Aburo orchestrating Koru logic** from **Aburo natively implementing the logic**. Never blur them.
2. Cite real Koru regression files. Do not infer mechanisms from puzzle names or comments alone.
3. Do not invent Aburo syntax. Where a shape is missing, name the pressure rather than writing fake syntax.
4. Do not claim a stdlib capability exists merely because a similarly named module exists.
5. Prefer the artifact that most changes the first implementation order, not the most interesting puzzle.

Variance across replays is the measure of success. Different replays should cover different puzzle families: file/token scanning, arithmetic accumulation, string rewriting, grid simulation, JSON/tree walking, search, parsing, and register machines.
