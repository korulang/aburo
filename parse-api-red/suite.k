// Parse-API red oracle suite. Run from this directory:
//
//   cd parse-api-red
//   /Users/larsde/src/koru/zig-out/bin/koruc suite.k test
//
// Red here is the measured absence of the consumable parse surface the
// evaluator nucleus needs. Do not weaken the oracle to make the board green;
// classify the gap instead.

std/compiler:paths {
    koru: {{ ENTRY }}/../../koru-libs
}

import koru/regressions

koru/regressions:case(parse api shape control) {
  "file": "shape_control.k",
  "category": ["parser", "parse-api", "control"],
  "tags": ["parse-api-red", "koru-expressiveness", "control"]
}

koru/regressions:case(parse api exact record shape control) {
  "file": "api_record_shape_control.k",
  "category": ["parser", "parse-api", "control"],
  "tags": ["parse-api-red", "koru-expressiveness", "control", "record-shape"]
}

koru/regressions:case(parse api C-001 bare item) {
  "file": "c001_bare_item.k",
  "category": ["parser", "parse-api"],
  "tags": ["parse-api-red", "C-001", "items"]
}

koru/regressions:case(parse api C-002 explicit binding) {
  "file": "c002_explicit_binding.k",
  "category": ["parser", "parse-api"],
  "tags": ["parse-api-red", "C-002", "bindings"]
}

koru/regressions:case(parse api C-003 ordered chain) {
  "file": "c003_ordered_chain.k",
  "category": ["parser", "parse-api"],
  "tags": ["parse-api-red", "C-003", "chains"]
}

koru/regressions:case(parse api C-004 unbound chain recovery) {
  "file": "c004_unbound_chain_recovery.k",
  "category": ["parser", "parse-api"],
  "tags": ["parse-api-red", "C-004", "chains", "recovery"]
}

koru/regressions:case(parse api arm ownership spans) {
  "file": "arm_ownership_spans.k",
  "category": ["parser", "parse-api", "itemization"],
  "tags": ["parse-api-red", "arms", "ownership", "spans"]
}

koru/regressions:case(parse api complete verdict) {
  "file": "complete_verdict.k",
  "category": ["parser", "parse-api", "itemization"],
  "tags": ["parse-api-red", "C-020", "verdict"]
}

koru/regressions:case(parse api partial verdict) {
  "file": "partial_verdict.k",
  "category": ["parser", "parse-api", "itemization"],
  "tags": ["parse-api-red", "C-021", "verdict"]
}

koru/regressions:case(parse api malformed sibling isolation) {
  "file": "malformed_sibling_isolation.k",
  "category": ["parser", "parse-api", "itemization"],
  "tags": ["parse-api-red", "malformed", "recovery"]
}

koru/regressions:case(parse api itemization parse-tree boundary) {
  "file": "evidence_boundary.k",
  "category": ["parser", "parse-api", "itemization"],
  "tags": ["parse-api-red", "evidence-boundary", "spans"]
}
koru/regressions:case(parse api argument interior rows) {
  "file": "argument_interior_rows.k",
  "category": ["parser", "parse-api", "arguments"],
  "tags": ["parse-api-red", "arguments", "typed-interior", "lowering-input"]
}

koru/regressions:case(parse api overflow invocation ownership) {
  "file": "overflow_invocation_ownership.k",
  "category": ["parser", "parse-api", "itemization"],
  "tags": ["parse-api-red", "overflow", "ownership", "evidence-boundary"]
}

koru/regressions:case(parse api chain step binding) {
  "file": "chain_step_binding.k",
  "category": ["parser", "parse-api", "chains", "bindings"],
  "tags": ["parse-api-red", "chains", "bindings", "intermediate-chain-step"]
}

koru/regressions:case(parse api multi argument surface control) {
  "file": "multi_argument_surface_control.k",
  "category": ["parser", "parse-api", "arguments", "control"],
  "tags": ["parse-api-red", "arguments", "multi-argument", "oracle-design", "control"]
}

koru/regressions:case(parse api multi argument rows) {
  "file": "multi_argument_rows.k",
  "category": ["parser", "parse-api", "arguments"],
  "tags": ["parse-api-red", "arguments", "multi-argument", "schema-gap"]
}

koru/regressions:case(parse api deep field access rows) {
  "file": "deep_field_access_rows.k",
  "category": ["parser", "parse-api", "arguments"],
  "tags": ["parse-api-red", "arguments", "field-access", "deep-access", "schema-gap"]
}

koru/regressions:case(parse api plain integer argument rows) {
  "file": "plain_integer_argument_rows.k",
  "category": ["parser", "parse-api", "arguments"],
  "tags": ["parse-api-red", "arguments", "plain-int", "literal"]
}

koru/regressions:case(parse api effect arm mixed protocol rows) {
  "file": "effect_arm_mixed_protocol_rows.k",
  "category": ["parser", "parse-api", "itemization"],
  "tags": ["parse-api-red", "arms", "effect", "mixed-protocol", "spans", "ownership"]
}

koru/regressions:case(parse api hyphenated digit capability rows) {
  "file": "hyphenated_digit_capability_rows.k",
  "category": ["parser", "parse-api", "itemization"],
  "tags": ["parse-api-red", "identifier", "hyphenated-digit", "capability-spelling"]
}
