// AoC 2026 Day 3 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day3-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc day3 end-to-end native oracle) {
  "file": "l16_day3_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc-day3-native", "l16", "grid-bitmap", "foggy-forest", "print-int", "end-to-end"]
}

koru/regressions:case(count in index semantics pin) {
  "file": "count_in_index_pin.k",
  "category": ["execution", "evaluator", "pin"],
  "tags": ["aoc-day3-native", "count-in-index", "red-first-pin"]
}
