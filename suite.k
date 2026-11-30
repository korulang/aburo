// Aburo conformance suite — uses the adjacent koru-libs programmable runner
// without copying or modifying it. Filtered runs never write its ledger.

std/compiler:paths {
    koru: {{ ENTRY }}/../koru-libs
}

import koru/regressions

koru/regressions:case(aburo structural itemizer conformance) {
  "file": "conformance/itemizer_conformance.k",
  "category": ["aburo", "parser"],
  "tags": ["aburo-itemizer", "std-parser", "structural"]
}
