// Contract-metadata red lane suite. Run from this directory:
//
//   cd capabilities/contract-metadata-red
//   PATH=/Users/larsde/src/koru-membrane-substrate/zig-out/bin:$PATH \
//     /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test
//
// Red here is measured substrate absence: registered scope manifests flatten
// terminal and effect branches without kind, terminal outcome ordinal, resume
// shape, or contract-owned effect identity. Do not invent ordinals from flat
// array positions. The ordinal-registry compile gap measured in the first pin
// is fixed in current substrate; the remaining red is manifest evidence absence.

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(contract metadata manifest shape control) {
  "file": "manifest_shape_control.k",
  "category": ["bridge", "contract-metadata", "substrate-control"],
  "tags": ["contract-metadata", "scope-manifest", "control"]
}

koru/regressions:case(contract metadata terminal outcome oracle) {
  "file": "terminal_metadata_oracle.k",
  "category": ["bridge", "contract-metadata", "substrate-oracle"],
  "tags": ["contract-metadata", "scope-manifest", "terminal-outcome", "red"]
}

koru/regressions:case(contract metadata effect identity oracle) {
  "file": "effect_metadata_oracle.k",
  "category": ["bridge", "contract-metadata", "substrate-oracle"],
  "tags": ["contract-metadata", "scope-manifest", "effect-identity", "red"]
}
