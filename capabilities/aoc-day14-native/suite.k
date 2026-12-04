// AoC 2015 Day 14 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day14-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day14 both parts native oracle) {
  "file": "l20_day14_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day14-native", "tagged-int-stream", "capture-state", "store-scan", "closed-form-distance", "points-simulation", "print-int", "end-to-end"]
}
