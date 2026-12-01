// Execution-red oracle suite — tracer vertical 003 typed argument protocol.
// Run from this directory:
//
//   cd capabilities/execution-red
//   /Users/larsde/src/koru/zig-out/bin/koruc suite.k test
//
// Red here is the measured absence of typed argument protocol evidence
// (SPEC §10.1) in parse/lowering evidence for `produce(): p |> consume(value: p)`.
// Do not weaken the oracle to make the board green; classify the gap instead.

std/compiler:paths {
    koru: {{ ENTRY }}/../../../koru-libs
}

import koru/regressions

koru/regressions:case(exec red typed argument interior) {
  "file": "typed_argument_interior.k",
  "category": ["execution", "arguments", "strict-parse"],
  "tags": ["execution-red", "C-003", "typed-argument-protocol", "vertical-003"]
}

koru/regressions:case(exec red nested invocation refusal boundary) {
  "file": "nested_invocation_refusal.k",
  "category": ["execution", "arguments", "refusal-boundary"],
  "tags": ["execution-red", "C-003", "nested-invocation", "refusal-class", "vertical-003"]
}

koru/regressions:case(exec red field access interior) {
  "file": "field_access_interior.k",
  "category": ["execution", "arguments", "strict-parse"],
  "tags": ["execution-red", "C-003", "field-access", "typed-argument-protocol", "vertical-003"]
}
koru/regressions:case(exec red tree projection spike) {
  "file": "tree_projection_spike.k",
  "category": ["execution", "arguments", "tree-projection"],
  "tags": ["execution-red", "C-003", "typed-argument-protocol", "tree-projection", "vertical-003"]
}

koru/regressions:case(exec red lowering exact shape control) {
  "file": "lowering_exact_shape_control.k",
  "category": ["execution", "lowering", "substrate-control"],
  "tags": ["execution-red", "C-003", "lowering", "execution-input", "vertical-003", "control"]
}

koru/regressions:case(exec red lowering chain control) {
  "file": "lowering_chain_control.k",
  "category": ["execution", "lowering", "seam-attribution-control"],
  "tags": ["execution-red", "C-003", "lowering", "execution-input", "vertical-003", "control"]
}

koru/regressions:case(exec red lowering chain oracle) {
  "file": "lowering_chain_oracle.k",
  "category": ["execution", "lowering", "execution-input"],
  "tags": ["execution-red", "C-003", "lowering", "execution-input", "vertical-003"]
}
