// EVAL-PLAIN-INT — evaluator/lowering carriage for plain integer literal
// arguments. Lowering must preserve the parse-projected kind-2 literal rows
// and exact value spans; evaluation must interpret only those exact digit
// spans as inline plain integers. Dispatch rows are tagged kind 1 for the
// membrane value plane and carry the integer as their denotation. Binding
// references remain a separate failure domain: an unknown reference still
// fails class 2, while a literal needs no receipt or introducing binding.
//~ run
//~ expect: PASS EVAL-INT-001 lowering-single kind2 value=777@15..18 reference-resolution-absent
//~ expect: PASS EVAL-INT-002 evaluator-single-inline777 darg-kind1-denotation777-no-failure
//~ expect: PASS EVAL-INT-003 evaluator-multi-inline1,2 rows-ordered fieldrows0,1 kinds1,1
//~ expect: PASS EVAL-INT-004 failure-separation literal-dispatches missing-reference-class2

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import aburo/evaluator
import std/io

tor capnamestarts-t { } -> [8]i64
capnamestarts-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }
tor capnameends-t { } -> [8]i64
capnameends-t -> [8]i64{ 7, 0, 0, 0, 0, 0, 0, 0 }
tor capfieldbase-t { } -> [8]i64
capfieldbase-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }
tor onefield-t { } -> [8]i64
onefield-t -> [8]i64{ 1, 0, 0, 0, 0, 0, 0, 0 }
tor twofields-t { } -> [8]i64
twofields-t -> [8]i64{ 2, 0, 0, 0, 0, 0, 0, 0 }
tor fieldnamestarts-t { } -> [8]i64
fieldnamestarts-t -> [8]i64{ 0, 1, 0, 0, 0, 0, 0, 0 }
tor fieldnameends-t { } -> [8]i64
fieldnameends-t -> [8]i64{ 1, 2, 0, 0, 0, 0, 0, 0 }
tor valuefieldstarts-t { } -> [8]i64
valuefieldstarts-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }
tor valuefieldends-t { } -> [8]i64
valuefieldends-t -> [8]i64{ 5, 0, 0, 0, 0, 0, 0, 0 }
tor zeros8-t { } -> [8]i64
zeros8-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }
tor negative8-t { } -> [8]i64
negative8-t -> [8]i64{ -1, -1, -1, -1, -1, -1, -1, -1 }
tor armoutcomes-none-t { } -> [32]i64
armoutcomes-none-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }


