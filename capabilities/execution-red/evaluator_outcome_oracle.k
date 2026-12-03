// EVALUATOR-OUTCOME — red-first execution-red oracle for outcome-arm routing
// over the already-green two-arm lowering vertical (SPEC C-009):
//
//   fetch-user()
//   | found user |> inspect(value: user)
//   | missing hole |> report(value: hole)
//
// Question pressured: given lowering's exact arm ownership plus per-arm
// payload-resolution edges, does evaluation use receipt outcome identity to
// select exactly one matching arm body, suppress every nonmatching sibling
// arm body (including its potential failures), flow the receipt payload
// denotation only through the selected arm's payload resolution, and keep
// item-local failure isolation intact? The evaluator remains decision-only:
// no capability invocation, no bridge behavior, no outcome spelling/pattern
// machinery, no contract typing/coverage validation, no resource validation,
// no custody or semantic minting, and no denotation inspection.
//
// Minimal abstract evidence pressured here:
//   * armoutcomes: [32]i64 — structural contract/routing rows indexed by
//     lowering arm row, carrying abstract outcome identities. The harness can
//     reverse source arm order and reverse these rows correspondingly, so a
//     positional arm-index==outcome implementation is discriminated against.
//     Who produces this row (contract-aware shape validation or another
//     execution-context projection) is explicitly outside this lane.
//   * receiptoutcomes: [8]i64 — parallel to the existing receipt nodes and
//     opaque denotation rows, carrying the abstract fired-outcome identity.
//   * outcomecount/outcomenodes/outcomeidentities/outcomearms/
//     outcomedenotations — evaluator decision evidence making the consumed
//     producer receipt, abstract identity, matched structural arm row, and
//     opaque payload token inspectable.
//
// These rows deliberately abstract outcome identity rather than inventing a
// receipt representation or value model. Denotations remain opaque passage.
// Direct-result receipts keep outcome identity -1 and are outside this oracle.
// Duplicate arm identities, undeclared outcomes, coverage algebra, resource
// custody, predictive partial coverage, and public unhandled-branch vocabulary
// are contract-validation/runtime pressures not pinned here.
//
// Red classification measured before pinning: current src/evaluator.k has no
// outcome input rows and no outcome decision columns at all; its dispatch
// shape evidence can only treat both structurally connected arm bodies as
// unconditional work. The oracle is written against the minimal extended
// surface above. The first red is compile-time evaluator API-design gap /
// outcome-routing schema gap. Lowering evidence sufficiency and substrate
// expressibility are control-green in evaluator_outcome_lowering_control.k
// and evaluator_outcome_shape_control.k. These expects must not be weakened
// to green the board.
//
// Harness validation 2026-12-02: a temporary canned source-length/outcome-row
// discriminating stub (not an evaluator implementation) drove all seven
// assertions PASS on golden records through a retargeted oracle copy. Mutating
// the found arm dispatch target row 1→2 flipped exactly EVAL-OUT-001 RED with
// the other six unaffected, so the file carries no harness gap. Stub, copy,
// and outputs were removed after validation; neither is committed.
//~ run
//~ expect: PASS EVAL-OUT-001 found-selects-only-found-arm nodes=0,1 outcome=id0-arm0-denot777 no-failure
//~ expect: PASS EVAL-OUT-002 found-payload-resolution opaque-token-777-to-inspect-value
//~ expect: PASS EVAL-OUT-003 missing-selects-only-missing-arm nodes=0,2 outcome=id1-arm1-denot888 no-failure
//~ expect: PASS EVAL-OUT-004 missing-payload-resolution opaque-token-888-to-report-value
//~ expect: PASS EVAL-OUT-005 reversed-arm-order-routing uses-structural-identity-row-not-position
//~ expect: PASS EVAL-OUT-006 suppressed-sibling-arm-failure-invisible nonmatching-unresolved-report-no-failure
//~ expect: PASS EVAL-OUT-007 selected-arm-failure-item-local sibling-marker-dispatches missing-arm-suppressed

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/evaluator
import std/io

tor capnamestarts-t { } -> [8]i64
capnamestarts-t -> [8]i64{ 0, 10, 17, 23, 0, 0, 0, 0 }

tor capnameends-t { } -> [8]i64
capnameends-t -> [8]i64{ 10, 17, 23, 29, 0, 0, 0, 0 }

tor capfieldbase-t { } -> [8]i64
capfieldbase-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor capfieldcounts-t { } -> [8]i64
capfieldcounts-t -> [8]i64{ 0, 1, 1, 0, 0, 0, 0, 0 }

tor fieldnamestarts-t { } -> [8]i64
fieldnamestarts-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor fieldnameends-t { } -> [8]i64
fieldnameends-t -> [8]i64{ 5, 0, 0, 0, 0, 0, 0, 0 }

