// AoC 2015 Day 7 native lane suite. Current status: red-first blocker evidence;
// direct oracle compilation reaches contract derivation but does not execute.
std/compiler:paths {
    koru: {{ ENTRY }}/../../../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day7 both parts native oracle) {
  "file": "l18_day7_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day7-native", "gate-circuit-stream", "wire-interning", "bitwise-eval", "bounded-fixpoint", "blocked-contract-23"]
}
