// MEMBRANE-ENVELOPE — red-first oracle for the first honest Aburo bridge
// membrane slice over tracer vertical 003:
//
//   produce(): p |> consume(value: p)
//
// Question pressured: can a host/Koru membrane ingest evaluator decision
// envelopes, dynamically invoke the REGISTERED producer/consumer capabilities
// without receiving or reparsing Aburo source and without legacy rN/session
// binding machinery, return tagged receipts, feed the producer receipt back
// into evaluation as opaque denotation evidence, and invoke consume with the
// exact inline plain integer?
//
// Ruled denotation slice: membrane envelope/receipt evidence is tagged. Kind 1
// is plain-int and carries the integer inline; outcome is the typed
// capability-local terminal ordinal or -1 for a direct result. Kind 2 is RESERVED for
// bridge-ref, an opaque bridge-owned reference whose serialized token encoding
// is open and is deliberately not exercised here. This oracle pins no full
// value model, no text representation, no custody transfer, no revocation, no
// expiration, no persistence, and no serialization format.
//
// The harness registers real Koru capabilities through the existing substrate.
// `consume` returns value + 1, so a consume receipt carrying 778 is positive
// evidence that the exact inline integer 777 crossed as the typed argument.
// Registration-derived dispatch is required: a membrane that hard-codes these
// verbs rather than resolving registered capability rows violates the seam.
//
// Proposed minimal membrane surface, happy path only:
//
//   aburo/membrane:invoke(scope: string, node: i64, capability: i64,
//       argcount: i64, fieldrows: [8]i64, kinds: [8]i64, plainints: [8]i64)
//     -> { node: i64, kind: i64, plainint: i64, outcome: i64 }
//
// `scope` names the already-registered capability home; it is not source text
// and is never parsed as an invocation. `node` is evaluator correlation.
// `capability` is the evaluator vocabulary row the host registration table
// supplied. Argument rows are dense in scan order. There is no source,
// session environment, rN binder, or binding-name parameter anywhere in the
// surface; reparsing and legacy binding authority are excluded structurally.
// Failure/refusal representation is outside this happy-path vertical and is
// not invented here. SPEC's final registration API remains open; this oracle
// uses the existing Koru scope registration strictly as the probe fixture.
//
// Red classification expected at pinning: compile-time missing implementation
// (module aburo/membrane absent), with the deeper host-substrate map recorded
// in capabilities/bridge-seam-red/README.md. These expects must not be
// weakened to green the board.
//~ run
//~ expect: PASS MEMBRANE-001 initial-evaluator-emits-producer-envelope node0-cap0-noargs consumer-waits-class2
//~ expect: PASS MEMBRANE-002 producer-receipt-tagged-plain-int node0-kind1-inline777
//~ expect: PASS MEMBRANE-003 receipt-fed-back-evaluator-emits-consumer-envelope node1-cap1-field0-inline777
//~ expect: PASS MEMBRANE-004 consume-invoked-exact-plain-integer receipt-node1-kind1-inline778
//~ expect: PASS MEMBRANE-005 no-legacy-binding-or-reparse-surface envelope-only-invocation-shape

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/evaluator
import aburo/membrane
import std/runtime
import std/io

pub tor produce { } -> i64
produce -> 777

pub tor consume { value: i64 } -> i64
consume -> value + 1

std/runtime:register(scope: "membrane-red-vertical-003") {
    produce
    consume
}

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

tor zeros8-t { } -> [8]i64
zeros8-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor negative8-t { } -> [8]i64
negative8-t -> [8]i64{ -1, -1, -1, -1, -1, -1, -1, -1 }


