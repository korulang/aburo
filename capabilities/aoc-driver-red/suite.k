// AoC-0 execution-driver red suite.
// Run from this directory:
//
//   cd capabilities/aoc-driver-red
//   PATH=/tmp/koru-home-overlay-probe/zig-out/bin:$PATH \
//     /tmp/koru-home-overlay-probe/zig-out/bin/koruc suite.k test
//
// Red here is measured absence/wrongness of the runtime execution-driver
// loop. Do not weaken an oracle to green the board; classify the gap instead.

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(aoc0 driver seam control) {
  "file": "driver_seam_control.k",
  "category": ["execution", "driver", "seam-attribution-control"],
  "tags": ["aoc0", "execution-driver", "complete-program", "control"]
}

koru/regressions:case(aoc0 execution driver oracle) {
  "file": "aoc0_driver_oracle.k",
  "category": ["execution", "driver", "receipt-feedback"],
  "tags": ["aoc0", "execution-driver", "complete-program", "plain-int", "surface-gap"]
}

koru/regressions:case(aoc0 driver literal oracle) {
  "file": "driver_literal_oracle.k",
  "category": ["execution", "driver", "literal-values"],
  "tags": ["aoc0", "execution-driver", "plain-int", "literal", "receipt-feedback"]
}

koru/regressions:case(aoc0 driver outcome oracle) {
  "file": "driver_outcome_oracle.k",
  "category": ["execution", "driver", "outcome-routing"],
  "tags": ["aoc0", "execution-driver", "outcome", "terminal", "receipt-feedback"]
}

koru/regressions:case(driver activation oracle) {
  "file": "driver_activation_oracle.k",
  "category": ["execution", "driver", "activation-scheduling"],
  "tags": ["execution-driver", "activation", "generation-key", "dynamic-row-selection", "receipt-feedback"]
}
