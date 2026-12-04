// AoC 2015 Day 4 native lane suite — MD5 single-block compression vertical.
// Run from this directory:
//
//   cd capabilities/aoc-day4-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc2015 day4 md5 single block compression oracle) {
  "file": "l27_md5_compression_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc2015-day4-native", "md5", "compression", "u32-wrapping", "t-table-packing", "branchless-selection", "store-scan", "print-int"]
}
