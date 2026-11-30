// Semantic parse-red oracle suite. Run from this directory:
//
//   cd semantic-parse-red
//   /Users/larsde/src/koru/zig-out/bin/koruc suite.k test
//
// Red here is the measured absence of semantic parse-projection evidence. Do
// not weaken the oracle to make the board green; classify the gap instead.

std/compiler:paths {
    koru: {{ ENTRY }}/../../koru-libs
}

import koru/regressions

koru/regressions:case(semantic parse tree order control) {
  "file": "tree_order_control.k",
  "category": ["parser", "semantic-oracle", "control"],
  "tags": ["semantic-parse-red", "std-parser", "tree"]
}

koru/regressions:case(semantic line grammar projection) {
  "file": "line_grammar_projection.k",
  "category": ["parser", "semantic-oracle"],
  "tags": ["semantic-parse-red", "grammar", "spans"]
}

koru/regressions:case(semantic arm ownership join) {
  "file": "arm_ownership_join.k",
  "category": ["parser", "semantic-oracle", "itemization"],
  "tags": ["semantic-parse-red", "itemizer", "arms"]
}

koru/regressions:case(semantic sibling item positions) {
  "file": "sibling_item_positions.k",
  "category": ["parser", "semantic-oracle", "itemization"],
  "tags": ["semantic-parse-red", "itemizer", "siblings"]
}

koru/regressions:case(semantic malformed item isolation) {
  "file": "malformed_item_isolation.k",
  "category": ["parser", "semantic-oracle", "itemization"],
  "tags": ["semantic-parse-red", "itemizer", "recovery"]
}