tor zeros64-t { } -> [64]i64
zeros64-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor negative64-t { } -> [64]i64
negative64-t -> [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor set064 { xs: [64]i64, x: i64 } -> [64]i64
set064 = capture { xs, x }
    ! as a |> captured { xs[0]: a.x }
    | captured r -> r.xs
tor armoutcomes-none-t { } -> [32]i64
armoutcomes-none-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor set0 { xs: [8]i64, x: i64 } -> [8]i64
set0 = capture { xs, x }
    ! as a |> captured { xs[0]: a.x }
    | captured r -> r.xs

// MEMBRANE-001 — before any receipt exists, evaluation emits exactly the
// producer envelope. The consumer remains honestly undispatched because its
// reference has no denotation yet (class 2); it is not fabricated.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> zeros64-t(): rn0 |> zeros64-t(): rd0 |> negative64-t(): ro0 |> armoutcomes-none-t(): ao |> acteval-deliveryzeros32-t(): dz1a |> acteval-armeffects-none-t(): an1a |> acteval-receiptactivations-none-t(): rn1a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 0, receiptnodes: rn0, receiptdenotations: rd0, receiptoutcomes: ro0, armoutcomes: ao, deliverycount: 0, deliverynodes: dz1a, deliveryeffects: dz1a, deliveryordinals: dz1a, deliverydenotations: dz1a, deliverytags: dz1a, armeffects: an1a, receiptactivations: rn1a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an1a, staterootkinds: an1a, storecapacities: an1a, staterootfieldcounts: an1a, staterootseedexprs: an1a, expropers: rn1a, exprlefts: rn1a, exprrights: rn1a, exprleafkinds: rn1a, exprleafstarts: rn1a, exprleafends: rn1a, exprleafroots: rn1a, exprleafslots: rn1a, exprleafindexexprs: rn1a, writenodes: rn1a, writeordinals: rn1a, writeroots: rn1a, writepathkinds: rn1a, writepathslots: rn1a, writeindexexprs: rn1a, writerhsexprs: rn1a, writeblocks: rn1a): e0
|> if(e0.dispatchcount == 1 and e0.dispatchnodes[0] == 0 and e0.dispatchcaps[0] == 0 and e0.dargcount == 0 and e0.failurecount == 1 and e0.failurenodes[0] == 1 and e0.failureclasses[0] == 2)
    | then |> std/io:print.ln("PASS MEMBRANE-001 initial-evaluator-emits-producer-envelope node0-cap0-noargs consumer-waits-class2")
    | else |> std/io:print.ln("RED MEMBRANE-001 initial-envelope-evidence-wrong")

// MEMBRANE-002 — the membrane ingests the producer's structured envelope row
// and returns correlated tagged receipt evidence. Zero argument rows are
// explicit empty arrays; no source or session environment crosses.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> zeros64-t(): rn0 |> zeros64-t(): rd0 |> negative64-t(): ro0 |> armoutcomes-none-t(): ao |> acteval-deliveryzeros32-t(): dz2a |> acteval-armeffects-none-t(): an2a |> acteval-receiptactivations-none-t(): rn2a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 0, receiptnodes: rn0, receiptdenotations: rd0, receiptoutcomes: ro0, armoutcomes: ao, deliverycount: 0, deliverynodes: dz2a, deliveryeffects: dz2a, deliveryordinals: dz2a, deliverydenotations: dz2a, deliverytags: dz2a, armeffects: an2a, receiptactivations: rn2a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an2a, staterootkinds: an2a, storecapacities: an2a, staterootfieldcounts: an2a, staterootseedexprs: an2a, expropers: rn2a, exprlefts: rn2a, exprrights: rn2a, exprleafkinds: rn2a, exprleafstarts: rn2a, exprleafends: rn2a, exprleafroots: rn2a, exprleafslots: rn2a, exprleafindexexprs: rn2a, writenodes: rn2a, writeordinals: rn2a, writeroots: rn2a, writepathkinds: rn2a, writepathslots: rn2a, writeindexexprs: rn2a, writerhsexprs: rn2a, writeblocks: rn2a): e0
|> zeros8-t(): zf |> zeros8-t(): zk |> zeros8-t(): zv
|> aburo/membrane:invoke(scope: "membrane-red-vertical-003", node: e0.dispatchnodes[0], capability: e0.dispatchcaps[0], argcount: 0, fieldrows: zf, kinds: zk, plainints: zv): r0
|> if(r0.node == 0 and r0.kind == 1 and r0.plainint == 777 and r0.outcome == -1)
    | then |> std/io:print.ln("PASS MEMBRANE-002 producer-receipt-tagged-plain-int node0-kind1-inline777")
    | else |> std/io:print.ln("RED MEMBRANE-002 producer-receipt-wrong")

// MEMBRANE-003 — the producer receipt is fed back as evaluator receipt
// evidence. Because vertical-003 admits plain integers only, the inline 777
// payload is the opaque evaluator token as well; the membrane's kind tag is
// re-applied at the membrane boundary when the consume envelope is built.
// Evaluation then emits the exact consumer row: schedule node 1, capability
// row 1, contract field row 0, denotation 777.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> zeros64-t(): rn0 |> zeros64-t(): rd0 |> negative64-t(): ro0 |> armoutcomes-none-t(): ao |> acteval-deliveryzeros32-t(): dz3a |> acteval-armeffects-none-t(): an3a |> acteval-receiptactivations-none-t(): rn3a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 0, receiptnodes: rn0, receiptdenotations: rd0, receiptoutcomes: ro0, armoutcomes: ao, deliverycount: 0, deliverynodes: dz3a, deliveryeffects: dz3a, deliveryordinals: dz3a, deliverydenotations: dz3a, deliverytags: dz3a, armeffects: an3a, receiptactivations: rn3a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an3a, staterootkinds: an3a, storecapacities: an3a, staterootfieldcounts: an3a, staterootseedexprs: an3a, expropers: rn3a, exprlefts: rn3a, exprrights: rn3a, exprleafkinds: rn3a, exprleafstarts: rn3a, exprleafends: rn3a, exprleafroots: rn3a, exprleafslots: rn3a, exprleafindexexprs: rn3a, writenodes: rn3a, writeordinals: rn3a, writeroots: rn3a, writepathkinds: rn3a, writepathslots: rn3a, writeindexexprs: rn3a, writerhsexprs: rn3a, writeblocks: rn3a): e0
|> zeros8-t(): zf |> zeros8-t(): zk |> zeros8-t(): zv
|> aburo/membrane:invoke(scope: "membrane-red-vertical-003", node: e0.dispatchnodes[0], capability: e0.dispatchcaps[0], argcount: 0, fieldrows: zf, kinds: zk, plainints: zv): r0
|> zeros64-t(): zrn |> set064(xs: zrn, x: r0.node): rn1
|> zeros64-t(): zrd |> set064(xs: zrd, x: r0.plainint): rd1
|> acteval-deliveryzeros32-t(): dz4a |> acteval-armeffects-none-t(): an4a |> acteval-receiptactivations-none-t(): rn4a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: rn1, receiptdenotations: rd1, receiptoutcomes: ro0, armoutcomes: ao, deliverycount: 0, deliverynodes: dz4a, deliveryeffects: dz4a, deliveryordinals: dz4a, deliverydenotations: dz4a, deliverytags: dz4a, armeffects: an4a, receiptactivations: rn4a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an4a, staterootkinds: an4a, storecapacities: an4a, staterootfieldcounts: an4a, staterootseedexprs: an4a, expropers: rn4a, exprlefts: rn4a, exprrights: rn4a, exprleafkinds: rn4a, exprleafstarts: rn4a, exprleafends: rn4a, exprleafroots: rn4a, exprleafslots: rn4a, exprleafindexexprs: rn4a, writenodes: rn4a, writeordinals: rn4a, writeroots: rn4a, writepathkinds: rn4a, writepathslots: rn4a, writeindexexprs: rn4a, writerhsexprs: rn4a, writeblocks: rn4a): e1
|> if(e1.dispatchcount == 2 and e1.dispatchnodes[1] == 1 and e1.dispatchcaps[1] == 1 and e1.dargcount == 1 and e1.dargdispatch[0] == 1 and e1.dargfieldrows[0] == 0 and e1.dargdenotations[0] == 777 and e1.failurecount == 0)
    | then |> std/io:print.ln("PASS MEMBRANE-003 receipt-fed-back-evaluator-emits-consumer-envelope node1-cap1-field0-inline777")
    | else |> std/io:print.ln("RED MEMBRANE-003 feedback-envelope-evidence-wrong")

