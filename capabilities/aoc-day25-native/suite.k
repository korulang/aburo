// AoC 2015 Day 25 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day25-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day25 single-part native oracle) {
  "file": "l23_day25_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day25-native", "decimal-pair-input", "capture-state", "diagonal-index", "multiply-mod", "print-int", "end-to-end"]
}
