// AoC 2015 Day 16 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day16-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day16 both parts native oracle) {
  "file": "l21_day16_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day16-native", "tagged-int-stream", "capture-state", "interned-compounds", "exact-match", "ranged-match", "print-int", "end-to-end"]
}
