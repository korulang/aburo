// DEEP-EVAL — execution-red oracle for separable evaluator carriage of
// complete depth-2+ field-access segmentation.
//
// Question pressured: once lowering carries normalized access segments, does
// evaluation carry the same structural evidence into dispatch-decision input
// while rekeying each owner to the DISPATCH-ARGUMENT row? Dispatch-argument
// rows exist only for arguments on dispatched nodes, so failure/refusal
// compaction makes a blind copy of lowering owner rows measurably wrong.
// Segment rows carry owner, ordinal, exact source-global span, logical count,
// and explicit overflow only. They are composition evidence beside the opaque
// base token; they are not selected values and do not inspect one. The
// flattened direct-value denotation remains -1 on access rows. No field
// selection, value semantics, contract typing, custody, invocation, or bridge
// behavior is pinned or implied. The membrane remains downstream of these
// decision rows.
//
// Red classification measured before pinning (2026-12-02): none of
// dargaccesssegmentcount, dargaccesssegmentarguments,
// dargaccesssegmentordinals, dargaccesssegmentstarts,
// dargaccesssegmentends, or dargaccesssegmentoverflow exists in
// src/evaluator.k. The first red is therefore compile-time absence of the
// extended evaluator record schema, classified EVALUATOR API-DESIGN GAP /
// normalized segment-carriage schema gap. Parse input existence and Koru
// substrate expressibility are control-green. Lowering carriage is pinned
// separately by DEEP-LOWER; if that oracle remains red, semantic scoring here
// stays upstream-blocked after this surface exists rather than being relabeled
// an evaluator behavior failure. These expects must not be weakened to green
// the board.
//
// Harness validation 2026-12-02: a temporary canned source-length-
// discriminating stub in /tmp (not an evaluator implementation) drove all
// five assertions to PASS on golden records through retargeted oracle copies.
// Mutating depth-2 first-segment start 33→34 flipped exactly DEEP-EVAL-001
// RED with the other four unaffected. Stub, copies, and outputs are
// uncommitted scratch.
//
// Overflow ruling mirrors lowering over rows owned by surviving dispatch
// arguments: count is logical evidence before fixed-capacity clipping and
// overflow counts rows not representable. Silent clamping to 64/0 is wrong.
// Inputs do not combine overflow with failure compaction; those separable
// behaviors are pinned separately.
//
// Vocabulary context and receipts are execution-context data exactly as in
// evaluator_field_access_oracle.k, extended with a second producer receipt so
// the rekey probe can distinguish the second item's opaque base token 888.
//~ run
//~ expect: PASS DEEP-EVAL-001 depth2-segments-carried owner=darg0 ordinals=0,1 floor@33..38 x@39..40 base=777 no-selection
//~ expect: PASS DEEP-EVAL-002 depth3-recursive-order floor@33..38 x@39..40 y@41..42 count=3 overflow=0
//~ expect: PASS DEEP-EVAL-003 failure-compaction-rekeys-owner lowering-arg1-to-darg0 base=888 exact
//~ expect: PASS DEEP-EVAL-004 plain-reference-boundary denotation=777 segmentcount=0 overflow=0
//~ expect: PASS DEEP-EVAL-005 segment-overflow-explicit count=65 overflow=1 row63-ordinal63@159..160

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
receiptnodes-t -> [64]i64{ 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptdenotations-t { } -> [64]i64
receiptdenotations-t -> [64]i64{ 777, 888, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptoutcomes-direct-t { } -> [64]i64
receiptoutcomes-direct-t -> [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor armoutcomes-none-t { } -> [32]i64
armoutcomes-none-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

// DEEP-EVAL-001 — depth-2 composition crosses the decision record exactly:
// owner dispatch-argument row 0, ordinal/path-order spans, logical count 2,
// zero overflow, opaque base token 777, and no flattened selected value.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz1a |> acteval-armeffects-none-t(): an1a |> acteval-receiptactivations-none-t(): rn1a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p.floor.x)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 2, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz1a, deliveryeffects: dz1a, deliveryordinals: dz1a, deliverydenotations: dz1a, deliverytags: dz1a, armeffects: an1a, receiptactivations: rn1a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an1a, staterootkinds: an1a, storecapacities: an1a, staterootfieldcounts: an1a, staterootseedexprs: an1a, expropers: rn1a, exprlefts: rn1a, exprrights: rn1a, exprleafkinds: rn1a, exprleafstarts: rn1a, exprleafends: rn1a, exprleafroots: rn1a, exprleafslots: rn1a, exprleafindexexprs: rn1a, writenodes: rn1a, writeordinals: rn1a, writeroots: rn1a, writepathkinds: rn1a, writepathslots: rn1a, writeindexexprs: rn1a, writerhsexprs: rn1a, writeblocks: rn1a): e
|> if(e.dispatchcount == 2 and e.dargcount == 1 and e.failurecount == 0 and e.dargaccessbasedenotations[0] == 777 and e.dargdenotations[0] == -1 and e.dargaccessfieldcounts[0] == 2 and e.dargaccesssegmentcount == 2 and e.dargaccesssegmentoverflow == 0 and e.dargaccesssegmentarguments[0] == 0 and e.dargaccesssegmentordinals[0] == 0 and e.dargaccesssegmentstarts[0] == 33 and e.dargaccesssegmentends[0] == 38 and e.dargaccesssegmentarguments[1] == 0 and e.dargaccesssegmentordinals[1] == 1 and e.dargaccesssegmentstarts[1] == 39 and e.dargaccesssegmentends[1] == 40)
    | then |> std/io:print.ln("PASS DEEP-EVAL-001 depth2-segments-carried owner=darg0 ordinals=0,1 floor@33..38 x@39..40 base=777 no-selection")
    | else |> std/io:print.ln("RED DEEP-EVAL-001 depth2-segment-carriage-absent-or-wrong")

// DEEP-EVAL-002 — recursive tails cross completely at depth 3 in scan order.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz2a |> acteval-armeffects-none-t(): an2a |> acteval-receiptactivations-none-t(): rn2a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p.floor.x.y)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 2, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz2a, deliveryeffects: dz2a, deliveryordinals: dz2a, deliverydenotations: dz2a, deliverytags: dz2a, armeffects: an2a, receiptactivations: rn2a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an2a, staterootkinds: an2a, storecapacities: an2a, staterootfieldcounts: an2a, staterootseedexprs: an2a, expropers: rn2a, exprlefts: rn2a, exprrights: rn2a, exprleafkinds: rn2a, exprleafstarts: rn2a, exprleafends: rn2a, exprleafroots: rn2a, exprleafslots: rn2a, exprleafindexexprs: rn2a, writenodes: rn2a, writeordinals: rn2a, writeroots: rn2a, writepathkinds: rn2a, writepathslots: rn2a, writeindexexprs: rn2a, writerhsexprs: rn2a, writeblocks: rn2a): e
|> if(e.failurecount == 0 and e.dargaccesssegmentcount == 3 and e.dargaccesssegmentoverflow == 0 and e.dargaccesssegmentarguments[0] == 0 and e.dargaccesssegmentordinals[0] == 0 and e.dargaccesssegmentstarts[0] == 33 and e.dargaccesssegmentends[0] == 38 and e.dargaccesssegmentarguments[1] == 0 and e.dargaccesssegmentordinals[1] == 1 and e.dargaccesssegmentstarts[1] == 39 and e.dargaccesssegmentends[1] == 40 and e.dargaccesssegmentarguments[2] == 0 and e.dargaccesssegmentordinals[2] == 2 and e.dargaccesssegmentstarts[2] == 41 and e.dargaccesssegmentends[2] == 42)
    | then |> std/io:print.ln("PASS DEEP-EVAL-002 depth3-recursive-order floor@33..38 x@39..40 y@41..42 count=3 overflow=0")
    | else |> std/io:print.ln("RED DEEP-EVAL-002 depth3-recursive-carriage-wrong")

// DEEP-EVAL-003 — owner rekeying is faithful across evaluation failure
// compaction. The first item's consume fails unresolved-access class 2 and
// emits no dispatch-argument row. The second item is independent: producer
// node 2 receipt carries token 888, its consume emits the sole dispatch-
// argument row 0, and its access rows must rekey to owner 0. Copying a
// lowering owner row (1) is exactly wrong.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz3a |> acteval-armeffects-none-t(): an3a |> acteval-receiptactivations-none-t(): rn3a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: q.x.y)\nproduce(): p |> consume(value: p.floor.x)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 2, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz3a, deliveryeffects: dz3a, deliveryordinals: dz3a, deliverydenotations: dz3a, deliverytags: dz3a, armeffects: an3a, receiptactivations: rn3a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an3a, staterootkinds: an3a, storecapacities: an3a, staterootfieldcounts: an3a, staterootseedexprs: an3a, expropers: rn3a, exprlefts: rn3a, exprrights: rn3a, exprleafkinds: rn3a, exprleafstarts: rn3a, exprleafends: rn3a, exprleafroots: rn3a, exprleafslots: rn3a, exprleafindexexprs: rn3a, writenodes: rn3a, writeordinals: rn3a, writeroots: rn3a, writepathkinds: rn3a, writepathslots: rn3a, writeindexexprs: rn3a, writerhsexprs: rn3a, writeblocks: rn3a): e
|> if(e.dispatchcount == 3 and e.dispatchnodes[0] == 0 and e.dispatchnodes[1] == 2 and e.dispatchnodes[2] == 3 and e.failurecount == 1 and e.failurenodes[0] == 1 and e.failureclasses[0] == 2 and e.dargcount == 1 and e.dargdispatch[0] == 2 and e.dargaccessbasedenotations[0] == 888 and e.dargaccesssegmentcount == 2 and e.dargaccesssegmentoverflow == 0 and e.dargaccesssegmentarguments[0] == 0 and e.dargaccesssegmentordinals[0] == 0 and e.dargaccesssegmentstarts[0] == 71 and e.dargaccesssegmentends[0] == 76 and e.dargaccesssegmentarguments[1] == 0 and e.dargaccesssegmentordinals[1] == 1 and e.dargaccesssegmentstarts[1] == 77 and e.dargaccesssegmentends[1] == 78)
    | then |> std/io:print.ln("PASS DEEP-EVAL-003 failure-compaction-rekeys-owner lowering-arg1-to-darg0 base=888 exact")
    | else |> std/io:print.ln("RED DEEP-EVAL-003 owner-not-rekeyed-to-dispatch-argument-row")

// DEEP-EVAL-004 — plain references keep direct denotation flow and contribute
// zero segment rows with zero overflow; no phantom access composition appears.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz4a |> acteval-armeffects-none-t(): an4a |> acteval-receiptactivations-none-t(): rn4a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 2, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz4a, deliveryeffects: dz4a, deliveryordinals: dz4a, deliverydenotations: dz4a, deliverytags: dz4a, armeffects: an4a, receiptactivations: rn4a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an4a, staterootkinds: an4a, storecapacities: an4a, staterootfieldcounts: an4a, staterootseedexprs: an4a, expropers: rn4a, exprlefts: rn4a, exprrights: rn4a, exprleafkinds: rn4a, exprleafstarts: rn4a, exprleafends: rn4a, exprleafroots: rn4a, exprleafslots: rn4a, exprleafindexexprs: rn4a, writenodes: rn4a, writeordinals: rn4a, writeroots: rn4a, writepathkinds: rn4a, writepathslots: rn4a, writeindexexprs: rn4a, writerhsexprs: rn4a, writeblocks: rn4a): e
|> if(e.failurecount == 0 and e.dargdenotations[0] == 777 and e.dargaccesssegmentcount == 0 and e.dargaccesssegmentoverflow == 0)
    | then |> std/io:print.ln("PASS DEEP-EVAL-004 plain-reference-boundary denotation=777 segmentcount=0 overflow=0")
    | else |> std/io:print.ln("RED DEEP-EVAL-004 plain-reference-boundary-broken")

// DEEP-EVAL-005 — overflow survives as explicit structural evidence beside
// the opaque base token. No clamp to 64/0 and no selection is licensed by the
// carriage of complete in-capacity prefix rows.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> receiptnodes-t(): v6 |> receiptdenotations-t(): v7 |> receiptoutcomes-direct-t(): v8 |> armoutcomes-none-t(): v9 |> acteval-deliveryzeros32-t(): dz5a |> acteval-armeffects-none-t(): an5a |> acteval-receiptactivations-none-t(): rn5a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x)", mode: 0, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 2, receiptnodes: v6, receiptdenotations: v7, receiptoutcomes: v8, armoutcomes: v9, deliverycount: 0, deliverynodes: dz5a, deliveryeffects: dz5a, deliveryordinals: dz5a, deliverydenotations: dz5a, deliverytags: dz5a, armeffects: an5a, receiptactivations: rn5a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an5a, staterootkinds: an5a, storecapacities: an5a, staterootfieldcounts: an5a, staterootseedexprs: an5a, expropers: rn5a, exprlefts: rn5a, exprrights: rn5a, exprleafkinds: rn5a, exprleafstarts: rn5a, exprleafends: rn5a, exprleafroots: rn5a, exprleafslots: rn5a, exprleafindexexprs: rn5a, writenodes: rn5a, writeordinals: rn5a, writeroots: rn5a, writepathkinds: rn5a, writepathslots: rn5a, writeindexexprs: rn5a, writerhsexprs: rn5a, writeblocks: rn5a): e
|> if(e.failurecount == 0 and e.dargaccessbasedenotations[0] == 777 and e.dargdenotations[0] == -1 and e.dargaccessfieldcounts[0] == 65 and e.dargaccesssegmentcount == 65 and e.dargaccesssegmentoverflow == 1 and e.dargaccesssegmentarguments[63] == 0 and e.dargaccesssegmentordinals[63] == 63 and e.dargaccesssegmentstarts[63] == 159 and e.dargaccesssegmentends[63] == 160)
    | then |> std/io:print.ln("PASS DEEP-EVAL-005 segment-overflow-explicit count=65 overflow=1 row63-ordinal63@159..160")
    | else |> std/io:print.ln("RED DEEP-EVAL-005 segment-overflow-clamped-or-wrong")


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
