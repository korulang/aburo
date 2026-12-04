// AoC 2015 Day 24 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day24-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day24 both parts native oracle) {
  "file": "l26_day24_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day24-native", "integer-stream", "store-direct-index", "bitmask-enumeration", "subset-sum", "quantum-entanglement", "minimum-cardinality", "minimum-product", "print-int", "end-to-end"]
}
