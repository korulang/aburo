// MEMBRANE-PLAIN-INT-LITERAL — membrane-visible end-to-end carriage for
// integer literal arguments. Evaluator kind-1 rows and inline denotations are
// copied directly into the fixed membrane envelope; no host hard-codes the
// literal payloads or tags. Registered capabilities are the real substrate.
// Each probe uses a one-capability contract whose field base is zero, so the
// evaluator field-row evidence and the substrate input ordinals coincide;
// global-contract-row to local-input-ordinal normalization is pre-existing
// driver/membrane vocabulary pressure outside this literal lane. consume and
// combine are both seven bytes, letting the two independent probes share the
// same vocabulary-row fixture without aliasing one contract to the other.
//~ run
//~ expect: PASS MEMBRANE-INT-001 single-literal-envelope receipt-kind1-inline778
//~ expect: PASS MEMBRANE-INT-002 multi-literal-envelope ordered-fields receipt-kind1-inline12

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/evaluator
import aburo/membrane
import std/runtime
import std/io

pub tor consume { value: i64 } -> i64
consume -> value + 1

pub tor combine { a: i64, b: i64 } -> i64
combine -> a * 10 + b

std/runtime:register(scope: "membrane-int-single") {
    consume
}

std/runtime:register(scope: "membrane-int-pair") {
    combine
}

tor capnamestarts-t { } -> [8]i64
capnamestarts-t -> [8]i64{ 0, 7, 0, 0, 0, 0, 0, 0 }
tor capnameends-t { } -> [8]i64
capnameends-t -> [8]i64{ 7, 0, 0, 0, 0, 0, 0, 0 }
tor capfieldbase-t { } -> [8]i64
capfieldbase-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }
tor onecapfieldcount-t { } -> [8]i64
onecapfieldcount-t -> [8]i64{ 1, 0, 0, 0, 0, 0, 0, 0 }
tor twocapfieldcounts-t { } -> [8]i64
twocapfieldcounts-t -> [8]i64{ 2, 0, 0, 0, 0, 0, 0, 0 }
tor fieldnamestarts-t { } -> [8]i64
fieldnamestarts-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }
tor fieldnameends-t { } -> [8]i64
fieldnameends-t -> [8]i64{ 5, 0, 0, 0, 0, 0, 0, 0 }
tor pairfieldstarts-t { } -> [8]i64
pairfieldstarts-t -> [8]i64{ 0, 1, 0, 0, 0, 0, 0, 0 }
tor pairfieldends-t { } -> [8]i64
pairfieldends-t -> [8]i64{ 1, 2, 0, 0, 0, 0, 0, 0 }
tor zeros8-t { } -> [8]i64
zeros8-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }
tor negative8-t { } -> [8]i64
negative8-t -> [8]i64{ -1, -1, -1, -1, -1, -1, -1, -1 }
tor armoutcomes-none-t { } -> [32]i64
armoutcomes-none-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }
tor set0 { xs: [8]i64, x: i64 } -> [8]i64
set0 = capture { xs, x }
    ! as a |> captured { xs[0]: a.x }
    | captured r -> r.xs
tor array2 { a: i64, b: i64 } -> [8]i64
array2 = capture { xs: [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }, a, b }
    ! as c |> captured { xs[0]: c.a, xs[1]: c.b }
    | captured r -> r.xs


