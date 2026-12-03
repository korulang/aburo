// AoC 2026 Day 1 native lane suite. Run from this directory:
//
//   cd capabilities/aoc-day1-native
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test
//
// L00 sample-scale transport plus L01 print-int outward-effect oracles.

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(print int output oracle) {
  "file": "print_int_oracle.k",
  "category": ["execution", "driver", "host-output"],
  "tags": ["aoc-day1-native", "l01", "print-int", "host-visible-output", "outward-effect", "oracle"]
}

koru/regressions:case(aoc day1 sample scale transport oracle) {
  "file": "sample_scale_transport_oracle.k",
  "category": ["execution", "driver", "effect-transport", "oracle"],
  "tags": ["aoc-day1-native", "l00", "sample-scale", "activation", "receipt-feedback"]
}

koru/regressions:case(aoc day1 delivery capacity overflow oracle) {
  "file": "delivery_capacity_overflow_oracle.k",
  "category": ["execution", "driver", "effect-transport", "oracle"],
  "tags": ["aoc-day1-native", "boundary", "delivery-capacity", "admission-overflow", "loud-failure"]
}

koru/regressions:case(aoc day1 receipt schedule overflow oracle) {
  "file": "receipt_schedule_overflow_oracle.k",
  "category": ["execution", "driver", "effect-transport", "oracle"],
  "tags": ["aoc-day1-native", "boundary", "receipt-capacity", "schedule-capacity", "loud-failure"]
}
