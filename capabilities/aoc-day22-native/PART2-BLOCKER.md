# AoC 2015 Day 22 part 2 — measured capacity blocker (this lane)

Reference contract (koru/tests/regression/810_AOC_2015/810_222_day22_part2):
input.txt is the REAL boss — `Hit Points: 55\nDamage: 8` — and actual.txt
pins a single integer answer, 1289: the minimum mana spend that wins in
hard mode (player loses 1 hp at the start of each player turn). Unlike
part 1, whose corpus is scripted battle sequences, this pin is not a
simulation oracle: it is the output of a search. The reference input.k
implements uniform-cost search (Dijkstra) over packed game states with a
binary-heap frontier and a lazy-deletion distance map, and its own header
says so.

## Measurement (this session, measure_part2.py — independent Python port
## of the same rules; reproduces the pin 1289 exactly, and 953 in easy mode)

Correct uniform-cost search over the hard-mode game graph consumes:

    pops             3431   frontier extractions to first win
    pushes           4448   frontier insertions
    distinct states  4449   distance-map entries required for correctness
    peak frontier    1019   simultaneous live frontier entries

Each state needs its cost/visited bookkeeping for lazy deletion; even with
the reference's 47-bit single-i64 state packing, the distance map alone is
4449 live i64 cells and the frontier peaks at 1019 more.

## Evaluator surface measured against those numbers (src/evaluator.k on main)

- Total flat cell memory `cells: [1024]i64` shared by every capture, store,
  and intermediate — the distance map alone is 4.3x the entire machine,
  with zero cells left for the frontier, the fight arithmetic, or the
  program state.
- Control bound `valid-itercount` admits at most 1024 iterations per loop
  instance; there is no recursion and no nested per-iteration control.
  3431 pops already exceed one loop's entire budget before any per-pop
  work (heap sift, five successor expansions, each a full battle round of
  arithmetic) is counted.
- Enumeration alternatives are worse, not better: breadth-first spell
  sequences to the winning depth cost 5^d iterations (d >= 10 player
  turns; the cheapest possible win spends 1289 mana across roughly ten
  casts), six or more orders of magnitude over budget.

This is a hard capacity wall, not a shaped-around inconvenience: no exact
algorithm for this pin fits the machine. memory-bounded or approximate
search variants (beam, greedy, iterative deepening without transposition
table) either are inexact — a lie about the minimum — or multiply the
control cost by further orders of magnitude. The honest vertical ends here
until the evaluator grows a plane for large flat memory or a recursion /
deep-control surface; part 2 stays precisely blocked with these numbers.
