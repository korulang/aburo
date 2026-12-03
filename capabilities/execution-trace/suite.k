// Execution-trace demonstration lane. Run from this directory:
//
//   PATH=/Users/larsde/src/koru-membrane-substrate/zig-out/bin:$PATH koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(execution trace mutation renderer oracle) {
  "file": "mutation_trace_oracle.k",
  "category": ["execution", "trace", "oracle"],
  "tags": ["execution-trace", "mutation-evidence", "evaluator-seam", "accumulator-trace"]
}

koru/regressions:case(execution trace midstream print gap oracle) {
  "file": "midstream_print_probe.k",
  "category": ["execution", "trace", "oracle"],
  "tags": ["execution-trace", "midstream-print", "host-output", "gap-pin"]
}
