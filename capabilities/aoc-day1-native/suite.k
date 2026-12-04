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

koru/regressions:case(expression width overflow oracle) {
  "file": "expression_width_overflow_oracle.k",
  "category": ["execution", "driver", "lowering", "oracle"],
  "tags": ["aoc-day1-native", "boundary", "expression-width", "expression-overflow", "loud-failure", "pre-invocation-refusal"]
}

koru/regressions:case(l02 capture lowering evidence oracle) {
  "file": "l02_capture_lowering_oracle.k",
  "category": ["execution", "driver", "lowering", "oracle"],
  "tags": ["aoc-day1-native", "l02", "capture-skeleton", "seed-update-read", "lowering-evidence"]
}

koru/regressions:case(l02 capture refusal oracle) {
  "file": "l02_capture_refusal_oracle.k",
  "category": ["execution", "driver", "lowering", "oracle"],
  "tags": ["aoc-day1-native", "l02", "unqualified-write-refusal", "root-collision-refusal", "composition-refusal"]
}

koru/regressions:case(l03 arithmetic tree oracle) {
  "file": "l03_arithmetic_tree_oracle.k",
  "category": ["execution", "driver", "lowering", "oracle"],
  "tags": ["aoc-day1-native", "l03", "integer-arithmetic", "precedence-tree-shape", "left-associativity"]
}

koru/regressions:case(l03 division modulo oracle) {
  "file": "l03_division_modulo_oracle.k",
  "category": ["execution", "driver", "lowering", "oracle"],
  "tags": ["aoc-day1-native", "l03", "integer-arithmetic", "division", "modulo", "failure-class-8"]
}

koru/regressions:case(l03 bitwise oracle) {
  "file": "l03_bitwise_oracle.k",
  "category": ["execution", "driver", "lowering", "oracle"],
  "tags": ["aoc-day1-native", "l03", "integer-arithmetic", "bitwise", "shift", "failure-class-13"]
}

koru/regressions:case(l03 u32 wrapping oracle) {
  "file": "l03_u32_wrapping_oracle.k",
  "category": ["execution", "driver", "lowering", "oracle"],
  "tags": ["aoc-day1-native", "l03", "integer-arithmetic", "u32", "wrapping", "modular-reduction", "rotation", "md5", "failure-class-7"]
}

koru/regressions:case(l04 switch lowering evidence oracle) {
  "file": "l04_switch_lowering_oracle.k",
  "category": ["execution", "driver", "lowering", "oracle"],
  "tags": ["aoc-day1-native", "l04", "switch-guard", "comparison", "lowering-evidence"]
}

koru/regressions:case(l05 capture join oracle) {
  "file": "l05_capture_join_oracle.k",
  "category": ["execution", "driver", "lowering", "oracle"],
  "tags": ["aoc-day1-native", "l05", "lowering-evaluator-join", "capture-state", "end-to-end"]
}

koru/regressions:case(l06 for lowering evidence oracle) {
  "file": "l06_for_lowering_oracle.k",
  "category": ["execution", "driver", "lowering", "oracle"],
  "tags": ["aoc-day1-native", "l06", "bounded-for", "integer-range", "lowering-evidence"]
}

koru/regressions:case(l08 store lowering evidence oracle) {
  "file": "l08_store_lowering_oracle.k",
  "category": ["execution", "driver", "lowering", "oracle"],
  "tags": ["aoc-day1-native", "l08", "integer-row-store", "insert-stored-write", "lowering-evidence"]
}


koru/regressions:case(l08 driver store stream insertion oracle) {
  "file": "l08_store_stream_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc-day1-native", "l08", "integer-row-store", "arm-insertion-scheduling", "stream-state-persistence", "count-metadata"]
}

koru/regressions:case(l05 driver capture stream oracle) {
  "file": "l05_driver_capture_stream_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc-day1-native", "l05", "driver-lowerexecution-join", "stream-state-persistence", "capture"]
}

koru/regressions:case(payload binding arithmetic oracle) {
  "file": "payload_binding_arithmetic_oracle.k",
  "category": ["execution", "driver", "mutable-state", "oracle"],
  "tags": ["aoc-day1-native", "payload-binding", "capture-write", "arithmetic", "stream-state-persistence", "print-int"]
}

koru/regressions:case(l14 day1 end-to-end native oracle) {
  "file": "l14_day1_end_to_end_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["aoc-day1-native", "l14", "file-lines", "frequency-upsert", "top-three", "print-int", "end-to-end"]
}

koru/regressions:case(store capacity overflow stream oracle) {
  "file": "store_capacity_overflow_stream_oracle.k",
  "category": ["execution", "driver", "effect-transport", "oracle"],
  "tags": ["aoc-day1-native", "boundary", "store-capacity", "insertion-overflow", "loud-failure", "streaming-accumulation"]
}
