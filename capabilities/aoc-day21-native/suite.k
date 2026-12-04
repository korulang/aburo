// AoC 2015 Day 21 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day21-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day21 both parts native oracle) {
  "file": "l24_day21_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day21-native", "decimal-triple-input", "equipment-enumeration", "closed-form-battle", "min-max-scan", "print-int", "end-to-end"]
}
