// AoC 2015 Day 6 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day6-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day6 both parts compressed native oracle) {
  "file": "l30_day6_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day6-native", "integer-stream", "single-store", "coordinate-compression", "boundary-bitset", "compressed-grid", "print-int", "end-to-end"]
}
