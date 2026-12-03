---
type: belief
id: frag-pipe-thread-election-beats-defaults
provenance: evaluator state-arithmetic lane, 2026-11 — measured while implementing mutable-state core
ts: 2026-11-30
tags: [aburo, substrate, koru]
---


Defaulted parameters do not rescue call sites whose piped thread value must
elect a target among several unfilled same-type parameters: the election runs
against unfilled parameters including defaulted ones, and multiple candidates
of the thread's type is hard error KORU093, not a default fill. Extending a
pub tor with new same-type array input rows therefore breaks every existing
call site that pipes a value of that type into it, defaults or not. The honest
seam is explicit migration: pass the new rows by name at every call site.
Measured 2026-11 in the aburo evaluator state lane: 39 oracle call sites
needed explicit empty rows despite every new parameter carrying a default.
