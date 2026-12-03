// L05-CAPTURE-JOIN — red-first oracle for the lowering→evaluator join: real
// Aburo source text (capture seed/update/read + integer arithmetic inside
// arm-introduced write blocks) drives real evaluator mutations end-to-end
// through parse→lower→evaluate. No hand-constructed state/expr/write rows
// anywhere: every state row the evaluator consumes is projected from the
// lowering record by aburo/lowering:lowerexecution. Transport evidence
// (deliveries, terminal receipt, effect/outcome identities, capability
// vocabulary) is execution-context input, hand-constructed exactly as in
// the execution-red oracles — the join under test is lowering→evaluator,
// never the transport seam.
//
// Program: two capture items (acc.count seeded 0, result.final seeded 0),
// one producer input-lines, an effect arm whose write block increments
// acc.count per delivery generation, and a terminal outcome arm copying the
// accumulated count into result.final. Expected mutation evidence mirrors
// EVAL-STATE-001 through the real pipeline: 2 activationless seeds, then
// increments keyed 0/1/2 denoting 1/2/3, then the terminal write keyed -1
// denoting exactly 3. mutationnodes is -1 everywhere — honest absence:
// capture introductions and arm write blocks have no schedule node.
//~ run
//~ expect: PASS JOIN-EVAL-001 end-to-end-capture-arithmetic seeds-activationless increments1,2,3-keys0,1,2 terminal-reads-3 failurecount0
//~ expect: PASS JOIN-EVAL-002 join-resolution-edges leafroot0-leafslot0 writepathslot0 staterootnodes-neg2 writenodes-neg1

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import aburo/evaluator
import std/io

tor capnamestarts-j { } -> [8]i64
capnamestarts-j -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor capnameends-j { } -> [8]i64
capnameends-j -> [8]i64{ 11, 0, 0, 0, 0, 0, 0, 0 }

