// EVALUATOR-CHAIN — execution-red oracle for the evaluator seam of tracer
// vertical 003, `produce(): p |> consume(value: p)`.
//
// Question pressured: does evaluation turn execution input plus execution
// context into honest dispatch decision evidence — schedule order, capability
// resolution by spelling join, contract-field checking, opaque denotation
// passage, binding introduction, item-local failure stopping — without ever
// invoking a capability, without hard-coding any verb, and without inspecting
// denotations?
//
// This oracle is written against the PROPOSED surface `src/evaluator.k`
// documented in evaluator-surface-proposal.md. No such module exists today:
// the red measured by this file is compile-time absence (KORU002 module not
// found), classified as MISSING IMPLEMENTATION. The expects below are the
// semantic contract an implementation will be scored against; they must not
// be weakened to make the board green.
//
// The critical seam discipline encoded here: dispatch is BRIDGE-owned
// (capabilities/tracer-verticals/000-canonical-seam-map.md seam 6), so the
// evaluator has no invocation mechanism at all. Capability identity is a
// vocabulary row index resolved by spelling join against context rows that
// cross in as DATA — never a hard-coded verb name and never a Koru tor. There
// is no site in this surface where `produce` or `consume` could be hard-coded;
// the absence of any invocation primitive IS the no-fallbacks pin. The
// pure-Koru dynamic-dispatch problem is thereby confined to the bridge
// membrane, which is out of scope for this oracle.
//
// Denotations are opaque i64 tokens at this seam: the evaluator carries the
// exact token a receipt delivered into the consuming envelope unchanged and
// uninspected. The plain-value/reference representation ruling (SPEC §10,
// seam-map open ruling 3) is deliberately not pinned — whatever it becomes,
// the evaluator's relation to denotations is opaque passage.
//
// Vocabulary context and receipts are EXECUTION CONTEXT data (seam map:
// runtime/session and bridge supply them), not test doubles. The harness
// supplies exactly the rows the seam says cross in: two abstract probe
// capabilities (`produce` no fields, `consume` one field `value`) and one
// direct-result receipt for the producer carrying token 777.
//
// The composite inputs are constructed in RETURN position of helper tors and
// passed as bindings because Koru's emitter currently refuses composite
// literals in tor-argument position (measured this session: array literal in
// argument position panics the emitter with ArrayLiteralMissingType; record
// literal in argument position emits broken zig). That is an upstream Koru
// emitter limitation the oracle routes around syntactically — the surface
// itself is unchanged, since bindings crossing as arguments is canonical Koru.
//~ run
//~ expect: PASS EVAL-001 dispatch-order=2-envelopes capability-resolution=spelling-join produce=cap0 consume=cap1
//~ expect: PASS EVAL-002 producer-envelope-empty-arguments no-darg-row-names-dispatch0
//~ expect: PASS EVAL-003 binding-introduction=p@11..12 denotation=opaque-passthrough-777
//~ expect: PASS EVAL-004 consumer-argument-field=value-row0 denotation=777-resolution-edge-becomes-value-flow
//~ expect: PASS EVAL-005 legal-tracer-no-failures failurecount=0
//~ expect: PASS EVAL-006 unknown-verb-evaluation-failure node1-class1 dispatchcount=1 item-local
//~ expect: PASS EVAL-007 unresolved-reference-evaluation-failure node1-class2 dispatchcount=1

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

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz1a |> acteval-armeffects-none-t(): an1a |> acteval-receiptactivations-none-t(): rn1a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz1a, deliveryeffects: dz1a, deliveryordinals: dz1a, deliverydenotations: dz1a, deliverytags: dz1a, armeffects: an1a, receiptactivations: rn1a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an1a, staterootkinds: an1a, storecapacities: an1a, staterootfieldcounts: an1a, staterootseedexprs: an1a, expropers: rn1a, exprlefts: rn1a, exprrights: rn1a, exprleafkinds: rn1a, exprleafstarts: rn1a, exprleafends: rn1a, exprleafroots: rn1a, exprleafslots: rn1a, exprleafindexexprs: rn1a, writenodes: rn1a, writeordinals: rn1a, writeroots: rn1a, writepathkinds: rn1a, writepathslots: rn1a, writeindexexprs: rn1a, writerhsexprs: rn1a, writeblocks: rn1a): e
|> if(e.dispatchcount == 2 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 1 and e.dispatchcaps[0] == 0 and e.dispatchcaps[1] == 1 and e.dispatchactivations[0] == -1 and e.dispatchactivations[1] == -1)
    | then |> std/io:print.ln("PASS EVAL-001 dispatch-order=2-envelopes capability-resolution=spelling-join produce=cap0 consume=cap1")
    | else |> std/io:print.ln("RED EVAL-001 wrong-dispatch-order-or-resolution")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz2a |> acteval-armeffects-none-t(): an2a |> acteval-receiptactivations-none-t(): rn2a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz2a, deliveryeffects: dz2a, deliveryordinals: dz2a, deliverydenotations: dz2a, deliverytags: dz2a, armeffects: an2a, receiptactivations: rn2a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an2a, staterootkinds: an2a, storecapacities: an2a, staterootfieldcounts: an2a, staterootseedexprs: an2a, expropers: rn2a, exprlefts: rn2a, exprrights: rn2a, exprleafkinds: rn2a, exprleafstarts: rn2a, exprleafends: rn2a, exprleafroots: rn2a, exprleafslots: rn2a, exprleafindexexprs: rn2a, writenodes: rn2a, writeordinals: rn2a, writeroots: rn2a, writepathkinds: rn2a, writepathslots: rn2a, writeindexexprs: rn2a, writerhsexprs: rn2a, writeblocks: rn2a): e
