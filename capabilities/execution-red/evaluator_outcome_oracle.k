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
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-found-t(): v7 |> receiptoutcomes-found-t(): v8 |> armoutcomes-main-t(): v9 |> acteval-deliveryzeros32-t(): dz1a |> acteval-armeffects-none-t(): an1a |> acteval-receiptactivations-none-t(): rn1a |> aburo/evaluator:evaluate(source: "fetch-user()\n| found user |> inspect(value: user)\n| missing hole |> report(value: hole)", mode: 0, captext: "fetch-userinspectreportmarker", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz1a, deliveryeffects: dz1a, deliveryordinals: dz1a, deliverydenotations: dz1a, deliverytags: dz1a, armeffects: an1a, receiptactivations: rn1a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an1a, staterootkinds: an1a, storecapacities: an1a, staterootfieldcounts: an1a, staterootseedexprs: an1a, expropers: rn1a, exprlefts: rn1a, exprrights: rn1a, exprleafkinds: rn1a, exprleafstarts: rn1a, exprleafends: rn1a, exprleafroots: rn1a, exprleafslots: rn1a, exprleafindexexprs: rn1a, writenodes: rn1a, writeordinals: rn1a, writeroots: rn1a, writepathkinds: rn1a, writepathslots: rn1a, writeindexexprs: rn1a, writerhsexprs: rn1a, writeblocks: rn1a): e
|> if(e.dispatchcount == 2 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 1 and e.dispatchcaps[0] == 0 and e.dispatchcaps[1] == 1 and e.outcomecount == 1 and e.outcomenodes[0] == 0 and e.outcomeidentities[0] == 0 and e.outcomearms[0] == 0 and e.outcomedenotations[0] == 777 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-OUT-001 found-selects-only-found-arm nodes=0,1 outcome=id0-arm0-denot777 no-failure")
    | else |> std/io:print.ln("RED EVAL-OUT-001 found-routing-wrong")

// EVAL-OUT-002 — the found payload introduction resolves to the exact opaque receipt denotation.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-found-t(): v7 |> receiptoutcomes-found-t(): v8 |> armoutcomes-main-t(): v9 |> acteval-deliveryzeros32-t(): dz2a |> acteval-armeffects-none-t(): an2a |> acteval-receiptactivations-none-t(): rn2a |> aburo/evaluator:evaluate(source: "fetch-user()\n| found user |> inspect(value: user)\n| missing hole |> report(value: hole)", mode: 0, captext: "fetch-userinspectreportmarker", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz2a, deliveryeffects: dz2a, deliveryordinals: dz2a, deliverydenotations: dz2a, deliverytags: dz2a, armeffects: an2a, receiptactivations: rn2a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an2a, staterootkinds: an2a, storecapacities: an2a, staterootfieldcounts: an2a, staterootseedexprs: an2a, expropers: rn2a, exprlefts: rn2a, exprrights: rn2a, exprleafkinds: rn2a, exprleafstarts: rn2a, exprleafends: rn2a, exprleafroots: rn2a, exprleafslots: rn2a, exprleafindexexprs: rn2a, writenodes: rn2a, writeordinals: rn2a, writeroots: rn2a, writepathkinds: rn2a, writepathslots: rn2a, writeindexexprs: rn2a, writerhsexprs: rn2a, writeblocks: rn2a): e
|> if(e.dargcount == 1 and e.dargdispatch[0] == 1 and e.dargfieldrows[0] == 0 and e.dargdenotations[0] == 777 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-OUT-002 found-payload-resolution opaque-token-777-to-inspect-value")
    | else |> std/io:print.ln("RED EVAL-OUT-002 found-payload-denotation-wrong")

// EVAL-OUT-003 — the same program with a missing receipt selects only the missing arm body.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-missing-t(): v7 |> receiptoutcomes-missing-t(): v8 |> armoutcomes-main-t(): v9 |> acteval-deliveryzeros32-t(): dz3a |> acteval-armeffects-none-t(): an3a |> acteval-receiptactivations-none-t(): rn3a |> aburo/evaluator:evaluate(source: "fetch-user()\n| found user |> inspect(value: user)\n| missing hole |> report(value: hole)", mode: 0, captext: "fetch-userinspectreportmarker", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz3a, deliveryeffects: dz3a, deliveryordinals: dz3a, deliverydenotations: dz3a, deliverytags: dz3a, armeffects: an3a, receiptactivations: rn3a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an3a, staterootkinds: an3a, storecapacities: an3a, staterootfieldcounts: an3a, staterootseedexprs: an3a, expropers: rn3a, exprlefts: rn3a, exprrights: rn3a, exprleafkinds: rn3a, exprleafstarts: rn3a, exprleafends: rn3a, exprleafroots: rn3a, exprleafslots: rn3a, exprleafindexexprs: rn3a, writenodes: rn3a, writeordinals: rn3a, writeroots: rn3a, writepathkinds: rn3a, writepathslots: rn3a, writeindexexprs: rn3a, writerhsexprs: rn3a, writeblocks: rn3a): e
|> if(e.dispatchcount == 2 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 2 and e.dispatchcaps[0] == 0 and e.dispatchcaps[1] == 2 and e.outcomecount == 1 and e.outcomenodes[0] == 0 and e.outcomeidentities[0] == 1 and e.outcomearms[0] == 1 and e.outcomedenotations[0] == 888 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-OUT-003 missing-selects-only-missing-arm nodes=0,2 outcome=id1-arm1-denot888 no-failure")
    | else |> std/io:print.ln("RED EVAL-OUT-003 missing-routing-wrong")

// EVAL-OUT-004 — the missing payload introduction resolves to its own opaque receipt denotation.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-missing-t(): v7 |> receiptoutcomes-missing-t(): v8 |> armoutcomes-main-t(): v9 |> acteval-deliveryzeros32-t(): dz4a |> acteval-armeffects-none-t(): an4a |> acteval-receiptactivations-none-t(): rn4a |> aburo/evaluator:evaluate(source: "fetch-user()\n| found user |> inspect(value: user)\n| missing hole |> report(value: hole)", mode: 0, captext: "fetch-userinspectreportmarker", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz4a, deliveryeffects: dz4a, deliveryordinals: dz4a, deliverydenotations: dz4a, deliverytags: dz4a, armeffects: an4a, receiptactivations: rn4a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an4a, staterootkinds: an4a, storecapacities: an4a, staterootfieldcounts: an4a, staterootseedexprs: an4a, expropers: rn4a, exprlefts: rn4a, exprrights: rn4a, exprleafkinds: rn4a, exprleafstarts: rn4a, exprleafends: rn4a, exprleafroots: rn4a, exprleafslots: rn4a, exprleafindexexprs: rn4a, writenodes: rn4a, writeordinals: rn4a, writeroots: rn4a, writepathkinds: rn4a, writepathslots: rn4a, writeindexexprs: rn4a, writerhsexprs: rn4a, writeblocks: rn4a): e
|> if(e.dargcount == 1 and e.dargdispatch[0] == 1 and e.dargfieldrows[0] == 0 and e.dargdenotations[0] == 888 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-OUT-004 missing-payload-resolution opaque-token-888-to-report-value")
    | else |> std/io:print.ln("RED EVAL-OUT-004 missing-payload-denotation-wrong")

// EVAL-OUT-005 — reversed source arm order routes through the structural identity row, never arm position.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-found-t(): v7 |> receiptoutcomes-found-t(): v8 |> armoutcomes-reversed-t(): v9 |> acteval-deliveryzeros32-t(): dz5a |> acteval-armeffects-none-t(): an5a |> acteval-receiptactivations-none-t(): rn5a |> aburo/evaluator:evaluate(source: "fetch-user()\n| missing hole |> report(value: hole)\n| found user |> inspect(value: user)", mode: 0, captext: "fetch-userinspectreportmarker", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz5a, deliveryeffects: dz5a, deliveryordinals: dz5a, deliverydenotations: dz5a, deliverytags: dz5a, armeffects: an5a, receiptactivations: rn5a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an5a, staterootkinds: an5a, storecapacities: an5a, staterootfieldcounts: an5a, staterootseedexprs: an5a, expropers: rn5a, exprlefts: rn5a, exprrights: rn5a, exprleafkinds: rn5a, exprleafstarts: rn5a, exprleafends: rn5a, exprleafroots: rn5a, exprleafslots: rn5a, exprleafindexexprs: rn5a, writenodes: rn5a, writeordinals: rn5a, writeroots: rn5a, writepathkinds: rn5a, writepathslots: rn5a, writeindexexprs: rn5a, writerhsexprs: rn5a, writeblocks: rn5a): e
|> if(e.dispatchcount == 2 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 2 and e.dispatchcaps[0] == 0 and e.dispatchcaps[1] == 1 and e.outcomecount == 1 and e.outcomeidentities[0] == 0 and e.outcomearms[0] == 1 and e.outcomedenotations[0] == 777 and e.dargdenotations[0] == 777 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-OUT-005 reversed-arm-order-routing uses-structural-identity-row-not-position")
    | else |> std/io:print.ln("RED EVAL-OUT-005 positional-or-wrong-arm-routing")

// EVAL-OUT-006 — a failure latent in the suppressed sibling arm never evaluates.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-found-t(): v7 |> receiptoutcomes-found-t(): v8 |> armoutcomes-main-t(): v9 |> acteval-deliveryzeros32-t(): dz6a |> acteval-armeffects-none-t(): an6a |> acteval-receiptactivations-none-t(): rn6a |> aburo/evaluator:evaluate(source: "fetch-user()\n| found user |> inspect(value: user)\n| missing hole |> report(value: absent)", mode: 0, captext: "fetch-userinspectreportmarker", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz6a, deliveryeffects: dz6a, deliveryordinals: dz6a, deliverydenotations: dz6a, deliverytags: dz6a, armeffects: an6a, receiptactivations: rn6a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an6a, staterootkinds: an6a, storecapacities: an6a, staterootfieldcounts: an6a, staterootseedexprs: an6a, expropers: rn6a, exprlefts: rn6a, exprrights: rn6a, exprleafkinds: rn6a, exprleafstarts: rn6a, exprleafends: rn6a, exprleafroots: rn6a, exprleafslots: rn6a, exprleafindexexprs: rn6a, writenodes: rn6a, writeordinals: rn6a, writeroots: rn6a, writepathkinds: rn6a, writepathslots: rn6a, writeindexexprs: rn6a, writerhsexprs: rn6a, writeblocks: rn6a): e
|> if(e.dispatchcount == 2 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 1 and e.outcomecount == 1 and e.outcomearms[0] == 0 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-OUT-006 suppressed-sibling-arm-failure-invisible nonmatching-unresolved-report-no-failure")
    | else |> std/io:print.ln("RED EVAL-OUT-006 suppressed-arm-failure-leaked")

// EVAL-OUT-007 — failure in the selected arm remains item-local: the missing sibling stays suppressed and the next item dispatches.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-found-t(): v7 |> receiptoutcomes-found-t(): v8 |> armoutcomes-main-t(): v9 |> acteval-deliveryzeros32-t(): dz7a |> acteval-armeffects-none-t(): an7a |> acteval-receiptactivations-none-t(): rn7a |> aburo/evaluator:evaluate(source: "fetch-user()\n| found user |> bogosity(value: user)\n| missing hole |> report(value: hole)\nmarker()", mode: 0, captext: "fetch-userinspectreportmarker", capcount: 4, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz7a, deliveryeffects: dz7a, deliveryordinals: dz7a, deliverydenotations: dz7a, deliverytags: dz7a, armeffects: an7a, receiptactivations: rn7a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an7a, staterootkinds: an7a, storecapacities: an7a, staterootfieldcounts: an7a, staterootseedexprs: an7a, expropers: rn7a, exprlefts: rn7a, exprrights: rn7a, exprleafkinds: rn7a, exprleafstarts: rn7a, exprleafends: rn7a, exprleafroots: rn7a, exprleafslots: rn7a, exprleafindexexprs: rn7a, writenodes: rn7a, writeordinals: rn7a, writeroots: rn7a, writepathkinds: rn7a, writepathslots: rn7a, writeindexexprs: rn7a, writerhsexprs: rn7a, writeblocks: rn7a): e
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
