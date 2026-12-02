// AoC Day 1 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day1-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test
//
// L01 print-int-output: first outward-effect oracle. The host-visible
// decimal line is scored by the harness capture itself; completion,
// exactly-once invocation, echo roundtrip, and failure absence are pinned
// in-band through the real driver.

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(print int output oracle) {
  "file": "print_int_oracle.k",
  "category": ["execution", "driver", "host-output"],
  "tags": ["aoc-day1-native", "l01", "print-int", "host-visible-output", "outward-effect", "oracle"]
}
