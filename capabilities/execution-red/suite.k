// Execution-red oracle suite — tracer vertical 003 typed argument protocol.
// Run from this directory:
//
//   cd capabilities/execution-red
//   /Users/larsde/src/koru/zig-out/bin/koruc suite.k test
//
// Red here is measured oracle absence/wrongness in execution-input evidence.
// Vertical 003 is green after lowering landed; the leading-arm slice is red.
// Do not weaken an oracle to make the board green; classify the gap instead.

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

koru/regressions:case(exec red lowering overflow parse control) {
  "file": "lowering_overflow_parse_control.k",
  "category": ["execution", "lowering", "seam-attribution-control"],
  "tags": ["execution-red", "lowering", "execution-input", "overflow", "control"]
}

koru/regressions:case(exec red lowering chain oracle) {
  "file": "lowering_chain_oracle.k",
  "category": ["execution", "lowering", "execution-input"],
  "tags": ["execution-red", "C-003", "lowering", "execution-input", "vertical-003"]
}

koru/regressions:case(exec red lowering arm parse control) {
  "file": "lowering_arm_parse_control.k",
  "category": ["execution", "lowering", "seam-attribution-control"],
  "tags": ["execution-red", "lowering", "execution-input", "leading-arm", "control"]
}

koru/regressions:case(exec red lowering arm base control) {
  "file": "lowering_arm_base_control.k",
  "category": ["execution", "lowering", "substrate-control"],
  "tags": ["execution-red", "lowering", "execution-input", "leading-arm", "control"]
}

koru/regressions:case(exec red lowering arm chain oracle) {
  "file": "lowering_arm_chain_oracle.k",
  "category": ["execution", "lowering", "execution-input"],
  "tags": ["execution-red", "lowering", "execution-input", "leading-arm", "arm-resolution"]
}

koru/regressions:case(exec red lowering arm surface oracle) {
  "file": "lowering_arm_surface_oracle.k",
  "category": ["execution", "lowering", "execution-input"],
  "tags": ["execution-red", "lowering", "execution-input", "leading-arm", "surface-gap"]
}

koru/regressions:case(exec red evaluator exact shape control) {
  "file": "evaluator_exact_shape_control.k",
  "category": ["execution", "evaluator", "substrate-control"],
  "tags": ["execution-red", "C-003", "evaluator", "vertical-003", "control"]
}

koru/regressions:case(exec red evaluator chain control) {
  "file": "evaluator_chain_control.k",
  "category": ["execution", "evaluator", "seam-attribution-control"],
  "tags": ["execution-red", "C-003", "evaluator", "vertical-003", "control"]
}

koru/regressions:case(exec red evaluator chain oracle) {
  "file": "evaluator_chain_oracle.k",
  "category": ["execution", "evaluator", "dispatch-decisions"],
  "tags": ["execution-red", "C-003", "evaluator", "vertical-003"]
}

koru/regressions:case(exec red evaluator field access shape control) {
  "file": "evaluator_field_access_shape_control.k",
  "category": ["execution", "evaluator", "substrate-control"],
  "tags": ["execution-red", "field-access", "evaluator", "structural-composition", "control"]
}

koru/regressions:case(exec red evaluator field access control) {
  "file": "evaluator_field_access_control.k",
  "category": ["execution", "evaluator", "seam-attribution-control"],
  "tags": ["execution-red", "field-access", "evaluator", "execution-input", "control"]
}

koru/regressions:case(exec red evaluator field access oracle) {
  "file": "evaluator_field_access_oracle.k",
  "category": ["execution", "evaluator", "dispatch-decisions"],
  "tags": ["execution-red", "field-access", "evaluator", "structural-composition", "surface-gap"]
}

koru/regressions:case(exec red lowering overflow oracle) {
  "file": "lowering_overflow_oracle.k",
  "category": ["execution", "lowering", "execution-input"],
  "tags": ["execution-red", "lowering", "execution-input", "overflow"]
}

