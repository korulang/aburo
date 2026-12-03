// AoC 2015 Day 2 native lane suite. Run from this directory:
//
//   cd capabilities/aoc2015-day2-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day2 both parts native oracle) {
  "file": "aoc2015_day2_both_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day2-native", "dimension-stream", "capture-only", "switch-guards", "print-int", "end-to-end"]
}
