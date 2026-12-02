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

tor receiptnodes-t { } -> [8]i64
receiptnodes-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptdenotations-t { } -> [8]i64
receiptdenotations-t -> [8]i64{ 777, 0, 0, 0, 0, 0, 0, 0 }

tor receiptoutcomes-direct-t { } -> [8]i64
receiptoutcomes-direct-t -> [8]i64{ -1, -1, -1, -1, -1, -1, -1, -1 }

tor armoutcomes-none-t { } -> [32]i64
armoutcomes-none-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9): e
|> if(e.dispatchcount == 2 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 1 and e.dispatchcaps[0] == 0 and e.dispatchcaps[1] == 1 and e.dispatchactivations[0] == -1 and e.dispatchactivations[1] == -1)
    | then |> std/io:print.ln("PASS EVAL-001 dispatch-order=2-envelopes capability-resolution=spelling-join produce=cap0 consume=cap1")
    | else |> std/io:print.ln("RED EVAL-001 wrong-dispatch-order-or-resolution")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9): e
|> if(e.dargcount == 1 and e.dargdispatch[0] == 1)
    | then |> std/io:print.ln("PASS EVAL-002 producer-envelope-empty-arguments no-darg-row-names-dispatch0")
    | else |> std/io:print.ln("RED EVAL-002 producer-envelope-not-empty")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9): e
|> if(e.bindcount == 1 and e.bindnodes[0] == 0 and e.bindnamestarts[0] == 11 and e.bindnameends[0] == 12 and e.binddenotations[0] == 777 and e.bindactivations[0] == -1)
    | then |> std/io:print.ln("PASS EVAL-003 binding-introduction=p@11..12 denotation=opaque-passthrough-777")
    | else |> std/io:print.ln("RED EVAL-003 binding-introduction-or-passthrough-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9): e
|> if(e.dargfieldrows[0] == 0 and e.dargdenotations[0] == 777)
    | then |> std/io:print.ln("PASS EVAL-004 consumer-argument-field=value-row0 denotation=777-resolution-edge-becomes-value-flow")
    | else |> std/io:print.ln("RED EVAL-004 consumer-argument-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9): e
|> if(e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-005 legal-tracer-no-failures failurecount=0")
    | else |> std/io:print.ln("RED EVAL-005 legal-tracer-failed")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> aburo/evaluator:evaluate(source: "produce(): p |> bogosity(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9): e
|> if(e.dispatchcount == 1 and e.dispatchnodes[0] == 0 and e.failurecount == 1 and e.failurenodes[0] == 1 and e.failureclasses[0] == 1 and e.failureactivations[0] == -1)
    | then |> std/io:print.ln("PASS EVAL-006 unknown-verb-evaluation-failure node1-class1 dispatchcount=1 item-local")
    | else |> std/io:print.ln("RED EVAL-006 unknown-verb-not-failed-honestly")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: q)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9): e
|> if(e.dispatchcount == 1 and e.dispatchnodes[0] == 0 and e.failurecount == 1 and e.failurenodes[0] == 1 and e.failureclasses[0] == 2)
    | then |> std/io:print.ln("PASS EVAL-007 unresolved-reference-evaluation-failure node1-class2 dispatchcount=1")
    | else |> std/io:print.ln("RED EVAL-007 unresolved-reference-not-failed-honestly")