koru/regressions:case(exec red lowering multi arm parse control) {
  "file": "lowering_multi_arm_parse_control.k",
  "category": ["execution", "lowering", "seam-attribution-control"],
  "tags": ["execution-red", "lowering", "execution-input", "C-009", "multi-arm", "control"]
}

koru/regressions:case(exec red lowering multi arm oracle) {
  "file": "lowering_multi_arm_oracle.k",
  "category": ["execution", "lowering", "execution-input"],
  "tags": ["execution-red", "lowering", "execution-input", "C-009", "multi-arm", "arm-resolution"]
}

koru/regressions:case(exec red lowering arm body chain parse control) {
  "file": "lowering_arm_body_chain_parse_control.k",
  "category": ["execution", "lowering", "seam-attribution-control"],
  "tags": ["execution-red", "lowering", "execution-input", "arm-body-chain", "control"]
}

koru/regressions:case(exec red lowering arm body chain oracle) {
  "file": "lowering_arm_body_chain_oracle.k",
  "category": ["execution", "lowering", "execution-input"],
  "tags": ["execution-red", "lowering", "execution-input", "arm-body-chain", "arm-resolution"]
}

koru/regressions:case(exec red field access parse control) {
  "file": "field_access_parse_control.k",
  "category": ["execution", "lowering", "seam-attribution-control"],
  "tags": ["execution-red", "field-access", "execution-input", "parse-evidence", "control"]
}

koru/regressions:case(exec red field access lowering control) {
  "file": "field_access_lowering_control.k",
  "category": ["execution", "lowering", "substrate-control"],
  "tags": ["execution-red", "field-access", "execution-input", "lowering", "control"]
}

koru/regressions:case(exec red field access lowering oracle) {
  "file": "field_access_lowering_oracle.k",
  "category": ["execution", "lowering", "execution-input"],
  "tags": ["execution-red", "field-access", "execution-input", "lowering", "schema-gap"]
}

koru/regressions:case(exec red deep field access parse control) {
  "file": "deep_field_access_parse_control.k",
  "category": ["execution", "lowering", "seam-attribution-control"],
  "tags": ["execution-red", "field-access", "deep-access", "parse-evidence", "control"]
}

koru/regressions:case(exec red deep field access lowering shape control) {
  "file": "deep_field_access_lowering_shape_control.k",
  "category": ["execution", "lowering", "substrate-control"],
  "tags": ["execution-red", "field-access", "deep-access", "lowering", "control"]
}

koru/regressions:case(exec red deep field access lowering oracle) {
  "file": "deep_field_access_lowering_oracle.k",
  "category": ["execution", "lowering", "execution-input"],
  "tags": ["execution-red", "field-access", "deep-access", "lowering", "schema-gap"]
}

koru/regressions:case(exec red deep field access evaluator shape control) {
  "file": "deep_field_access_evaluator_shape_control.k",
  "category": ["execution", "evaluator", "substrate-control"],
  "tags": ["execution-red", "field-access", "deep-access", "evaluator", "control"]
}

koru/regressions:case(exec red deep field access evaluator oracle) {
  "file": "deep_field_access_evaluator_oracle.k",
  "category": ["execution", "evaluator", "dispatch-decisions"],
  "tags": ["execution-red", "field-access", "deep-access", "evaluator", "schema-gap"]
}

koru/regressions:case(exec red evaluator outcome shape control) {
  "file": "evaluator_outcome_shape_control.k",
  "category": ["execution", "evaluator", "substrate-control"],
  "tags": ["execution-red", "C-009", "outcome-routing", "evaluator", "control"]
}

koru/regressions:case(exec red evaluator outcome lowering control) {
  "file": "evaluator_outcome_lowering_control.k",
  "category": ["execution", "evaluator", "seam-attribution-control"],
  "tags": ["execution-red", "C-009", "outcome-routing", "lowering", "execution-input", "control"]
}

koru/regressions:case(exec red evaluator outcome oracle) {
  "file": "evaluator_outcome_oracle.k",
  "category": ["execution", "evaluator", "dispatch-decisions"],
  "tags": ["execution-red", "C-009", "outcome-routing", "evaluator", "multi-arm", "surface-gap"]
}

