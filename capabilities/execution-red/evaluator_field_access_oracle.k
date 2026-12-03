// EVAL-FA — execution-red oracle for honest structural handling of field
// access at the evaluator seam, tracer shape
// `produce(): p |> consume(value: p.floor)`.
//
// Question pressured: now that lowering carries
// argfieldstarts/argfieldends/argfieldcounts, does evaluation consume that
// structure honestly? The only pinnable ceiling without the SPEC §10
// value-model ruling is structural composition: resolve the access BASE
// reference to the opaque denotation token its introducing receipt carried,
// and carry that base token together with exact first-field provenance and
// access depth in explicit schema rows. The evaluator never selects the
// field value, never inspects the denotation, never types it against a
// contract value model, and never performs bridge behavior.
//
// Measured current wrongness before pinning (2026-12-02, this worktree):
// the landed evaluator compiles and dispatches the depth-1 tracer with
// dispatchcount=2, dargcount=1, dargdenotations[0]=-1, failurecount=0.
// Because the current output schema has no access rows, that evidence is
// indistinguishable from an unpinned non-reference value: the resolved base
// denotation lowering already exposes is dropped, and the access itself is
// dropped. That is the silent pass-through anti-pin named by
// concepts/frag-field-access-is-structure-never-selection.md.
//
// Red classification measured first: this oracle is written against the
// proposed evaluator record extension documented in
// evaluator-surface-proposal.md — four parallel decision columns:
// dargaccessbasedenotations, dargaccessfieldstarts, dargaccessfieldends, and
// dargaccessfieldcounts. Those columns DO NOT EXIST in src/evaluator.k
// today, so the first red is compile-time absence of the extended output
// schema, classified EVALUATOR API-DESIGN GAP / structural-composition
// surface gap. Semantic wrongness under the schema becomes scoreable only
// after the surface exists. These expects must not be weakened to green the
// board; no evaluator implementation is part of this lane.
//
// Schema discipline pinned here: `dargdenotations` remains the flattened
// direct-value-flow column. For an access row it is -1 because no selected
// field value exists at this seam; that -1 is honest only because the
// parallel access rows explicitly carry the composition. Count 0 marks a
// non-access/plain row, with field spans and access-base denotation absent
// (-1). Depth >1 crosses as the exact count with first-field evidence
// preserved; tail segment projection remains parse-surface pressure, and the
// count is the machine-readable honesty gate.
//
// Byte layout of the tracer:
//   produce=0..7  ()=7..9  bindsep=9..11  introduction p=11..12
//   pipe=12..16   consume=16..23  (=23..24  value=24..29  sep=29..31
//   reference p=31..32  dot=32..33  field floor=33..38  )=38..39
//
// Vocabulary context and receipts are execution-context data exactly as in
// evaluator_chain_oracle.k: two abstract probe capabilities (`produce` no
// fields, `consume` one field `value`) and one direct-result receipt for the
// producer carrying opaque token 777. Arrays are constructed in return
// position because of the measured Koru emitter limitation on composite
// literals in argument position; that harness routing has no surface meaning.
//~ run
//~ expect: PASS EVAL-FA-001 legal-access-tracer-decision-shape dispatchcount=2 dargcount=1 fieldrow=0 failurecount=0
//~ expect: PASS EVAL-FA-002 access-base-denotation-resolved base=777 opaque-token-never-selection
//~ expect: PASS EVAL-FA-003 first-field-provenance floor@33..38 exact distinct-from-path-and-base
//~ expect: PASS EVAL-FA-004 access-depth-carried count=1-for-tracer
//~ expect: PASS EVAL-FA-005 no-flattened-access-value dargdenotation=-1 explicit-absent-because-composition-carried
//~ expect: PASS EVAL-FA-006 depth2-structure-carried count=2 first-field-preserved base=777 no-selection
//~ expect: PASS EVAL-FA-007 plain-reference-boundary denotation=777 accesscount=0 access-rows-absent
//~ expect: PASS EVAL-FA-008 unresolved-access-base-evaluation-failure node1-class2 dispatchcount=1

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/evaluator
import std/io

tor capnamestarts-t { } -> [8]i64
capnamestarts-t -> [8]i64{ 0, 7, 0, 0, 0, 0, 0, 0 }

tor capnameends-t { } -> [8]i64
capnameends-t -> [8]i64{ 7, 14, 0, 0, 0, 0, 0, 0 }

tor capfieldbase-t { } -> [8]i64
capfieldbase-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor capfieldcounts-t { } -> [8]i64
capfieldcounts-t -> [8]i64{ 0, 1, 0, 0, 0, 0, 0, 0 }

tor fieldnamestarts-t { } -> [8]i64
fieldnamestarts-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor fieldnameends-t { } -> [8]i64
fieldnameends-t -> [8]i64{ 5, 0, 0, 0, 0, 0, 0, 0 }