tor capfieldbase-j { } -> [8]i64
capfieldbase-j -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor capfieldcounts-j { } -> [8]i64
capfieldcounts-j -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor fieldnamestarts-j { } -> [8]i64
fieldnamestarts-j -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor fieldnameends-j { } -> [8]i64
fieldnameends-j -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor zeros64-j { } -> [64]i64
zeros64-j -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor neg64-j { } -> [64]i64
neg64-j -> [64]i64{ -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor delnodes-j { } -> [32]i64
delnodes-j -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor deleffects-j { } -> [32]i64
deleffects-j -> [32]i64{ 42, 42, 42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor delordinals-j { } -> [32]i64
delordinals-j -> [32]i64{ 10, 11, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor deldenots-j { } -> [32]i64
deldenots-j -> [32]i64{ 701, 702, 703, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor deltags-j { } -> [32]i64
deltags-j -> [32]i64{ 61, 61, 61, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptnodes-j { } -> [64]i64
receiptnodes-j -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptoutcomes-j { } -> [64]i64
receiptoutcomes-j -> [64]i64{ 90, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptdenots-j { } -> [64]i64
receiptdenots-j -> [64]i64{ 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor armeffects-j { } -> [32]i64
armeffects-j -> [32]i64{ 42, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor armoutcomes-j { } -> [32]i64
armoutcomes-j -> [32]i64{ -1, 90, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

aburo/lowering:lowerexecution(source: "capture(acc) {\n    count: 0\n}\n\ncapture(result) {\n    final: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.count: acc.count + 1\n}\n| done n |> captured {\n    result.final: acc.count\n}\n", mode: 0): j
|> capnamestarts-j(): v0 |> capnameends-j(): v1 |> capfieldbase-j(): v2 |> capfieldcounts-j(): v3 |> fieldnamestarts-j(): v4 |> fieldnameends-j(): v5 |> delnodes-j(): v6 |> deleffects-j(): v7 |> delordinals-j(): v8 |> deldenots-j(): v9 |> deltags-j(): v10 |> receiptnodes-j(): v11 |> receiptdenots-j(): v12 |> receiptoutcomes-j(): v13 |> neg64-j(): v14 |> armeffects-j(): v15 |> armoutcomes-j(): v16
|> aburo/evaluator:evaluate(source: "capture(acc) {\n    count: 0\n}\n\ncapture(result) {\n    final: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.count: acc.count + 1\n}\n| done n |> captured {\n    result.final: acc.count\n}\n", mode: 0, captext: "input-lines", capcount: 1, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v11, receiptdenotations: v12, receiptoutcomes: v13, armoutcomes: v16, deliverycount: 3, deliverynodes: v6, deliveryeffects: v7, deliveryordinals: v8, deliverydenotations: v9, deliverytags: v10, armeffects: v15, receiptactivations: v14, j.staterootcount, j.staterootnodes, j.staterootkinds, j.storecapacities, j.staterootfieldcounts, j.staterootseedexprs, j.exprcount, j.expropers, j.exprlefts, j.exprrights, j.exprleafkinds, j.exprleafstarts, j.exprleafends, j.exprleafroots, j.exprleafslots, j.exprleafindexexprs, j.writecount, j.writenodes, j.writeordinals, j.writeroots, j.writepathkinds, j.writepathslots, j.writeindexexprs, j.writerhsexprs, j.writeblocks, j.writeitems, j.writepathstarts): e
|> if(e.mutationcount == 6 and e.mutationdenotations[0] == 0 and e.mutationdenotations[1] == 0 and e.mutationdenotations[2] == 1 and e.mutationdenotations[3] == 2 and e.mutationdenotations[4] == 3 and e.mutationdenotations[5] == 3 and e.mutationactivations[0] == -1 and e.mutationactivations[1] == -1 and e.mutationactivations[2] == 0 and e.mutationactivations[3] == 1 and e.mutationactivations[4] == 2 and e.mutationactivations[5] == -1 and e.mutationroots[0] == 0 and e.mutationroots[1] == 1 and e.mutationroots[2] == 0 and e.mutationroots[5] == 1 and e.mutationblocks[0] == -1 and e.mutationblocks[5] == 1 and e.mutationnodes[2] == -1 and e.mutationnodes[5] == -1 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS JOIN-EVAL-001 end-to-end-capture-arithmetic seeds-activationless increments1,2,3-keys0,1,2 terminal-reads-3 failurecount0")
    | else |> std/io:print.ln("RED JOIN-EVAL-001 end-to-end-evidence-wrong mc={{ e.mutationcount:d }} fc={{ e.mutationcount:d }} failures={{ e.failurecount:d }} fclass0={{ e.failureclasses[0]:d }} d0={{ e.mutationdenotations[0]:d }} d2={{ e.mutationdenotations[2]:d }} d3={{ e.mutationdenotations[3]:d }} d4={{ e.mutationdenotations[4]:d }} d5={{ e.mutationdenotations[5]:d }} a2={{ e.mutationactivations[2]:d }} a5={{ e.mutationactivations[5]:d }}")

aburo/lowering:lowerexecution(source: "capture(acc) {\n    count: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.count: acc.count + 1\n}\n", mode: 0): j2
|> if(j2.exprleafroots[1] == 0 and j2.exprleafslots[1] == 0 and j2.writepathslots[0] == 0 and j2.staterootnodes[0] == -2 and j2.writenodes[0] == -1 and j2.staterootfieldcounts[0] == 1)
    | then |> std/io:print.ln("PASS JOIN-EVAL-002 join-resolution-edges leafroot0-leafslot0 writepathslot0 staterootnodes-neg2 writenodes-neg1")
    | else |> std/io:print.ln("RED JOIN-EVAL-002 join-resolution-wrong lr={{ j2.exprleafroots[1]:d }} ls={{ j2.exprleafslots[1]:d }} ws={{ j2.writepathslots[0]:d }} srn={{ j2.staterootnodes[0]:d }} wn={{ j2.writenodes[0]:d }}")
