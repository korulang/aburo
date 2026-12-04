---
type: belief
id: frag-closechain-insert-carries-provenance
provenance: aoc2015 day10 native vertical, 2026-12-08
ts: 2026-12-08
tags: [aburo, parse-api, insert, closechain, provenance, store]
---

A close-chained insertion block (`} |> insert(root) {`) is the same insertion
introduction as a line-initial or arm-bodied insertion, not a lesser write
shape. If the parser counts the block in insertion evidence, it must carry the
same owning item and exact root-name span with that row. Counting the row while
leaving provenance zeroed makes later root resolution depend on memory that was
never evidence; legitimate chained insertions then either target the wrong
state root or fail through an unrelated downstream contract.

This is a provenance-carriage ruling, not a statement that chained insertion is
merely convenient. The closechain grammar already admits the shape, so the
lowering boundary may not treat it as half an insertion. Either refuse the
shape explicitly or carry it fully. The measured Day 10 vertical uses two
adjacent insertion blocks to append count then digit; its green end-to-end run
is evidence for full carriage. The belief would be wrong only if close-chained
insertions were deliberately ruled second-class syntax, in which case the
grammar and diagnostics must say so at the same seam rather than accepting and
misresolving them.