tor receiptnodes-t { } -> [64]i64
receiptnodes-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptdenotations-t { } -> [64]i64
receiptdenotations-t -> [64]i64{ 777, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptoutcomes-direct-t { } -> [64]i64
receiptoutcomes-direct-t -> [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor armoutcomes-none-t { } -> [32]i64
armoutcomes-none-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz1a |> acteval-armeffects-none-t(): an1a |> acteval-receiptactivations-none-t(): rn1a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p.floor)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz1a, deliveryeffects: dz1a, deliveryordinals: dz1a, deliverydenotations: dz1a, deliverytags: dz1a, armeffects: an1a, receiptactivations: rn1a): e
|> if(e.dispatchcount == 2 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 1 and e.dispatchcaps[0] == 0 and e.dispatchcaps[1] == 1 and e.dargcount == 1 and e.dargdispatch[0] == 1 and e.dargfieldrows[0] == 0 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-FA-001 legal-access-tracer-decision-shape dispatchcount=2 dargcount=1 fieldrow=0 failurecount=0")
    | else |> std/io:print.ln("RED EVAL-FA-001 legal-access-decision-shape-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz2a |> acteval-armeffects-none-t(): an2a |> acteval-receiptactivations-none-t(): rn2a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p.floor)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz2a, deliveryeffects: dz2a, deliveryordinals: dz2a, deliverydenotations: dz2a, deliverytags: dz2a, armeffects: an2a, receiptactivations: rn2a): e
|> if(e.dargaccessbasedenotations[0] == 777)
    | then |> std/io:print.ln("PASS EVAL-FA-002 access-base-denotation-resolved base=777 opaque-token-never-selection")
    | else |> std/io:print.ln("RED EVAL-FA-002 access-base-denotation-dropped-or-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz3a |> acteval-armeffects-none-t(): an3a |> acteval-receiptactivations-none-t(): rn3a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p.floor)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz3a, deliveryeffects: dz3a, deliveryordinals: dz3a, deliverydenotations: dz3a, deliverytags: dz3a, armeffects: an3a, receiptactivations: rn3a): e
|> if(e.dargaccessfieldstarts[0] == 33 and e.dargaccessfieldends[0] == 38)
    | then |> std/io:print.ln("PASS EVAL-FA-003 first-field-provenance floor@33..38 exact distinct-from-path-and-base")
    | else |> std/io:print.ln("RED EVAL-FA-003 first-field-provenance-dropped-or-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz4a |> acteval-armeffects-none-t(): an4a |> acteval-receiptactivations-none-t(): rn4a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p.floor)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz4a, deliveryeffects: dz4a, deliveryordinals: dz4a, deliverydenotations: dz4a, deliverytags: dz4a, armeffects: an4a, receiptactivations: rn4a): e
|> if(e.dargaccessfieldcounts[0] == 1)
    | then |> std/io:print.ln("PASS EVAL-FA-004 access-depth-carried count=1-for-tracer")
    | else |> std/io:print.ln("RED EVAL-FA-004 access-depth-dropped-or-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz5a |> acteval-armeffects-none-t(): an5a |> acteval-receiptactivations-none-t(): rn5a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p.floor)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz5a, deliveryeffects: dz5a, deliveryordinals: dz5a, deliverydenotations: dz5a, deliverytags: dz5a, armeffects: an5a, receiptactivations: rn5a): e
|> if(e.dargdenotations[0] == -1 and e.dargaccessbasedenotations[0] == 777 and e.dargaccessfieldcounts[0] == 1)
    | then |> std/io:print.ln("PASS EVAL-FA-005 no-flattened-access-value dargdenotation=-1 explicit-absent-because-composition-carried")
    | else |> std/io:print.ln("RED EVAL-FA-005 access-flattened-or-composition-missing")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz6a |> acteval-armeffects-none-t(): an6a |> acteval-receiptactivations-none-t(): rn6a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p.floor.x)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz6a, deliveryeffects: dz6a, deliveryordinals: dz6a, deliverydenotations: dz6a, deliverytags: dz6a, armeffects: an6a, receiptactivations: rn6a): e
|> if(e.failurecount == 0 and e.dargaccessbasedenotations[0] == 777 and e.dargaccessfieldstarts[0] == 33 and e.dargaccessfieldends[0] == 38 and e.dargaccessfieldcounts[0] == 2 and e.dargdenotations[0] == -1)
    | then |> std/io:print.ln("PASS EVAL-FA-006 depth2-structure-carried count=2 first-field-preserved base=777 no-selection")
    | else |> std/io:print.ln("RED EVAL-FA-006 depth2-structure-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz7a |> acteval-armeffects-none-t(): an7a |> acteval-receiptactivations-none-t(): rn7a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz7a, deliveryeffects: dz7a, deliveryordinals: dz7a, deliverydenotations: dz7a, deliverytags: dz7a, armeffects: an7a, receiptactivations: rn7a): e
|> if(e.failurecount == 0 and e.dargdenotations[0] == 777 and e.dargaccessbasedenotations[0] == -1 and e.dargaccessfieldstarts[0] == -1 and e.dargaccessfieldends[0] == -1 and e.dargaccessfieldcounts[0] == 0)
    | then |> std/io:print.ln("PASS EVAL-FA-007 plain-reference-boundary denotation=777 accesscount=0 access-rows-absent")
    | else |> std/io:print.ln("RED EVAL-FA-007 plain-reference-boundary-broken")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz8a |> acteval-armeffects-none-t(): an8a |> acteval-receiptactivations-none-t(): rn8a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: q.floor)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz8a, deliveryeffects: dz8a, deliveryordinals: dz8a, deliverydenotations: dz8a, deliverytags: dz8a, armeffects: an8a, receiptactivations: rn8a): e
|> if(e.dispatchcount == 1 and e.dispatchnodes[0] == 0 and e.failurecount == 1 and e.failurenodes[0] == 1 and e.failureclasses[0] == 2)
    | then |> std/io:print.ln("PASS EVAL-FA-008 unresolved-access-base-evaluation-failure node1-class2 dispatchcount=1")
    | else |> std/io:print.ln("RED EVAL-FA-008 unresolved-access-base-not-failed-honestly")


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
