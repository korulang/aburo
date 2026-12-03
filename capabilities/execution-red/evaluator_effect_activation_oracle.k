// EVALUATOR-EFFECT-ACTIVATION — red-first execution-red oracle for repeated
// activation of the canonical multi-line mixed protocol (SPEC §8.2):
//
//   input-lines()
//   ! line l |> consume-line(value: l): c |> count-line(value: c)
//   | done n |> finish-lines(value: n)
//
// Question pressured: can evaluation represent repeated activation of one
// static effect-handler chain across ordered abstract delivery rows, rather
// than treating the handler as a static schedule node fired at most once?
// The input rows are integers only: producer node, abstract effect identity,
// sequence ordinal, opaque payload denotation, and abstract payload tag. The
// oracle also pressures activation/generation-keyed dispatch, binding, and
// failure evidence; exact payload resolution; ordered per-delivery handler
// chains; suppression of nonmatching effect arms (including latent failures);
// zero-delivery terminal done routing; and item-local failure isolation.
//
// Deliberately outside this lane: file input, text values, membrane transport,
// callbacks, pull/step protocol, capture, arithmetic, AoC puzzle logic,
// effect spelling/contract joins, cancellation/budget policy, custody, public
// correlation-key format, and final public failure vocabulary. Existing
// integer failure classes are oracle-internal encodings only. Activation keys
// are dense evaluator-local evidence keys, deliberately distinct from the
// producer sequence ordinals 10/11; no runtime or observability key schema is
// invented here.
//
// Minimal abstract surface pressured:
//   inputs  deliverycount/deliverynodes/deliveryeffects/deliveryordinals/
//           deliverydenotations/deliverytags, armeffects indexed by lowering
//           arm row, and receiptactivations parallel to receipt rows
//   outputs activationcount plus activation node/effect/ordinal/key/arm/
//           denotation/tag rows, with parallel generation keys on dispatch,
//           binding, and failure rows
//
// Structural red measured at pinning: first diagnostic PARSE006 unknown
// parameter `deliverycount` at this file's first evaluate call; the same surface
// rejects every other delivery/effect/receipt-activation input. src/evaluator.k
// is also structurally static-node-only, not merely missing columns: receipt-for joins only the FIRST receipt row by schedule node;
// bind-for likewise keys denotations only by static introducing node;
// dispatch, binding, and failure rows have no activation/generation column;
// outcome routing is the only arm protocol represented. Duplicate receipts
// for repeated activations of one handler node are therefore indistinguishable
// and a second activation of the same static node cannot honestly carry its
// own payload environment. This is not a missing-field-only gap and must not
// be hacked around by overloading ordinals or rewriting source shape.
// Lowering evidence sufficiency and substrate expressibility are controlled
// in evaluator_effect_activation_lowering_control.k and
// evaluator_effect_activation_shape_control.k. These expects must not be
// weakened to green the board.
//~ run
//~ expect: PASS EVAL-EFFECT-001 repeated-line-activation-rows two-deliveries keys0,1 ordinals10,11 exact-payloads
//~ expect: PASS EVAL-EFFECT-002 ordered-handler-chain-dispatch nodes=0,1,2,1,2,3 activation-keys exact-generation-binding-flow
//~ expect: PASS EVAL-EFFECT-003 nonmatching-effect-arm-suppressed latent-noise-failure-invisible
//~ expect: PASS EVAL-EFFECT-004 zero-delivery-terminal-done activationcount0 done-arm-routes
//~ expect: PASS EVAL-EFFECT-005 activation-failure-item-local failure-key0 sibling-marker-dispatches

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/evaluator
import std/io

tor capnamestarts-t { } -> [8]i64
capnamestarts-t -> [8]i64{ 0, 11, 23, 33, 45, 57, 0, 0 }

tor capnameends-t { } -> [8]i64
capnameends-t -> [8]i64{ 11, 23, 33, 45, 57, 63, 0, 0 }

