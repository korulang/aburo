// AoC 2015 Day 5 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day5-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day5 both parts native oracle) {
  "file": "l17_day5_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day5-native", "line-byte-stream", "capture-state", "pair-store", "upsert-watermark", "print-int", "end-to-end"]
}
