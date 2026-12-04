// AoC 2015 Day 19 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day19-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day19 both parts native oracle) {
  "file": "l29_day19_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day19-native", "byte-stream", "replacement-rules", "packed-base128", "distinct-molecules", "bounded-reverse-reduction", "print-int", "end-to-end"]
}
