// AoC 2015 Day 20 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day20-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day20 both parts native oracle) {
  "file": "l22_day20_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day20-native", "decimal-input", "capture-state", "divisor-sum", "trial-division", "lazy-elves", "print-int", "end-to-end"]
}