tor zeros64-t { } -> [64]i64
zeros64-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor negative64-t { } -> [64]i64
negative64-t -> [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor set064 { xs: [64]i64, x: i64 } -> [64]i64
set064 = capture { xs, x }
    ! as a |> captured { xs[0]: a.x }
    | captured r -> r.xs
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> onecapfieldcount-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> zeros64-t(): rn |> zeros64-t(): rd |> negative64-t(): ro |> armoutcomes-none-t(): ao |> acteval-deliveryzeros32-t(): dz1a |> acteval-armeffects-none-t(): an1a |> acteval-receiptactivations-none-t(): rn1a |> aburo/evaluator:evaluate(source: "consume(value: 777)", mode: 0, captext: "consume", capcount: 1, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 0, receiptnodes: rn, receiptdenotations: rd, receiptoutcomes: ro, armoutcomes: ao, deliverycount: 0, deliverynodes: dz1a, deliveryeffects: dz1a, deliveryordinals: dz1a, deliverydenotations: dz1a, deliverytags: dz1a, armeffects: an1a, receiptactivations: rn1a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an1a, staterootkinds: an1a, storecapacities: an1a, staterootfieldcounts: an1a, staterootseedexprs: an1a, expropers: rn1a, exprlefts: rn1a, exprrights: rn1a, exprleafkinds: rn1a, exprleafstarts: rn1a, exprleafends: rn1a, exprleafroots: rn1a, exprleafslots: rn1a, exprleafindexexprs: rn1a, writenodes: rn1a, writeordinals: rn1a, writeroots: rn1a, writepathkinds: rn1a, writepathslots: rn1a, writeindexexprs: rn1a, writerhsexprs: rn1a, writeblocks: rn1a): e
|> zeros8-t(): zf |> set0(xs: zf, x: e.dargfieldrows[0]): f
|> zeros8-t(): zk |> set0(xs: zk, x: e.dargkinds[0]): k
|> zeros8-t(): zv |> set0(xs: zv, x: e.dargdenotations[0]): vals
|> aburo/membrane:invoke(scope: "membrane-int-single", node: e.dispatchnodes[0], capability: e.dispatchcaps[0], argcount: 1, fieldrows: f, kinds: k, plainints: vals): r
|> if(e.dargkinds[0] == 1 and e.dargdenotations[0] == 777 and r.kind == 1 and r.plainint == 778)
    | then |> std/io:print.ln("PASS MEMBRANE-INT-001 single-literal-envelope receipt-kind1-inline778")
    | else |> std/io:print.ln("RED MEMBRANE-INT-001 single-literal-envelope-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> twocapfieldcounts-t(): v3 |> pairfieldstarts-t(): v4 |> pairfieldends-t(): v5 |> zeros64-t(): rn |> zeros64-t(): rd |> negative64-t(): ro |> armoutcomes-none-t(): ao |> acteval-deliveryzeros32-t(): dz2a |> acteval-armeffects-none-t(): an2a |> acteval-receiptactivations-none-t(): rn2a |> aburo/evaluator:evaluate(source: "combine(a: 1, b: 2)", mode: 0, captext: "combine", capcount: 1, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "ab", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 0, receiptnodes: rn, receiptdenotations: rd, receiptoutcomes: ro, armoutcomes: ao, deliverycount: 0, deliverynodes: dz2a, deliveryeffects: dz2a, deliveryordinals: dz2a, deliverydenotations: dz2a, deliverytags: dz2a, armeffects: an2a, receiptactivations: rn2a, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: an2a, staterootkinds: an2a, storecapacities: an2a, staterootfieldcounts: an2a, staterootseedexprs: an2a, expropers: rn2a, exprlefts: rn2a, exprrights: rn2a, exprleafkinds: rn2a, exprleafstarts: rn2a, exprleafends: rn2a, exprleafroots: rn2a, exprleafslots: rn2a, exprleafindexexprs: rn2a, writenodes: rn2a, writeordinals: rn2a, writeroots: rn2a, writepathkinds: rn2a, writepathslots: rn2a, writeindexexprs: rn2a, writerhsexprs: rn2a, writeblocks: rn2a): e
|> array2(a: e.dargfieldrows[0], b: e.dargfieldrows[1]): f
|> array2(a: e.dargkinds[0], b: e.dargkinds[1]): k
|> array2(a: e.dargdenotations[0], b: e.dargdenotations[1]): vals
|> aburo/membrane:invoke(scope: "membrane-int-pair", node: e.dispatchnodes[0], capability: e.dispatchcaps[0], argcount: 2, fieldrows: f, kinds: k, plainints: vals): r
|> if(e.dargcount == 2 and e.dargkinds[0] == 1 and e.dargkinds[1] == 1 and e.dargdenotations[0] == 1 and e.dargdenotations[1] == 2 and r.kind == 1 and r.plainint == 12)
    | then |> std/io:print.ln("PASS MEMBRANE-INT-002 multi-literal-envelope ordered-fields receipt-kind1-inline12")
    | else |> std/io:print.ln("RED MEMBRANE-INT-002 multi-literal-envelope-wrong")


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
