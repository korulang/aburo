// AoC 2015 Day 17 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day17-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day17 both parts native oracle) {
  "file": "l22_day17_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day17-native", "integer-stream", "store-direct-index", "bitmask-enumeration", "subset-sum", "minimum-cardinality", "print-int", "end-to-end"]
}
