// Bridge-seam red/probe suite. Run from this directory:
//
//   cd capabilities/bridge-seam-red
//   /Users/larsde/src/koru/zig-out/bin/koruc suite.k test
//
// The control proves existing Koru registration machinery can dynamically
// dispatch registered capability spellings through wire. It is not the Aburo
// envelope membrane and must not be read as one.

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(bridge seam membrane scope control) {
  "file": "membrane_scope_control.k",
  "category": ["bridge", "membrane", "control"],
  "tags": ["bridge-seam-red", "registration", "dynamic-dispatch", "control"]
}