|> if(e.dargcount == 1 and e.dargdispatch[0] == 1)
    | then |> std/io:print.ln("PASS EVAL-002 producer-envelope-empty-arguments no-darg-row-names-dispatch0")
    | else |> std/io:print.ln("RED EVAL-002 producer-envelope-not-empty")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz3a |> acteval-armeffects-none-t(): an3a |> acteval-receiptactivations-none-t(): rn3a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz3a, deliveryeffects: dz3a, deliveryordinals: dz3a, deliverydenotations: dz3a, deliverytags: dz3a, armeffects: an3a, receiptactivations: rn3a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an3a, staterootkinds: an3a, storecapacities: an3a, staterootfieldcounts: an3a, staterootseedexprs: an3a, expropers: rn3a, exprlefts: rn3a, exprrights: rn3a, exprleafkinds: rn3a, exprleafstarts: rn3a, exprleafends: rn3a, exprleafroots: rn3a, exprleafslots: rn3a, exprleafindexexprs: rn3a, writenodes: rn3a, writeordinals: rn3a, writeroots: rn3a, writepathkinds: rn3a, writepathslots: rn3a, writeindexexprs: rn3a, writerhsexprs: rn3a, writeblocks: rn3a): e
|> if(e.bindcount == 1 and e.bindnodes[0] == 0 and e.bindnamestarts[0] == 11 and e.bindnameends[0] == 12 and e.binddenotations[0] == 777 and e.bindactivations[0] == -1)
    | then |> std/io:print.ln("PASS EVAL-003 binding-introduction=p@11..12 denotation=opaque-passthrough-777")
    | else |> std/io:print.ln("RED EVAL-003 binding-introduction-or-passthrough-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz4a |> acteval-armeffects-none-t(): an4a |> acteval-receiptactivations-none-t(): rn4a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz4a, deliveryeffects: dz4a, deliveryordinals: dz4a, deliverydenotations: dz4a, deliverytags: dz4a, armeffects: an4a, receiptactivations: rn4a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an4a, staterootkinds: an4a, storecapacities: an4a, staterootfieldcounts: an4a, staterootseedexprs: an4a, expropers: rn4a, exprlefts: rn4a, exprrights: rn4a, exprleafkinds: rn4a, exprleafstarts: rn4a, exprleafends: rn4a, exprleafroots: rn4a, exprleafslots: rn4a, exprleafindexexprs: rn4a, writenodes: rn4a, writeordinals: rn4a, writeroots: rn4a, writepathkinds: rn4a, writepathslots: rn4a, writeindexexprs: rn4a, writerhsexprs: rn4a, writeblocks: rn4a): e
|> if(e.dargfieldrows[0] == 0 and e.dargdenotations[0] == 777)
    | then |> std/io:print.ln("PASS EVAL-004 consumer-argument-field=value-row0 denotation=777-resolution-edge-becomes-value-flow")
    | else |> std/io:print.ln("RED EVAL-004 consumer-argument-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz5a |> acteval-armeffects-none-t(): an5a |> acteval-receiptactivations-none-t(): rn5a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz5a, deliveryeffects: dz5a, deliveryordinals: dz5a, deliverydenotations: dz5a, deliverytags: dz5a, armeffects: an5a, receiptactivations: rn5a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an5a, staterootkinds: an5a, storecapacities: an5a, staterootfieldcounts: an5a, staterootseedexprs: an5a, expropers: rn5a, exprlefts: rn5a, exprrights: rn5a, exprleafkinds: rn5a, exprleafstarts: rn5a, exprleafends: rn5a, exprleafroots: rn5a, exprleafslots: rn5a, exprleafindexexprs: rn5a, writenodes: rn5a, writeordinals: rn5a, writeroots: rn5a, writepathkinds: rn5a, writepathslots: rn5a, writeindexexprs: rn5a, writerhsexprs: rn5a, writeblocks: rn5a): e
|> if(e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-005 legal-tracer-no-failures failurecount=0")
    | else |> std/io:print.ln("RED EVAL-005 legal-tracer-failed")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz6a |> acteval-armeffects-none-t(): an6a |> acteval-receiptactivations-none-t(): rn6a |> aburo/evaluator:evaluate(source: "produce(): p |> bogosity(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz6a, deliveryeffects: dz6a, deliveryordinals: dz6a, deliverydenotations: dz6a, deliverytags: dz6a, armeffects: an6a, receiptactivations: rn6a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an6a, staterootkinds: an6a, storecapacities: an6a, staterootfieldcounts: an6a, staterootseedexprs: an6a, expropers: rn6a, exprlefts: rn6a, exprrights: rn6a, exprleafkinds: rn6a, exprleafstarts: rn6a, exprleafends: rn6a, exprleafroots: rn6a, exprleafslots: rn6a, exprleafindexexprs: rn6a, writenodes: rn6a, writeordinals: rn6a, writeroots: rn6a, writepathkinds: rn6a, writepathslots: rn6a, writeindexexprs: rn6a, writerhsexprs: rn6a, writeblocks: rn6a): e
|> if(e.dispatchcount == 1 and e.dispatchnodes[0] == 0 and e.failurecount == 1 and e.failurenodes[0] == 1 and e.failureclasses[0] == 1 and e.failureactivations[0] == -1)
    | then |> std/io:print.ln("PASS EVAL-006 unknown-verb-evaluation-failure node1-class1 dispatchcount=1 item-local")
    | else |> std/io:print.ln("RED EVAL-006 unknown-verb-not-failed-honestly")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz7a |> acteval-armeffects-none-t(): an7a |> acteval-receiptactivations-none-t(): rn7a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: q)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz7a, deliveryeffects: dz7a, deliveryordinals: dz7a, deliverydenotations: dz7a, deliverytags: dz7a, armeffects: an7a, receiptactivations: rn7a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an7a, staterootkinds: an7a, storecapacities: an7a, staterootfieldcounts: an7a, staterootseedexprs: an7a, expropers: rn7a, exprlefts: rn7a, exprrights: rn7a, exprleafkinds: rn7a, exprleafstarts: rn7a, exprleafends: rn7a, exprleafroots: rn7a, exprleafslots: rn7a, exprleafindexexprs: rn7a, writenodes: rn7a, writeordinals: rn7a, writeroots: rn7a, writepathkinds: rn7a, writepathslots: rn7a, writeindexexprs: rn7a, writerhsexprs: rn7a, writeblocks: rn7a): e
|> if(e.dispatchcount == 1 and e.dispatchnodes[0] == 0 and e.failurecount == 1 and e.failurenodes[0] == 1 and e.failureclasses[0] == 2)
    | then |> std/io:print.ln("PASS EVAL-007 unresolved-reference-evaluation-failure node1-class2 dispatchcount=1")
    | else |> std/io:print.ln("RED EVAL-007 unresolved-reference-not-failed-honestly")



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
