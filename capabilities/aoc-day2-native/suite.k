// AoC 2026 Day 2 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day2-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc day2 end-to-end native oracle) {
  "file": "l15_day2_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc-day2-native", "l15", "file-bytes", "modular-steps", "print-int", "end-to-end"]
}
