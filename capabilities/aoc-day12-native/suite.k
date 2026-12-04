// AoC 2015 Day 12 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day12-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day12 part1 native oracle) {
  "file": "l27_day12_part1_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day12-native", "byte-stream", "integer-scan", "line-framing", "print-int", "end-to-end"]
}

koru/regressions:case(aoc2015 day12 part2 native oracle) {
  "file": "l28_day12_part2_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day12-native", "byte-stream", "structural-json", "object-red-exclusion", "store-stack", "print-int", "end-to-end"]
}