tor capfieldbase-t { } -> [8]i64
capfieldbase-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor capfieldcounts-t { } -> [8]i64
capfieldcounts-t -> [8]i64{ 0, 1, 1, 1, 1, 0, 0, 0 }

tor fieldnamestarts-t { } -> [8]i64
fieldnamestarts-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor fieldnameends-t { } -> [8]i64
fieldnameends-t -> [8]i64{ 5, 0, 0, 0, 0, 0, 0, 0 }

tor line-deliverynodes-t { } -> [32]i64
line-deliverynodes-t -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor line-deliveryeffects-t { } -> [32]i64
line-deliveryeffects-t -> [32]i64{ 42, 42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor line-deliveryordinals-t { } -> [32]i64
line-deliveryordinals-t -> [32]i64{ 10, 11, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor line-deliverydenotations-t { } -> [32]i64
line-deliverydenotations-t -> [32]i64{ 701, 702, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor line-deliverytags-t { } -> [32]i64
line-deliverytags-t -> [32]i64{ 61, 61, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptnodes-chain-t { } -> [64]i64
receiptnodes-chain-t -> [64]i64{ 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptdenotations-chain-t { } -> [64]i64
receiptdenotations-chain-t -> [64]i64{ 801, 802, 900, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptoutcomes-chain-t { } -> [64]i64
receiptoutcomes-chain-t -> [64]i64{ -1, -1, 90, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptactivations-chain-t { } -> [64]i64
receiptactivations-chain-t -> [64]i64{ 0, 1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptnodes-done-t { } -> [64]i64
receiptnodes-done-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptdenotations-done-t { } -> [64]i64
receiptdenotations-done-t -> [64]i64{ 900, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptoutcomes-done-t { } -> [64]i64
receiptoutcomes-done-t -> [64]i64{ 90, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptactivations-done-t { } -> [64]i64
receiptactivations-done-t -> [64]i64{ -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor armeffects-canonical-t { } -> [32]i64
armeffects-canonical-t -> [32]i64{ 42, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor armeffects-multi-t { } -> [32]i64
armeffects-multi-t -> [32]i64{ 42, 43, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor armoutcomes-canonical-t { } -> [32]i64
armoutcomes-canonical-t -> [32]i64{ -1, 90, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor armoutcomes-multi-t { } -> [32]i64
armoutcomes-multi-t -> [32]i64{ -1, -1, 90, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

// EVAL-EFFECT-001 — two ordered line deliveries activate the same static
// effect arm twice. Activation rows preserve producer node 0, abstract effect
// identity 42, producer sequence ordinals 10/11, evaluator-local generation
// keys 0/1, matched lowering arm row 0, and exact payload denotation/tag rows.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> line-deliverynodes-t(): v6 |> line-deliveryeffects-t(): v7 |> line-deliveryordinals-t(): v8 |> line-deliverydenotations-t(): v9 |> line-deliverytags-t(): v10 |> receiptnodes-chain-t(): v11 |> receiptdenotations-chain-t(): v12 |> receiptoutcomes-chain-t(): v13 |> receiptactivations-chain-t(): v14 |> armeffects-canonical-t(): v15 |> armoutcomes-canonical-t(): v16 |> aburo/evaluator:evaluate(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", mode: 0, captext: "input-linesconsume-linecount-lineignore-noisefinish-linesmarker", capcount: 6, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 3, receiptnodes: v11, receiptdenotations: v12, receiptoutcomes: v13, armoutcomes: v16, deliverycount: 2, deliverynodes: v6, deliveryeffects: v7, deliveryordinals: v8, deliverydenotations: v9, deliverytags: v10, armeffects: v15, receiptactivations: v14, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: v15, staterootkinds: v15, storecapacities: v15, staterootfieldcounts: v15, staterootseedexprs: v15, expropers: v14, exprlefts: v14, exprrights: v14, exprleafkinds: v14, exprleafstarts: v14, exprleafends: v14, exprleafroots: v14, exprleafslots: v14, exprleafindexexprs: v14, writenodes: v14, writeordinals: v14, writeroots: v14, writepathkinds: v14, writepathslots: v14, writeindexexprs: v14, writerhsexprs: v14, writeblocks: v14): e
|> if(e.activationcount == 2 and e.activationnodes[0] == 0 and e.activationnodes[1] == 0 and e.activationeffects[0] == 42 and e.activationeffects[1] == 42 and e.activationordinals[0] == 10 and e.activationordinals[1] == 11 and e.activationkeys[0] == 0 and e.activationkeys[1] == 1 and e.activationarms[0] == 0 and e.activationarms[1] == 0 and e.activationdenotations[0] == 701 and e.activationdenotations[1] == 702 and e.activationtags[0] == 61 and e.activationtags[1] == 61)
    | then |> std/io:print.ln("PASS EVAL-EFFECT-001 repeated-line-activation-rows two-deliveries keys0,1 ordinals10,11 exact-payloads")
    | else |> std/io:print.ln("RED EVAL-EFFECT-001 wrong-repeated-activation-rows")

// EVAL-EFFECT-002 — each delivery runs the handler chain in delivery order:
// root once, consume/count for generation 0, consume/count for generation 1,
// then the terminal done body. The first consume argument carries the exact
// delivery payload; each count argument carries the receipt denotation keyed
// to the SAME activation, never the first static-node receipt twice. Binding,
// dispatch, outcome, and failure evidence therefore need generation keys.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> line-deliverynodes-t(): v6 |> line-deliveryeffects-t(): v7 |> line-deliveryordinals-t(): v8 |> line-deliverydenotations-t(): v9 |> line-deliverytags-t(): v10 |> receiptnodes-chain-t(): v11 |> receiptdenotations-chain-t(): v12 |> receiptoutcomes-chain-t(): v13 |> receiptactivations-chain-t(): v14 |> armeffects-canonical-t(): v15 |> armoutcomes-canonical-t(): v16 |> aburo/evaluator:evaluate(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", mode: 0, captext: "input-linesconsume-linecount-lineignore-noisefinish-linesmarker", capcount: 6, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 3, receiptnodes: v11, receiptdenotations: v12, receiptoutcomes: v13, armoutcomes: v16, deliverycount: 2, deliverynodes: v6, deliveryeffects: v7, deliveryordinals: v8, deliverydenotations: v9, deliverytags: v10, armeffects: v15, receiptactivations: v14, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: v15, staterootkinds: v15, storecapacities: v15, staterootfieldcounts: v15, staterootseedexprs: v15, expropers: v14, exprlefts: v14, exprrights: v14, exprleafkinds: v14, exprleafstarts: v14, exprleafends: v14, exprleafroots: v14, exprleafslots: v14, exprleafindexexprs: v14, writenodes: v14, writeordinals: v14, writeroots: v14, writepathkinds: v14, writepathslots: v14, writeindexexprs: v14, writerhsexprs: v14, writeblocks: v14): e
|> if(e.dispatchcount == 6 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 1 and e.dispatchnodes[2] == 2 and e.dispatchnodes[3] == 1 and e.dispatchnodes[4] == 2 and e.dispatchnodes[5] == 3 and e.dispatchcaps[0] == 0 and e.dispatchcaps[1] == 1 and e.dispatchcaps[2] == 2 and e.dispatchcaps[3] == 1 and e.dispatchcaps[4] == 2 and e.dispatchcaps[5] == 4 and e.dispatchactivations[0] == -1 and e.dispatchactivations[1] == 0 and e.dispatchactivations[2] == 0 and e.dispatchactivations[3] == 1 and e.dispatchactivations[4] == 1 and e.dispatchactivations[5] == -1 and e.dargcount == 5 and e.dargdispatch[0] == 1 and e.dargdispatch[1] == 2 and e.dargdispatch[2] == 3 and e.dargdispatch[3] == 4 and e.dargdispatch[4] == 5 and e.dargdenotations[0] == 701 and e.dargdenotations[1] == 801 and e.dargdenotations[2] == 702 and e.dargdenotations[3] == 802 and e.dargdenotations[4] == 900 and e.bindcount == 2 and e.bindnodes[0] == 1 and e.bindnodes[1] == 1 and e.binddenotations[0] == 801 and e.binddenotations[1] == 802 and e.bindactivations[0] == 0 and e.bindactivations[1] == 1 and e.outcomecount == 1 and e.outcomenodes[0] == 0 and e.outcomeidentities[0] == 90 and e.outcomearms[0] == 1 and e.outcomedenotations[0] == 900 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-EFFECT-002 ordered-handler-chain-dispatch nodes=0,1,2,1,2,3 activation-keys exact-generation-binding-flow")
    | else |> std/io:print.ln("RED EVAL-EFFECT-002 wrong-order-payload-or-generation-flow")

// EVAL-EFFECT-003 — a line delivery does not activate the sibling noise arm.
// The noise body uses an unavailable verb deliberately: if nonmatching arms
// are scanned as static work, a latent class-1 failure leaks. Correct routing
// suppresses both its dispatch and that failure while the matching line chain
// still activates twice.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> line-deliverynodes-t(): v6 |> line-deliveryeffects-t(): v7 |> line-deliveryordinals-t(): v8 |> line-deliverydenotations-t(): v9 |> line-deliverytags-t(): v10 |> receiptnodes-chain-t(): v11 |> receiptdenotations-chain-t(): v12 |> receiptoutcomes-chain-t(): v13 |> receiptactivations-chain-t(): v14 |> armeffects-multi-t(): v15 |> armoutcomes-multi-t(): v16 |> aburo/evaluator:evaluate(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n! noise x |> bogus-noise(value: x)\n| done n |> finish-lines(value: n)", mode: 0, captext: "input-linesconsume-linecount-lineignore-noisefinish-linesmarker", capcount: 6, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 3, receiptnodes: v11, receiptdenotations: v12, receiptoutcomes: v13, armoutcomes: v16, deliverycount: 2, deliverynodes: v6, deliveryeffects: v7, deliveryordinals: v8, deliverydenotations: v9, deliverytags: v10, armeffects: v15, receiptactivations: v14, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: v15, staterootkinds: v15, storecapacities: v15, staterootfieldcounts: v15, staterootseedexprs: v15, expropers: v14, exprlefts: v14, exprrights: v14, exprleafkinds: v14, exprleafstarts: v14, exprleafends: v14, exprleafroots: v14, exprleafslots: v14, exprleafindexexprs: v14, writenodes: v14, writeordinals: v14, writeroots: v14, writepathkinds: v14, writepathslots: v14, writeindexexprs: v14, writerhsexprs: v14, writeblocks: v14): e
|> if(e.activationcount == 2 and e.activationarms[0] == 0 and e.activationarms[1] == 0 and e.dispatchcount == 6 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 1 and e.dispatchnodes[2] == 2 and e.dispatchnodes[3] == 1 and e.dispatchnodes[4] == 2 and e.dispatchnodes[5] == 4 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-EFFECT-003 nonmatching-effect-arm-suppressed latent-noise-failure-invisible")
    | else |> std/io:print.ln("RED EVAL-EFFECT-003 nonmatching-effect-arm-leaked")

// EVAL-EFFECT-004 — zero line deliveries produce zero activation rows, but the
// terminal done receipt still routes exactly once through the terminal arm.
// This pins the 0..N effect protocol boundary without inventing pull/step or
// cancellation machinery.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> line-deliverynodes-t(): v6 |> line-deliveryeffects-t(): v7 |> line-deliveryordinals-t(): v8 |> line-deliverydenotations-t(): v9 |> line-deliverytags-t(): v10 |> receiptnodes-done-t(): v11 |> receiptdenotations-done-t(): v12 |> receiptoutcomes-done-t(): v13 |> receiptactivations-done-t(): v14 |> armeffects-canonical-t(): v15 |> armoutcomes-canonical-t(): v16 |> aburo/evaluator:evaluate(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", mode: 0, captext: "input-linesconsume-linecount-lineignore-noisefinish-linesmarker", capcount: 6, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v11, receiptdenotations: v12, receiptoutcomes: v13, armoutcomes: v16, deliverycount: 0, deliverynodes: v6, deliveryeffects: v7, deliveryordinals: v8, deliverydenotations: v9, deliverytags: v10, armeffects: v15, receiptactivations: v14, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: v15, staterootkinds: v15, storecapacities: v15, staterootfieldcounts: v15, staterootseedexprs: v15, expropers: v14, exprlefts: v14, exprrights: v14, exprleafkinds: v14, exprleafstarts: v14, exprleafends: v14, exprleafroots: v14, exprleafslots: v14, exprleafindexexprs: v14, writenodes: v14, writeordinals: v14, writeroots: v14, writepathkinds: v14, writepathslots: v14, writeindexexprs: v14, writerhsexprs: v14, writeblocks: v14): e
|> if(e.activationcount == 0 and e.dispatchcount == 2 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 3 and e.dispatchactivations[0] == -1 and e.dispatchactivations[1] == -1 and e.outcomecount == 1 and e.outcomenodes[0] == 0 and e.outcomeidentities[0] == 90 and e.outcomearms[0] == 1 and e.outcomedenotations[0] == 900 and e.dargcount == 1 and e.dargdenotations[0] == 900 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-EFFECT-004 zero-delivery-terminal-done activationcount0 done-arm-routes")
    | else |> std/io:print.ln("RED EVAL-EFFECT-004 zero-delivery-terminal-done-wrong")

// EVAL-EFFECT-005 — an activation-local failure is keyed to its generation and
// remains item-local. The unavailable bogus-consume handler neither dispatches
// nor allows its in-item chain/terminal body to continue as successful work;
// the sibling marker item still dispatches. Class integer 1 is the existing
// oracle-internal unknown-verb encoding, not final public vocabulary.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> line-deliverynodes-t(): v6 |> line-deliveryeffects-t(): v7 |> line-deliveryordinals-t(): v8 |> line-deliverydenotations-t(): v9 |> line-deliverytags-t(): v10 |> receiptnodes-done-t(): v11 |> receiptdenotations-done-t(): v12 |> receiptoutcomes-done-t(): v13 |> receiptactivations-done-t(): v14 |> armeffects-canonical-t(): v15 |> armoutcomes-canonical-t(): v16 |> aburo/evaluator:evaluate(source: "input-lines()\n! line l |> bogus-consume(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)\nmarker()", mode: 0, captext: "input-linesconsume-linecount-lineignore-noisefinish-linesmarker", capcount: 6, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v11, receiptdenotations: v12, receiptoutcomes: v13, armoutcomes: v16, deliverycount: 1, deliverynodes: v6, deliveryeffects: v7, deliveryordinals: v8, deliverydenotations: v9, deliverytags: v10, armeffects: v15, receiptactivations: v14, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: v15, staterootkinds: v15, storecapacities: v15, staterootfieldcounts: v15, staterootseedexprs: v15, expropers: v14, exprlefts: v14, exprrights: v14, exprleafkinds: v14, exprleafstarts: v14, exprleafends: v14, exprleafroots: v14, exprleafslots: v14, exprleafindexexprs: v14, writenodes: v14, writeordinals: v14, writeroots: v14, writepathkinds: v14, writepathslots: v14, writeindexexprs: v14, writerhsexprs: v14, writeblocks: v14): e
|> if(e.activationcount == 1 and e.activationkeys[0] == 0 and e.dispatchcount == 2 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 4 and e.dispatchcaps[0] == 0 and e.dispatchcaps[1] == 5 and e.failurecount == 1 and e.failurenodes[0] == 1 and e.failureclasses[0] == 1 and e.failureactivations[0] == 0)
    | then |> std/io:print.ln("PASS EVAL-EFFECT-005 activation-failure-item-local failure-key0 sibling-marker-dispatches")
    | else |> std/io:print.ln("RED EVAL-EFFECT-005 failure-key-or-item-isolation-wrong")
