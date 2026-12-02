// EVALUATOR-EFFECT-ACTIVATION-LOWERING-CONTROL — seam-attribution control
// for the abstract evaluator effect-activation oracle. Green means lowering
// already exposes the structural facts evaluation may consume: effect arms
// distinct from terminal outcome arms, stable arm rows, repeated-handler chain
// connectivity, per-arm payload-resolution edges, multiple sibling effect
// arms, and sibling-item isolation evidence. Activation itself, delivery
// transport, values, effect spellings as contract joins, and bridge behavior
// remain outside lowering and outside this control.
//~ run
//~ expect: PASS EFFECT-ACTIVATION-LOWERING-CONTROL-001 canonical-chain-structure effect-arm0 outcome-arm1 root-feeds-handler
//~ expect: PASS EFFECT-ACTIVATION-LOWERING-CONTROL-002 multi-effect-arm-structure line-arm0 noise-arm1 done-arm2 exact-payload-resolution-halves
//~ expect: PASS EFFECT-ACTIVATION-LOWERING-CONTROL-003 sibling-item-structure marker-row-outside-failing-item

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

// CONTROL-001 — the canonical two-step `! line` handler chain has one effect
// arm row and one terminal outcome row. The root feeds the handler chain head;
// consume-line feeds count-line inside the same effect arm; the terminal body
// remains a separate outcome arm fed by the root. These are static structural
// edges only: no repetition or activation is attributed to lowering.
aburo/lowering:lower(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", mode: 0): l
|> if(l.armcount == 2 and l.armkinds[0] == 1 and l.armkinds[1] == 0 and l.nodecount == 4 and l.nodeitems[0] == 0 and l.nodeitems[1] == 0 and l.nodeitems[2] == 0 and l.nodeitems[3] == 0 and l.nodearms[0] == -1 and l.nodearms[1] == 0 and l.nodearms[2] == 0 and l.nodearms[3] == 1 and l.nodeedgefrom[0] == -1 and l.nodeedgefrom[1] == 0 and l.nodeedgefrom[2] == 1 and l.nodeedgefrom[3] == 0 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS EFFECT-ACTIVATION-LOWERING-CONTROL-001 canonical-chain-structure effect-arm0 outcome-arm1 root-feeds-handler")
    | else |> std/io:print.ln("RED EFFECT-ACTIVATION-LOWERING-CONTROL-001 canonical-chain-structure-regressed")

// CONTROL-002 — sibling effect arms remain distinct stable rows. Payload
// resolution halves are exact: line l and noise x resolve to producer row 0
// inside their own effect arms; chained c resolves to its in-handler
// introducing invocation; done n resolves to producer row 0 inside the
// terminal arm. Evaluation therefore need not reparse effect names or guess
// which static arm a delivery matches.
aburo/lowering:lower(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n! noise x |> ignore-noise(value: x)\n| done n |> finish-lines(value: n)", mode: 0): l
|> if(l.armcount == 3 and l.armkinds[0] == 1 and l.armkinds[1] == 1 and l.armkinds[2] == 0 and l.nodecount == 5 and l.nodearms[0] == -1 and l.nodearms[1] == 0 and l.nodearms[2] == 0 and l.nodearms[3] == 1 and l.nodearms[4] == 2 and l.nodeedgefrom[0] == -1 and l.nodeedgefrom[1] == 0 and l.nodeedgefrom[2] == 1 and l.nodeedgefrom[3] == 0 and l.nodeedgefrom[4] == 0 and l.argcount == 4 and l.argnodes[0] == 1 and l.argresolveinvocations[0] == 0 and l.argresolvearms[0] == 0 and l.argnodes[1] == 2 and l.argresolveinvocations[1] == 1 and l.argresolvearms[1] == -1 and l.argnodes[2] == 3 and l.argresolveinvocations[2] == 0 and l.argresolvearms[2] == 1 and l.argnodes[3] == 4 and l.argresolveinvocations[3] == 0 and l.argresolvearms[3] == 2 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS EFFECT-ACTIVATION-LOWERING-CONTROL-002 multi-effect-arm-structure line-arm0 noise-arm1 done-arm2 exact-payload-resolution-halves")
    | else |> std/io:print.ln("RED EFFECT-ACTIVATION-LOWERING-CONTROL-002 multi-effect-or-resolution-structure-regressed")

// CONTROL-003 — the failure-isolation probe has a trailing sibling item whose
// marker row is outside every arm and has no producer edge. Evaluation's
// activation failure rows can therefore be measured as item-local rather than
// confused with parse/lowering ownership.
aburo/lowering:lower(source: "input-lines()\n! line l |> bogus-consume(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)\nmarker()", mode: 0): l
|> if(l.armcount == 2 and l.armkinds[0] == 1 and l.armkinds[1] == 0 and l.nodecount == 5 and l.nodeitems[0] == 0 and l.nodeitems[1] == 0 and l.nodeitems[2] == 0 and l.nodeitems[3] == 0 and l.nodeitems[4] == 1 and l.nodearms[4] == -1 and l.nodeedgefrom[4] == -1 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS EFFECT-ACTIVATION-LOWERING-CONTROL-003 sibling-item-structure marker-row-outside-failing-item")
    | else |> std/io:print.ln("RED EFFECT-ACTIVATION-LOWERING-CONTROL-003 sibling-item-structure-regressed")
