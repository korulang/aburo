// AoC 2015 Day 10 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day10-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day10 both parts native oracle) {
  "file": "l19_day10_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day10-native", "line-digit-stream", "capture-state", "store-append-tape", "run-length-encoding", "print-int", "end-to-end"]
}
