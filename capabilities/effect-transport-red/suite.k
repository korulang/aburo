// Effect-transport red lane suite. Run from this directory:
//
//   cd capabilities/effect-transport-red
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test
//
// Both oracles are red-first: they pin membrane-mediated producer activation
// (ordered deliveries then terminal outcome through real transport) before
// any callback/stream or pull/step protocol is implemented.

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(effect transport oracle) {
  "file": "effect_transport_oracle.k",
  "category": ["bridge", "membrane", "oracle"],
  "tags": ["effect-transport-red", "membrane", "delivery-transport", "activation", "red"]
}

koru/regressions:case(effect transport empty oracle) {
  "file": "effect_transport_empty_oracle.k",
  "category": ["bridge", "membrane", "oracle"],
  "tags": ["effect-transport-red", "membrane", "zero-delivery", "terminal-outcome", "red"]
}