koru/regressions:case(exec red multi argument lowering parse control) {
  "file": "multi_argument_lowering_parse_control.k",
  "category": ["execution", "lowering", "seam-attribution-control"],
  "tags": ["execution-red", "multi-argument", "lowering", "parse-evidence", "control"]
}

koru/regressions:case(exec red multi argument lowering shape control) {
  "file": "multi_argument_lowering_shape_control.k",
  "category": ["execution", "lowering", "substrate-control"],
  "tags": ["execution-red", "multi-argument", "lowering", "control"]
}

koru/regressions:case(exec red multi argument lowering oracle) {
  "file": "multi_argument_lowering_oracle.k",
  "category": ["execution", "lowering", "execution-input"],
  "tags": ["execution-red", "multi-argument", "lowering", "execution-input"]
}

koru/regressions:case(exec red multi argument lowering schema oracle) {
  "file": "multi_argument_lowering_schema_oracle.k",
  "category": ["execution", "lowering", "execution-input"],
  "tags": ["execution-red", "multi-argument", "lowering", "schema-gap"]
}

koru/regressions:case(exec red multi argument evaluator oracle) {
  "file": "multi_argument_evaluator_oracle.k",
  "category": ["execution", "evaluator", "dispatch-decisions"],
  "tags": ["execution-red", "multi-argument", "evaluator", "dispatch-arguments"]
}

koru/regressions:case(exec red plain integer evaluator oracle) {
  "file": "plain_integer_evaluator_oracle.k",
  "category": ["execution", "evaluator", "arguments"],
  "tags": ["execution-red", "plain-int", "literal", "evaluator"]
}

koru/regressions:case(exec red lowering effect arm base control) {
  "file": "lowering_effect_arm_base_control.k",
  "category": ["execution", "lowering", "seam-attribution-control"],
  "tags": ["execution-red", "effect", "mixed-protocol", "lowering", "connectivity", "control"]
}

koru/regressions:case(exec red lowering effect arm carriage oracle) {
  "file": "lowering_effect_arm_carriage_oracle.k",
  "category": ["execution", "lowering", "execution-input"],
  "tags": ["execution-red", "effect", "mixed-protocol", "lowering", "arm-metadata", "schema-gap"]
}

koru/regressions:case(exec red evaluator effect activation shape control) {
  "file": "evaluator_effect_activation_shape_control.k",
  "category": ["execution", "evaluator", "substrate-control"],
  "tags": ["execution-red", "effect", "activation", "evaluator", "shape", "control"]
}

koru/regressions:case(exec red evaluator effect activation lowering control) {
  "file": "evaluator_effect_activation_lowering_control.k",
  "category": ["execution", "evaluator", "seam-attribution-control"],
  "tags": ["execution-red", "effect", "activation", "lowering", "control"]
}

koru/regressions:case(exec red evaluator effect activation oracle) {
  "file": "evaluator_effect_activation_oracle.k",
  "category": ["execution", "evaluator", "effect-activation"],
  "tags": ["execution-red", "effect", "activation", "evaluator", "structural-gap"]
}

koru/regressions:case(exec red evaluator stream cursor oracle) {
  "file": "evaluator_stream_cursor_oracle.k",
  "category": ["execution", "evaluator", "stream-cursor"],
  "tags": ["execution-red", "effect", "activation", "stream-cursor", "ST02"]
}

koru/regressions:case(exec red evaluator state capture oracle) {
  "file": "evaluator_state_capture_oracle.k",
  "category": ["execution", "evaluator", "state"],
  "tags": ["execution-red", "evaluator", "mutable-state", "capture", "arithmetic", "explicit-rows"]
}

koru/regressions:case(exec red evaluator store snapshot oracle) {
  "file": "evaluator_store_snapshot_oracle.k",
  "category": ["execution", "evaluator", "state"],
  "tags": ["execution-red", "evaluator", "store", "snapshot", "explicit-rows"]
}
