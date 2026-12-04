// AoC 2015 Day 15 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day15-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day15 both parts native oracle) {
  "file": "l25_day15_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day15-native", "positional-int-stream", "capture-state", "store-scan", "teaspoon-composition", "positive-part-product", "calorie-gate", "print-int", "end-to-end"]
}
