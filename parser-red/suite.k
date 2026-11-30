// Parser-red oracle suite — intentionally separate from the root green board.
// Run from this directory so its ledger/artifacts do not clobber the root
// implementation board:
//
//   cd parser-red
//   /Users/larsde/src/koru/zig-out/bin/koruc suite.k test
//
// A red result here is not a broken suite; it is the next classified gap.

std/compiler:paths {
    koru: {{ ENTRY }}/../../koru-libs
}

import koru/regressions

koru/regressions:case(parser red structural conformance) {
  "file": "conformance.k",
  "category": ["parser", "conformance"],
  "tags": ["parser-red", "structural"]
}

koru/regressions:case(parser red upstream lit newline) {
  "file": "upstream_lit_newline.k",
  "category": ["parser", "upstream"],
  "tags": ["parser-red", "std-parser"]
}

koru/regressions:case(parser red upstream regex multipattern) {
  "file": "upstream_regex_multipattern.k",
  "category": ["parser", "upstream"],
  "tags": ["parser-red", "std-regex"]
}