tor receiptnodes-t { } -> [64]i64
receiptnodes-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptdenotations-found-t { } -> [64]i64
receiptdenotations-found-t -> [64]i64{ 777, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptdenotations-missing-t { } -> [64]i64
receiptdenotations-missing-t -> [64]i64{ 888, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptoutcomes-found-t { } -> [64]i64
receiptoutcomes-found-t -> [64]i64{ 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor receiptoutcomes-missing-t { } -> [64]i64
receiptoutcomes-missing-t -> [64]i64{ 1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor armoutcomes-main-t { } -> [32]i64
armoutcomes-main-t -> [32]i64{ 0, 1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor armoutcomes-reversed-t { } -> [32]i64
armoutcomes-reversed-t -> [32]i64{ 1, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

// EVAL-OUT-001 — found receipt identity selects the found arm body and suppresses the missing sibling body.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-found-t(): v7 |> receiptoutcomes-found-t(): v8 |> armoutcomes-main-t(): v9 |> acteval-deliveryzeros32-t(): dz1a |> acteval-armeffects-none-t(): an1a |> acteval-receiptactivations-none-t(): rn1a |> aburo/evaluator:evaluate(source: "fetch-user()\n| found user |> inspect(value: user)\n| missing hole |> report(value: hole)", mode: 0, captext: "fetch-userinspectreportmarker", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz1a, deliveryeffects: dz1a, deliveryordinals: dz1a, deliverydenotations: dz1a, deliverytags: dz1a, armeffects: an1a, receiptactivations: rn1a): e
|> if(e.dispatchcount == 2 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 1 and e.dispatchcaps[0] == 0 and e.dispatchcaps[1] == 1 and e.outcomecount == 1 and e.outcomenodes[0] == 0 and e.outcomeidentities[0] == 0 and e.outcomearms[0] == 0 and e.outcomedenotations[0] == 777 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-OUT-001 found-selects-only-found-arm nodes=0,1 outcome=id0-arm0-denot777 no-failure")
    | else |> std/io:print.ln("RED EVAL-OUT-001 found-routing-wrong")

// EVAL-OUT-002 — the found payload introduction resolves to the exact opaque receipt denotation.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-found-t(): v7 |> receiptoutcomes-found-t(): v8 |> armoutcomes-main-t(): v9 |> acteval-deliveryzeros32-t(): dz2a |> acteval-armeffects-none-t(): an2a |> acteval-receiptactivations-none-t(): rn2a |> aburo/evaluator:evaluate(source: "fetch-user()\n| found user |> inspect(value: user)\n| missing hole |> report(value: hole)", mode: 0, captext: "fetch-userinspectreportmarker", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz2a, deliveryeffects: dz2a, deliveryordinals: dz2a, deliverydenotations: dz2a, deliverytags: dz2a, armeffects: an2a, receiptactivations: rn2a): e
|> if(e.dargcount == 1 and e.dargdispatch[0] == 1 and e.dargfieldrows[0] == 0 and e.dargdenotations[0] == 777 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-OUT-002 found-payload-resolution opaque-token-777-to-inspect-value")
    | else |> std/io:print.ln("RED EVAL-OUT-002 found-payload-denotation-wrong")

// EVAL-OUT-003 — the same program with a missing receipt selects only the missing arm body.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-missing-t(): v7 |> receiptoutcomes-missing-t(): v8 |> armoutcomes-main-t(): v9 |> acteval-deliveryzeros32-t(): dz3a |> acteval-armeffects-none-t(): an3a |> acteval-receiptactivations-none-t(): rn3a |> aburo/evaluator:evaluate(source: "fetch-user()\n| found user |> inspect(value: user)\n| missing hole |> report(value: hole)", mode: 0, captext: "fetch-userinspectreportmarker", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz3a, deliveryeffects: dz3a, deliveryordinals: dz3a, deliverydenotations: dz3a, deliverytags: dz3a, armeffects: an3a, receiptactivations: rn3a): e
|> if(e.dispatchcount == 2 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 2 and e.dispatchcaps[0] == 0 and e.dispatchcaps[1] == 2 and e.outcomecount == 1 and e.outcomenodes[0] == 0 and e.outcomeidentities[0] == 1 and e.outcomearms[0] == 1 and e.outcomedenotations[0] == 888 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-OUT-003 missing-selects-only-missing-arm nodes=0,2 outcome=id1-arm1-denot888 no-failure")
    | else |> std/io:print.ln("RED EVAL-OUT-003 missing-routing-wrong")

// EVAL-OUT-004 — the missing payload introduction resolves to its own opaque receipt denotation.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-missing-t(): v7 |> receiptoutcomes-missing-t(): v8 |> armoutcomes-main-t(): v9 |> acteval-deliveryzeros32-t(): dz4a |> acteval-armeffects-none-t(): an4a |> acteval-receiptactivations-none-t(): rn4a |> aburo/evaluator:evaluate(source: "fetch-user()\n| found user |> inspect(value: user)\n| missing hole |> report(value: hole)", mode: 0, captext: "fetch-userinspectreportmarker", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz4a, deliveryeffects: dz4a, deliveryordinals: dz4a, deliverydenotations: dz4a, deliverytags: dz4a, armeffects: an4a, receiptactivations: rn4a): e
|> if(e.dargcount == 1 and e.dargdispatch[0] == 1 and e.dargfieldrows[0] == 0 and e.dargdenotations[0] == 888 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-OUT-004 missing-payload-resolution opaque-token-888-to-report-value")
    | else |> std/io:print.ln("RED EVAL-OUT-004 missing-payload-denotation-wrong")

// EVAL-OUT-005 — reversed source arm order routes through the structural identity row, never arm position.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-found-t(): v7 |> receiptoutcomes-found-t(): v8 |> armoutcomes-reversed-t(): v9 |> acteval-deliveryzeros32-t(): dz5a |> acteval-armeffects-none-t(): an5a |> acteval-receiptactivations-none-t(): rn5a |> aburo/evaluator:evaluate(source: "fetch-user()\n| missing hole |> report(value: hole)\n| found user |> inspect(value: user)", mode: 0, captext: "fetch-userinspectreportmarker", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz5a, deliveryeffects: dz5a, deliveryordinals: dz5a, deliverydenotations: dz5a, deliverytags: dz5a, armeffects: an5a, receiptactivations: rn5a): e
|> if(e.dispatchcount == 2 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 2 and e.dispatchcaps[0] == 0 and e.dispatchcaps[1] == 1 and e.outcomecount == 1 and e.outcomeidentities[0] == 0 and e.outcomearms[0] == 1 and e.outcomedenotations[0] == 777 and e.dargdenotations[0] == 777 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-OUT-005 reversed-arm-order-routing uses-structural-identity-row-not-position")
    | else |> std/io:print.ln("RED EVAL-OUT-005 positional-or-wrong-arm-routing")

// EVAL-OUT-006 — a failure latent in the suppressed sibling arm never evaluates.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-found-t(): v7 |> receiptoutcomes-found-t(): v8 |> armoutcomes-main-t(): v9 |> acteval-deliveryzeros32-t(): dz6a |> acteval-armeffects-none-t(): an6a |> acteval-receiptactivations-none-t(): rn6a |> aburo/evaluator:evaluate(source: "fetch-user()\n| found user |> inspect(value: user)\n| missing hole |> report(value: absent)", mode: 0, captext: "fetch-userinspectreportmarker", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz6a, deliveryeffects: dz6a, deliveryordinals: dz6a, deliverydenotations: dz6a, deliverytags: dz6a, armeffects: an6a, receiptactivations: rn6a): e
|> if(e.dispatchcount == 2 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 1 and e.outcomecount == 1 and e.outcomearms[0] == 0 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-OUT-006 suppressed-sibling-arm-failure-invisible nonmatching-unresolved-report-no-failure")
    | else |> std/io:print.ln("RED EVAL-OUT-006 suppressed-arm-failure-leaked")

// EVAL-OUT-007 — failure in the selected arm remains item-local: the missing sibling stays suppressed and the next item dispatches.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-found-t(): v7 |> receiptoutcomes-found-t(): v8 |> armoutcomes-main-t(): v9 |> acteval-deliveryzeros32-t(): dz7a |> acteval-armeffects-none-t(): an7a |> acteval-receiptactivations-none-t(): rn7a |> aburo/evaluator:evaluate(source: "fetch-user()\n| found user |> bogosity(value: user)\n| missing hole |> report(value: hole)\nmarker()", mode: 0, captext: "fetch-userinspectreportmarker", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz7a, deliveryeffects: dz7a, deliveryordinals: dz7a, deliverydenotations: dz7a, deliverytags: dz7a, armeffects: an7a, receiptactivations: rn7a): e
|> if(e.dispatchcount == 2 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 3 and e.dispatchcaps[0] == 0 and e.dispatchcaps[1] == 3 and e.outcomecount == 1 and e.outcomearms[0] == 0 and e.failurecount == 1 and e.failurenodes[0] == 1 and e.failureclasses[0] == 1)
    | then |> std/io:print.ln("PASS EVAL-OUT-007 selected-arm-failure-item-local sibling-marker-dispatches missing-arm-suppressed")
    | else |> std/io:print.ln("RED EVAL-OUT-007 failure-isolation-or-suppression-wrong")


// Activationless migration context — schema-migration constant rows for the
// generation-keyed evaluator surface. Every delivery row count is zero,
// armeffects carries no joined contract identity, and every receipt is
// activationless static or terminal work keyed -1. These are explicit empty
// execution-context rows, not evaluator behavior.
tor acteval-deliveryzeros32-t { } -> [32]i64
acteval-deliveryzeros32-t -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor acteval-armeffects-none-t { } -> [32]i64
acteval-armeffects-none-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor acteval-receiptactivations-none-t { } -> [64]i64
acteval-receiptactivations-none-t -> [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }
