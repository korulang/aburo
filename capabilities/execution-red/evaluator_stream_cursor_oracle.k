// EVALUATOR-STREAM-CURSOR — red-first oracle for incremental admission.
// Two logical line deliveries are admitted in separate windows. Generation key
// 0 must survive the second admission exactly once; generation key 1 is minted
// from the stream cursor rather than dense-from-the-new-window; payload flow
// and terminal routing stay exact. A duplicated/reordered ordinal refuses
// instead of being reordered or reminted.
//~ run
//~ expect: PASS EVAL-STREAM-001 first-window-mints-generation0 cursor-advances
//~ expect: PASS EVAL-STREAM-002 second-window-preserves-generation0-mints-generation1 exact-flow-terminal
//~ expect: PASS EVAL-STREAM-003 reordered-duplicate-ordinal-refused cursor-not-advanced no-reactivation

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
tor zero64-t { } -> [64]i64
zero64-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
tor zero32-t { } -> [32]i64
zero32-t -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
tor deliverynodes-t { } -> [32]i64
deliverynodes-t -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
tor deliveryeffects-t { } -> [32]i64
deliveryeffects-t -> [32]i64{ 42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
tor ordinal0-t { } -> [32]i64
ordinal0-t -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
tor ordinal1-t { } -> [32]i64
ordinal1-t -> [32]i64{ 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
tor payload701-t { } -> [32]i64
payload701-t -> [32]i64{ 701, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
tor payload702-t { } -> [32]i64
payload702-t -> [32]i64{ 702, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
tor tags-t { } -> [32]i64
tags-t -> [32]i64{ 61, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
tor receiptnodes-chain-t { } -> [64]i64
receiptnodes-chain-t -> [64]i64{ 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
tor receiptdenotations-chain-t { } -> [64]i64
receiptdenotations-chain-t -> [64]i64{ 801, 802, 900, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
tor receiptoutcomes-chain-t { } -> [64]i64
receiptoutcomes-chain-t -> [64]i64{ -1, -1, 90, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
tor receiptactivations-chain-t { } -> [64]i64
receiptactivations-chain-t -> [64]i64{ 0, 1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
tor armeffects-t { } -> [32]i64
armeffects-t -> [32]i64{ 42, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }
tor armoutcomes-t { } -> [32]i64
armoutcomes-t -> [32]i64{ -1, 90, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }
tor source-t { } -> string
source-t -> "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)"

capnamestarts-t(): cns |> capnameends-t(): cne |> capfieldbase-t(): cfb |> capfieldcounts-t(): cfc |> fieldnamestarts-t(): fns |> fieldnameends-t(): fne |> zero64-t(): z6 |> deliverynodes-t(): dn |> deliveryeffects-t(): de |> tags-t(): dt |> armeffects-t(): ae |> armoutcomes-t(): ao |> source-t(): source |> ordinal0-t(): o0 |> payload701-t(): p701 |> aburo/evaluator:evaluate-stream(source, mode: 0, captext: "input-linesconsume-linecount-lineignore-noisefinish-linesmarker", capcount: 6, capnamestarts: cns, capnameends: cne, capfieldbase: cfb, capfieldcounts: cfc, capfieldtext: "value", fieldnamestarts: fns, fieldnameends: fne, receiptcount: 0, receiptnodes: z6, receiptdenotations: z6, receiptoutcomes: z6, armoutcomes: ao, prioractivationcount: 0, prioractivationnodes: z6, prioractivationeffects: z6, prioractivationordinals: z6, prioractivationkeys: z6, prioractivationarms: z6, prioractivationdenotations: z6, prioractivationtags: z6, streamwatermark: 0, deliverycount: 1, deliverynodes: dn, deliveryeffects: de, deliveryordinals: o0, deliverydenotations: p701, deliverytags: dt, armeffects: ae, receiptactivations: z6, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: ae, staterootkinds: ae, storecapacities: ae, staterootfieldcounts: ae, staterootseedexprs: ae, expropers: z6, exprlefts: z6, exprrights: z6, exprleafkinds: z6, exprleafstarts: z6, exprleafends: z6, exprleafroots: z6, exprleafslots: z6, exprleafindexexprs: z6, writenodes: z6, writeordinals: z6, writeroots: z6, writepathkinds: z6, writepathslots: z6, writeindexexprs: z6, writerhsexprs: z6, writeblocks: z6): e1
|> if(e1.activationcount == 1 and e1.activationkeys[0] == 0 and e1.activationordinals[0] == 0 and e1.activationdenotations[0] == 701 and e1.streamwatermark == 1 and e1.nextgeneration == 1)
    | then |> std/io:print.ln("PASS EVAL-STREAM-001 first-window-mints-generation0 cursor-advances")
    | else |> std/io:print.ln("RED EVAL-STREAM-001 first-window-cursor-wrong")

capnamestarts-t(): cns |> capnameends-t(): cne |> capfieldbase-t(): cfb |> capfieldcounts-t(): cfc |> fieldnamestarts-t(): fns |> fieldnameends-t(): fne |> zero64-t(): z6 |> deliverynodes-t(): dn |> deliveryeffects-t(): de |> tags-t(): dt |> armeffects-t(): ae |> armoutcomes-t(): ao |> source-t(): source |> receiptnodes-chain-t(): rn |> receiptdenotations-chain-t(): rd |> receiptoutcomes-chain-t(): ro |> receiptactivations-chain-t(): ra |> ordinal0-t(): o0 |> payload701-t(): p701 |> ordinal1-t(): o1 |> payload702-t(): p702 |> aburo/evaluator:evaluate-stream(source, mode: 0, captext: "input-linesconsume-linecount-lineignore-noisefinish-linesmarker", capcount: 6, capnamestarts: cns, capnameends: cne, capfieldbase: cfb, capfieldcounts: cfc, capfieldtext: "value", fieldnamestarts: fns, fieldnameends: fne, receiptcount: 0, receiptnodes: z6, receiptdenotations: z6, receiptoutcomes: z6, armoutcomes: ao, prioractivationcount: 0, prioractivationnodes: z6, prioractivationeffects: z6, prioractivationordinals: z6, prioractivationkeys: z6, prioractivationarms: z6, prioractivationdenotations: z6, prioractivationtags: z6, streamwatermark: 0, deliverycount: 1, deliverynodes: dn, deliveryeffects: de, deliveryordinals: o0, deliverydenotations: p701, deliverytags: dt, armeffects: ae, receiptactivations: z6, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: ae, staterootkinds: ae, storecapacities: ae, staterootfieldcounts: ae, staterootseedexprs: ae, expropers: z6, exprlefts: z6, exprrights: z6, exprleafkinds: z6, exprleafstarts: z6, exprleafends: z6, exprleafroots: z6, exprleafslots: z6, exprleafindexexprs: z6, writenodes: z6, writeordinals: z6, writeroots: z6, writepathkinds: z6, writepathslots: z6, writeindexexprs: z6, writerhsexprs: z6, writeblocks: z6): e1 |> aburo/evaluator:evaluate-stream(source, mode: 0, captext: "input-linesconsume-linecount-lineignore-noisefinish-linesmarker", capcount: 6, capnamestarts: cns, capnameends: cne, capfieldbase: cfb, capfieldcounts: cfc, capfieldtext: "value", fieldnamestarts: fns, fieldnameends: fne, receiptcount: 3, receiptnodes: rn, receiptdenotations: rd, receiptoutcomes: ro, armoutcomes: ao, prioractivationcount: e1.activationcount, prioractivationnodes: e1.activationnodes, prioractivationeffects: e1.activationeffects, prioractivationordinals: e1.activationordinals, prioractivationkeys: e1.activationkeys, prioractivationarms: e1.activationarms, prioractivationdenotations: e1.activationdenotations, prioractivationtags: e1.activationtags, streamwatermark: e1.streamwatermark + 0, deliverycount: 1, deliverynodes: dn, deliveryeffects: de, deliveryordinals: o1, deliverydenotations: p702, deliverytags: dt, armeffects: ae, receiptactivations: ra, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: ae, staterootkinds: ae, storecapacities: ae, staterootfieldcounts: ae, staterootseedexprs: ae, expropers: ra, exprlefts: ra, exprrights: ra, exprleafkinds: ra, exprleafstarts: ra, exprleafends: ra, exprleafroots: ra, exprleafslots: ra, exprleafindexexprs: ra, writenodes: ra, writeordinals: ra, writeroots: ra, writepathkinds: ra, writepathslots: ra, writeindexexprs: ra, writerhsexprs: ra, writeblocks: ra): e2
|> if(e2.activationcount == 2 and e2.activationkeys[0] == 0 and e2.activationkeys[1] == 1 and e2.activationordinals[0] == 0 and e2.activationordinals[1] == 1 and e2.activationdenotations[0] == 701 and e2.activationdenotations[1] == 702 and e2.dispatchcount == 6 and e2.dispatchnodes[0] == 0 and e2.dispatchnodes[1] == 1 and e2.dispatchnodes[2] == 2 and e2.dispatchnodes[3] == 1 and e2.dispatchnodes[4] == 2 and e2.dispatchnodes[5] == 3 and e2.dispatchactivations[0] == -1 and e2.dispatchactivations[1] == 0 and e2.dispatchactivations[2] == 0 and e2.dispatchactivations[3] == 1 and e2.dispatchactivations[4] == 1 and e2.dispatchactivations[5] == -1 and e2.dargdenotations[0] == 701 and e2.dargdenotations[1] == 801 and e2.dargdenotations[2] == 702 and e2.dargdenotations[3] == 802 and e2.dargdenotations[4] == 900 and e2.outcomecount == 1 and e2.outcomedenotations[0] == 900 and e2.failurecount == 0 and e2.streamwatermark == 2 and e2.nextgeneration == 2)
    | then |> std/io:print.ln("PASS EVAL-STREAM-002 second-window-preserves-generation0-mints-generation1 exact-flow-terminal")
    | else |> std/io:print.ln("RED EVAL-STREAM-002 second-window-cursor-or-flow-wrong")

capnamestarts-t(): cns |> capnameends-t(): cne |> capfieldbase-t(): cfb |> capfieldcounts-t(): cfc |> fieldnamestarts-t(): fns |> fieldnameends-t(): fne |> zero64-t(): z6 |> deliverynodes-t(): dn |> deliveryeffects-t(): de |> tags-t(): dt |> armeffects-t(): ae |> armoutcomes-t(): ao |> source-t(): source |> ordinal0-t(): o0 |> payload701-t(): p701 |> aburo/evaluator:evaluate-stream(source, mode: 0, captext: "input-linesconsume-linecount-lineignore-noisefinish-linesmarker", capcount: 6, capnamestarts: cns, capnameends: cne, capfieldbase: cfb, capfieldcounts: cfc, capfieldtext: "value", fieldnamestarts: fns, fieldnameends: fne, receiptcount: 0, receiptnodes: z6, receiptdenotations: z6, receiptoutcomes: z6, armoutcomes: ao, prioractivationcount: 0, prioractivationnodes: z6, prioractivationeffects: z6, prioractivationordinals: z6, prioractivationkeys: z6, prioractivationarms: z6, prioractivationdenotations: z6, prioractivationtags: z6, streamwatermark: 0, deliverycount: 1, deliverynodes: dn, deliveryeffects: de, deliveryordinals: o0, deliverydenotations: p701, deliverytags: dt, armeffects: ae, receiptactivations: z6, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: ae, staterootkinds: ae, storecapacities: ae, staterootfieldcounts: ae, staterootseedexprs: ae, expropers: z6, exprlefts: z6, exprrights: z6, exprleafkinds: z6, exprleafstarts: z6, exprleafends: z6, exprleafroots: z6, exprleafslots: z6, exprleafindexexprs: z6, writenodes: z6, writeordinals: z6, writeroots: z6, writepathkinds: z6, writepathslots: z6, writeindexexprs: z6, writerhsexprs: z6, writeblocks: z6): e1 |> aburo/evaluator:evaluate-stream(source, mode: 0, captext: "input-linesconsume-linecount-lineignore-noisefinish-linesmarker", capcount: 6, capnamestarts: cns, capnameends: cne, capfieldbase: cfb, capfieldcounts: cfc, capfieldtext: "value", fieldnamestarts: fns, fieldnameends: fne, receiptcount: 0, receiptnodes: z6, receiptdenotations: z6, receiptoutcomes: z6, armoutcomes: ao, prioractivationcount: e1.activationcount, prioractivationnodes: e1.activationnodes, prioractivationeffects: e1.activationeffects, prioractivationordinals: e1.activationordinals, prioractivationkeys: e1.activationkeys, prioractivationarms: e1.activationarms, prioractivationdenotations: e1.activationdenotations, prioractivationtags: e1.activationtags, streamwatermark: e1.streamwatermark + 0, deliverycount: 1, deliverynodes: dn, deliveryeffects: de, deliveryordinals: o0, deliverydenotations: p701, deliverytags: dt, armeffects: ae, receiptactivations: z6, staterootcount: 0, exprcount: 0, writecount: 0, staterootnodes: ae, staterootkinds: ae, storecapacities: ae, staterootfieldcounts: ae, staterootseedexprs: ae, expropers: z6, exprlefts: z6, exprrights: z6, exprleafkinds: z6, exprleafstarts: z6, exprleafends: z6, exprleafroots: z6, exprleafslots: z6, exprleafindexexprs: z6, writenodes: z6, writeordinals: z6, writeroots: z6, writepathkinds: z6, writepathslots: z6, writeindexexprs: z6, writerhsexprs: z6, writeblocks: z6): bad
|> if(bad.activationcount == 1 and bad.activationkeys[0] == 0 and bad.streamwatermark == 1 and bad.nextgeneration == 1 and bad.failurecount == 1 and bad.failureclasses[0] == 5)
    | then |> std/io:print.ln("PASS EVAL-STREAM-003 reordered-duplicate-ordinal-refused cursor-not-advanced no-reactivation")
    | else |> std/io:print.ln("RED EVAL-STREAM-003 reordered-duplicate-control-wrong")
