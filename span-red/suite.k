// Span-red oracle suite — intentionally separate from both the root green
// itemizer board and the parser-red recognition board. Run from this directory:
//
//   cd span-red
//   /Users/larsde/src/koru/zig-out/bin/koruc suite.k test
//
// A red result here is the measured absence of span-bearing parse evidence,
// not a broken suite. Do not pin current missing fields as expected failures.

std/compiler:paths {
    koru: {{ ENTRY }}/../../koru-libs
}

import koru/regressions

koru/regressions:case(span red tree traversal) {
  "file": "tree_traversal.k",
  "category": ["parser", "span-oracle"],
  "tags": ["span-red", "std-parser", "tree"]
}

koru/regressions:case(span red nested node offsets) {
  "file": "nested_node_offsets.k",
  "category": ["parser", "span-oracle"],
  "tags": ["span-red", "std-parser", "spans"]
}

koru/regressions:case(span red leaf token spans) {
  "file": "leaf_token_spans.k",
  "category": ["parser", "span-oracle"],
  "tags": ["span-red", "std-parser", "spans"]
}

koru/regressions:case(span red newline sibling positions) {
  "file": "newline_sibling_positions.k",
  "category": ["parser", "span-oracle"],
  "tags": ["span-red", "std-parser", "itemization"]
}

koru/regressions:case(span red strict error offset) {
  "file": "strict_error_offset.k",
  "category": ["parser", "span-oracle"],
  "tags": ["span-red", "std-parser", "diagnostics"]
}

koru/regressions:case(span red strict whole-input control) {
  "file": "strict_whole_input_control.k",
  "category": ["parser", "control"],
  "tags": ["span-red", "std-parser", "strictness"]
}
