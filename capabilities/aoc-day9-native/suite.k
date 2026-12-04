// AoC 2015 Day 9 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day9-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day9 both parts native oracle) {
  "file": "l24_day9_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day9-native", "integer-stream", "store-key-scan", "factoradic-permutation", "traveling-salesman", "minimum-maximum", "print-int", "end-to-end"]
}
