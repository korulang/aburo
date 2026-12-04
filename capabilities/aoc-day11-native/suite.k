// AoC 2015 Day 11 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day11-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day11 both parts native oracle) {
  "file": "l21_day11_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day11-native", "digit-dp", "successor-constraint", "password-byte-stream", "capture-state", "digit-store", "print-int", "end-to-end"]
}
