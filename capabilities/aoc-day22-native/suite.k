// AoC 2015 Day 22 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day22-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day22 part1 native oracle) {
  "file": "l29_day22_part1_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day22-native", "byte-stream", "spell-checksum", "turn-machine", "branchless", "print-int", "end-to-end"]
}