tor zeros64-t { } -> [64]i64
zeros64-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor negative64-t { } -> [64]i64
negative64-t -> [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor set064 { xs: [64]i64, x: i64 } -> [64]i64
set064 = capture { xs, x }
    ! as a |> captured { xs[0]: a.x }
    | captured r -> r.xs
aburo/lowering:lower(source: "consume(value: 777)", mode: 0): l
|> if(l.nodecount == 1 and l.argcount == 1 and l.argnodes[0] == 0 and l.argvaluekinds[0] == 2 and l.argvaluestarts[0] == 15 and l.argvalueends[0] == 18 and l.argresolveinvocations[0] == -1 and l.argresolvestarts[0] == -1 and l.argresolveends[0] == -1)
    | then |> std/io:print.ln("PASS EVAL-INT-001 lowering-single kind2 value=777@15..18 reference-resolution-absent")
    | else |> std/io:print.ln("RED EVAL-INT-001 lowering-single-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> onefield-t(): v3 |> valuefieldstarts-t(): v4 |> valuefieldends-t(): v5 |> zeros64-t(): rn |> zeros64-t(): rd |> negative64-t(): ro |> armoutcomes-none-t(): ao |> acteval-deliveryzeros32-t(): dz1a |> acteval-armeffects-none-t(): an1a |> acteval-receiptactivations-none-t(): rn1a |> aburo/evaluator:evaluate(source: "consume(value: 777)", mode: 0, captext: "consume", capcount: 1, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 0, receiptnodes: rn, receiptdenotations: rd, receiptoutcomes: ro, armoutcomes: ao, deliverycount: 0, deliverynodes: dz1a, deliveryeffects: dz1a, deliveryordinals: dz1a, deliverydenotations: dz1a, deliverytags: dz1a, armeffects: an1a, receiptactivations: rn1a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an1a, staterootkinds: an1a, storecapacities: an1a, staterootfieldcounts: an1a, staterootseedexprs: an1a, expropers: rn1a, exprlefts: rn1a, exprrights: rn1a, exprleafkinds: rn1a, exprleafstarts: rn1a, exprleafends: rn1a, exprleafroots: rn1a, exprleafslots: rn1a, exprleafindexexprs: rn1a, writenodes: rn1a, writeordinals: rn1a, writeroots: rn1a, writepathkinds: rn1a, writepathslots: rn1a, writeindexexprs: rn1a, writerhsexprs: rn1a, writeblocks: rn1a): e
|> if(e.dispatchcount == 1 and e.dargcount == 1 and e.dargdispatch[0] == 0 and e.dargfieldrows[0] == 0 and e.dargkinds[0] == 1 and e.dargdenotations[0] == 777 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-INT-002 evaluator-single-inline777 darg-kind1-denotation777-no-failure")
    | else |> std/io:print.ln("RED EVAL-INT-002 evaluator-single-inline777-wrong")

// capfieldtext is "ab": a is global field row 0, b row 1.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> twofields-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> zeros64-t(): rn |> zeros64-t(): rd |> negative64-t(): ro |> armoutcomes-none-t(): ao |> acteval-deliveryzeros32-t(): dz2a |> acteval-armeffects-none-t(): an2a |> acteval-receiptactivations-none-t(): rn2a |> aburo/evaluator:evaluate(source: "consume(a: 1, b: 2)", mode: 0, captext: "consume", capcount: 1, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "ab", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 0, receiptnodes: rn, receiptdenotations: rd, receiptoutcomes: ro, armoutcomes: ao, deliverycount: 0, deliverynodes: dz2a, deliveryeffects: dz2a, deliveryordinals: dz2a, deliverydenotations: dz2a, deliverytags: dz2a, armeffects: an2a, receiptactivations: rn2a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an2a, staterootkinds: an2a, storecapacities: an2a, staterootfieldcounts: an2a, staterootseedexprs: an2a, expropers: rn2a, exprlefts: rn2a, exprrights: rn2a, exprleafkinds: rn2a, exprleafstarts: rn2a, exprleafends: rn2a, exprleafroots: rn2a, exprleafslots: rn2a, exprleafindexexprs: rn2a, writenodes: rn2a, writeordinals: rn2a, writeroots: rn2a, writepathkinds: rn2a, writepathslots: rn2a, writeindexexprs: rn2a, writerhsexprs: rn2a, writeblocks: rn2a): e
|> if(e.dispatchcount == 1 and e.dargcount == 2 and e.dargdispatch[0] == 0 and e.dargdispatch[1] == 0 and e.dargfieldrows[0] == 0 and e.dargfieldrows[1] == 1 and e.dargkinds[0] == 1 and e.dargkinds[1] == 1 and e.dargdenotations[0] == 1 and e.dargdenotations[1] == 2 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-INT-003 evaluator-multi-inline1,2 rows-ordered fieldrows0,1 kinds1,1")
    | else |> std/io:print.ln("RED EVAL-INT-003 evaluator-multi-inline-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> onefield-t(): v3 |> valuefieldstarts-t(): v4 |> valuefieldends-t(): v5 |> zeros64-t(): rn |> zeros64-t(): rd |> negative64-t(): ro |> armoutcomes-none-t(): ao |> acteval-deliveryzeros32-t(): dz3a |> acteval-armeffects-none-t(): an3a |> acteval-receiptactivations-none-t(): rn3a |> aburo/evaluator:evaluate(source: "consume(value: missing)", mode: 0, captext: "consume", capcount: 1, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 0, receiptnodes: rn, receiptdenotations: rd, receiptoutcomes: ro, armoutcomes: ao, deliverycount: 0, deliverynodes: dz3a, deliveryeffects: dz3a, deliveryordinals: dz3a, deliverydenotations: dz3a, deliverytags: dz3a, armeffects: an3a, receiptactivations: rn3a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an3a, staterootkinds: an3a, storecapacities: an3a, staterootfieldcounts: an3a, staterootseedexprs: an3a, expropers: rn3a, exprlefts: rn3a, exprrights: rn3a, exprleafkinds: rn3a, exprleafstarts: rn3a, exprleafends: rn3a, exprleafroots: rn3a, exprleafslots: rn3a, exprleafindexexprs: rn3a, writenodes: rn3a, writeordinals: rn3a, writeroots: rn3a, writepathkinds: rn3a, writepathslots: rn3a, writeindexexprs: rn3a, writerhsexprs: rn3a, writeblocks: rn3a): e
|> if(e.dispatchcount == 0 and e.failurecount == 1 and e.failurenodes[0] == 0 and e.failureclasses[0] == 2)
    | then |> std/io:print.ln("PASS EVAL-INT-004 failure-separation literal-dispatches missing-reference-class2")
    | else |> std/io:print.ln("RED EVAL-INT-004 reference-failure-separation-wrong")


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
