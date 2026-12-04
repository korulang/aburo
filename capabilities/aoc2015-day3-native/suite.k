// AoC 2015 Day 3 native lane suite. Run from this directory:
//
//   cd capabilities/aoc2015-day3-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day3 both parts native oracle) {
  "file": "aoc2015_day3_both_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day3-native", "byte-stream", "visited-store", "upsert-watermark", "alternating-actors", "print-int", "end-to-end"]
}
