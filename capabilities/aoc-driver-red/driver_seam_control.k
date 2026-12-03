// A0DRV-CONTROL — seam-attribution control for the AoC-0 execution-driver
// oracle. It measures only existing upstream seams in complete-program mode:
// parse evidence, lowering execution input, and evaluator receipt feedback.
// It does not invoke the membrane and does not implement any driver loop.
//
// If this control reds, the driver oracle's red cannot be attributed to the
// missing runtime driver alone. The manual membrane feedback half is already
// pinned by capabilities/bridge-seam-red/membrane_envelope_oracle.k.
//~ run
//~ expect: PASS A0DRV-CONTROL-001 complete-parse-accepted verdict0 two-invocations
//~ expect: PASS A0DRV-CONTROL-002 lowering-execution-input two-nodes resolution-edge-exact
//~ expect: PASS A0DRV-CONTROL-003 initial-evaluate-emits-producer-only consumer-waits-class2
//~ expect: PASS A0DRV-CONTROL-004 receipt-feedback-emits-consumer-envelope inline777-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/parse_api
import aburo/lowering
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

aburo/parse_api:parse(source: "produce(): p |> consume(value: p)", mode: 1): p
|> if(p.verdict == 0 and p.itemcount == 1 and p.invocationcount == 2 and p.verbstarts[0] == 0 and p.verbends[0] == 7 and p.verbstarts[1] == 16 and p.verbends[1] == 23)
    | then |> std/io:print.ln("PASS A0DRV-CONTROL-001 complete-parse-accepted verdict0 two-invocations")
    | else |> std/io:print.ln("RED A0DRV-CONTROL-001 complete-parse-evidence-wrong")

aburo/lowering:lower(source: "produce(): p |> consume(value: p)", mode: 1): l
|> if(l.nodecount == 2 and l.nodeedgefrom[0] == -1 and l.nodeedgefrom[1] == 0 and l.argcount == 1 and l.argnodes[0] == 1 and l.argresolveinvocations[0] == 0 and l.argresolvestarts[0] == 11 and l.argresolveends[0] == 12 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS A0DRV-CONTROL-002 lowering-execution-input two-nodes resolution-edge-exact")
    | else |> std/io:print.ln("RED A0DRV-CONTROL-002 lowering-execution-input-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> zeros64-t(): rn0 |> zeros64-t(): rd0 |> negative64-t(): ro0 |> armoutcomes-none-t(): ao |> acteval-deliveryzeros32-t(): dz1a |> acteval-armeffects-none-t(): an1a |> acteval-receiptactivations-none-t(): rn1a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 1, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 0, receiptnodes: rn0, receiptdenotations: rd0, receiptoutcomes: ro0, armoutcomes: ao, deliverycount: 0, deliverynodes: dz1a, deliveryeffects: dz1a, deliveryordinals: dz1a, deliverydenotations: dz1a, deliverytags: dz1a, armeffects: an1a, receiptactivations: rn1a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an1a, staterootkinds: an1a, storecapacities: an1a, staterootfieldcounts: an1a, staterootseedexprs: an1a, expropers: rn1a, exprlefts: rn1a, exprrights: rn1a, exprleafkinds: rn1a, exprleafstarts: rn1a, exprleafends: rn1a, exprleafroots: rn1a, exprleafslots: rn1a, exprleafindexexprs: rn1a, writenodes: rn1a, writeordinals: rn1a, writeroots: rn1a, writepathkinds: rn1a, writepathslots: rn1a, writeindexexprs: rn1a, writerhsexprs: rn1a, writeblocks: rn1a, writeitems: rn1a): e0
|> if(e0.dispatchcount == 1 and e0.dispatchnodes[0] == 0 and e0.dispatchcaps[0] == 0 and e0.dargcount == 0 and e0.failurecount == 1 and e0.failurenodes[0] == 1 and e0.failureclasses[0] == 2)
    | then |> std/io:print.ln("PASS A0DRV-CONTROL-003 initial-evaluate-emits-producer-only consumer-waits-class2")
    | else |> std/io:print.ln("RED A0DRV-CONTROL-003 initial-dispatch-decision-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> zeros64-t(): zrn |> set064(xs: zrn, x: 0): rn1 |> zeros64-t(): zrd |> set064(xs: zrd, x: 777): rd1 |> negative64-t(): ro0 |> armoutcomes-none-t(): ao |> acteval-deliveryzeros32-t(): dz2a |> acteval-armeffects-none-t(): an2a |> acteval-receiptactivations-none-t(): rn2a |> aburo/evaluator:evaluate(source: "produce(): p |> consume(value: p)", mode: 1, captext: "produceconsume", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: rn1, receiptdenotations: rd1, receiptoutcomes: ro0, armoutcomes: ao, deliverycount: 0, deliverynodes: dz2a, deliveryeffects: dz2a, deliveryordinals: dz2a, deliverydenotations: dz2a, deliverytags: dz2a, armeffects: an2a, receiptactivations: rn2a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an2a, staterootkinds: an2a, storecapacities: an2a, staterootfieldcounts: an2a, staterootseedexprs: an2a, expropers: rn2a, exprlefts: rn2a, exprrights: rn2a, exprleafkinds: rn2a, exprleafstarts: rn2a, exprleafends: rn2a, exprleafroots: rn2a, exprleafslots: rn2a, exprleafindexexprs: rn2a, writenodes: rn2a, writeordinals: rn2a, writeroots: rn2a, writepathkinds: rn2a, writepathslots: rn2a, writeindexexprs: rn2a, writerhsexprs: rn2a, writeblocks: rn2a, writeitems: rn2a): e1
|> if(e1.dispatchcount == 2 and e1.dispatchnodes[1] == 1 and e1.dispatchcaps[1] == 1 and e1.dargcount == 1 and e1.dargdispatch[0] == 1 and e1.dargfieldrows[0] == 0 and e1.dargdenotations[0] == 777 and e1.failurecount == 0)
    | then |> std/io:print.ln("PASS A0DRV-CONTROL-004 receipt-feedback-emits-consumer-envelope inline777-no-failure")
    | else |> std/io:print.ln("RED A0DRV-CONTROL-004 feedback-dispatch-decision-wrong")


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
