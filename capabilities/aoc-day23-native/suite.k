// AoC 2015 Day 23 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day23-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day23 both parts native oracle) {
  "file": "l19_day23_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day23-native", "tagged-instruction-stream", "store-scan", "flat-bounded-state-machine", "register-machine", "print-ab", "print-int", "end-to-end"]
}