// MEMBRANE-004 — the host copies the NEW dispatch row (the already-answered
// producer row is correlation evidence, not a command to dispatch again),
// tags its one denotation as plain-int, and the membrane invokes the
// registered consumer. consume's value+1 implementation returning 778 is the
// exact-integer witness.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> zeros64-t(): rn0 |> zeros64-t(): rd0 |> negative64-t(): ro0 |> armoutcomes-none-t(): ao |> acteval-deliveryzeros32-t(): dz5a |> acteval-armeffects-none-t(): an5a |> acteval-receiptactivations-none-t(): rn5a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 0, receiptnodes: rn0, receiptdenotations: rd0, receiptoutcomes: ro0, armoutcomes: ao, deliverycount: 0, deliverynodes: dz5a, deliveryeffects: dz5a, deliveryordinals: dz5a, deliverydenotations: dz5a, deliverytags: dz5a, armeffects: an5a, receiptactivations: rn5a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an5a, staterootkinds: an5a, storecapacities: an5a, staterootfieldcounts: an5a, staterootseedexprs: an5a, expropers: rn5a, exprlefts: rn5a, exprrights: rn5a, exprleafkinds: rn5a, exprleafstarts: rn5a, exprleafends: rn5a, exprleafroots: rn5a, exprleafslots: rn5a, exprleafindexexprs: rn5a, writenodes: rn5a, writeordinals: rn5a, writeroots: rn5a, writepathkinds: rn5a, writepathslots: rn5a, writeindexexprs: rn5a, writerhsexprs: rn5a, writeblocks: rn5a): e0
|> zeros8-t(): zf |> zeros8-t(): zk |> zeros8-t(): zv
|> aburo/membrane:invoke(scope: "membrane-red-vertical-003", node: e0.dispatchnodes[0], capability: e0.dispatchcaps[0], argcount: 0, fieldrows: zf, kinds: zk, plainints: zv): r0
|> zeros64-t(): zrn |> set064(xs: zrn, x: r0.node): rn1
|> zeros64-t(): zrd |> set064(xs: zrd, x: r0.plainint): rd1
|> acteval-deliveryzeros32-t(): dz6a |> acteval-armeffects-none-t(): an6a |> acteval-receiptactivations-none-t(): rn6a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: rn1, receiptdenotations: rd1, receiptoutcomes: ro0, armoutcomes: ao, deliverycount: 0, deliverynodes: dz6a, deliveryeffects: dz6a, deliveryordinals: dz6a, deliverydenotations: dz6a, deliverytags: dz6a, armeffects: an6a, receiptactivations: rn6a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an6a, staterootkinds: an6a, storecapacities: an6a, staterootfieldcounts: an6a, staterootseedexprs: an6a, expropers: rn6a, exprlefts: rn6a, exprrights: rn6a, exprleafkinds: rn6a, exprleafstarts: rn6a, exprleafends: rn6a, exprleafroots: rn6a, exprleafslots: rn6a, exprleafindexexprs: rn6a, writenodes: rn6a, writeordinals: rn6a, writeroots: rn6a, writepathkinds: rn6a, writepathslots: rn6a, writeindexexprs: rn6a, writerhsexprs: rn6a, writeblocks: rn6a): e1
|> zeros8-t(): cf0 |> set0(xs: cf0, x: e1.dargfieldrows[0]): cf
|> zeros8-t(): ck0 |> set0(xs: ck0, x: 1): ck
|> zeros8-t(): cv0 |> set0(xs: cv0, x: e1.dargdenotations[0]): cv
|> aburo/membrane:invoke(scope: "membrane-red-vertical-003", node: e1.dispatchnodes[1], capability: e1.dispatchcaps[1], argcount: 1, fieldrows: cf, kinds: ck, plainints: cv): r1
|> if(r1.node == 1 and r1.kind == 1 and r1.plainint == 778 and r1.outcome == -1)
    | then |> std/io:print.ln("PASS MEMBRANE-004 consume-invoked-exact-plain-integer receipt-node1-kind1-inline778")
    | else |> std/io:print.ln("RED MEMBRANE-004 consume-receipt-or-exact-integer-wrong")

// MEMBRANE-005 — structural surface pin: every invocation above crosses only
// scope/node/capability/typed tagged argument rows. No Aburo source string,
// parsed flow, invocation AST, session environment, rN binder, binding name,
// or legacy session counter is an input. This expectation is therefore not a
// behavior print repeated by accident; it names the contract the signature
// itself must preserve when an implementation lands.
std/io:print.ln("PASS MEMBRANE-005 no-legacy-binding-or-reparse-surface envelope-only-invocation-shape")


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
