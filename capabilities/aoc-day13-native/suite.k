// AoC 2015 Day 13 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day13-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day13 both parts native oracle) {
  "file": "l24_day13_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day13-native", "directed-happiness-input", "dense-packed-pair-store", "factoradic-permutation", "circular-adjacency", "max-scan", "print-int", "end-to-end"]
}
