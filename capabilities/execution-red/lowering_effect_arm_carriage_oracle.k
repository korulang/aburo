// LOWERING-EFFECT-ARM-CARRIAGE — compile-time red oracle for the arm metadata
// today's lowering schema drops. Parse evidence carries exact arm rows:
// stable row identity, item ownership, effect/outcome kind, marker/name/
// payload/body spans, and overflow. Lowering currently carries only nodearms
// and resolution arm halves, so downstream seams cannot distinguish an effect
// delivery arm from a terminal outcome arm without becoming a second parser.
//
// Exact missing lowering-output rows pressured here:
//   armcount, armoverflow
//   armitems/armkinds/armstarts/armends
//   kindstarts/kindends/namestarts/nameends
//   payloadstarts/payloadends/bodystarts/bodyends
//
// The rows are copies of parse evidence under the same stable arm row order.
// Lowering owns normalization/carriage, not activation: no effect firing,
// outcome routing, membrane transport, text/value model, or AoC puzzle logic
// is pinned here. While these fields are absent this file is red at compile
// time before semantic assertions are scored; that red is a lowering
// execution-input schema gap. lowering_effect_arm_base_control.k proves the
// connectivity/resolution rows already present are not the missing seam.
//~ run
//~ expect: PASS LOWER-EFFECT-CARRY-001 canonical-arm-metadata effect-kind=1 outcome-kind=0 exact-spans stable-rows=0,1
//~ expect: PASS LOWER-EFFECT-CARRY-002 canonical-connectivity-and-resolution-preserved edges=-1,0,0 payload-arms=0,1
//~ expect: PASS LOWER-EFFECT-CARRY-003 effect-body-chain-metadata-and-connectivity consume-count-arm0 edge=row1-to-row2 outcome-arm1

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

// CARRY-001 — the canonical generic probe's complete arm table crosses
// lowering unchanged. Row order is parse row order. Kind 1 is effect `!`;
// kind 0 is terminal outcome `|`; exact spans are source-global and end-
// exclusive. This is metadata carriage, never activation semantics.
aburo/lowering:lower(source: "input-lines()\n! line l |> consume-line(value: l)\n| done n |> finish-lines(value: n)", mode: 0): l
|> if(l.armcount == 2 and l.armoverflow == 0 and l.armitems[0] == 0 and l.armitems[1] == 0 and l.armkinds[0] == 1 and l.armkinds[1] == 0 and l.armstarts[0] == 14 and l.armends[0] == 48 and l.kindstarts[0] == 14 and l.kindends[0] == 15 and l.namestarts[0] == 16 and l.nameends[0] == 20 and l.payloadstarts[0] == 21 and l.payloadends[0] == 22 and l.bodystarts[0] == 22 and l.bodyends[0] == 48 and l.armstarts[1] == 49 and l.armends[1] == 83 and l.kindstarts[1] == 49 and l.kindends[1] == 50 and l.namestarts[1] == 51 and l.nameends[1] == 55 and l.payloadstarts[1] == 56 and l.payloadends[1] == 57 and l.bodystarts[1] == 57 and l.bodyends[1] == 83)
    | then |> std/io:print.ln("PASS LOWER-EFFECT-CARRY-001 canonical-arm-metadata effect-kind=1 outcome-kind=0 exact-spans stable-rows=0,1")
    | else |> std/io:print.ln("RED LOWER-EFFECT-CARRY-001 wrong-lowered-arm-metadata")

// CARRY-002 — adding metadata must not deform the existing structural rows:
// the root feeds both arm-body chain heads, effect payload l and outcome
// payload n resolve inside their own arm rows, and no composition refusal is
// manufactured for the legal canonical protocol.
aburo/lowering:lower(source: "input-lines()\n! line l |> consume-line(value: l)\n| done n |> finish-lines(value: n)", mode: 0): l
|> if(l.nodecount == 3 and l.nodearms[0] == -1 and l.nodearms[1] == 0 and l.nodearms[2] == 1 and l.nodeedgefrom[0] == -1 and l.nodeedgefrom[1] == 0 and l.nodeedgefrom[2] == 0 and l.nodepipes[0] == 1 and l.nodepipes[1] == 0 and l.nodepipes[2] == 0 and l.argcount == 2 and l.argresolveinvocations[0] == 0 and l.argresolvearms[0] == 0 and l.argresolvestarts[0] == 21 and l.argresolveends[0] == 22 and l.argresolveinvocations[1] == 0 and l.argresolvearms[1] == 1 and l.argresolvestarts[1] == 56 and l.argresolveends[1] == 57 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS LOWER-EFFECT-CARRY-002 canonical-connectivity-and-resolution-preserved edges=-1,0,0 payload-arms=0,1")
    | else |> std/io:print.ln("RED LOWER-EFFECT-CARRY-002 canonical-connectivity-or-resolution-deformed")

// CARRY-003 — a two-step effect handler stays inside effect arm row 0: the
// root feeds consume-line, consume-line feeds count-line through the in-body
// chain, and the terminal outcome body remains arm row 1 fed by the root. The
// arm table still carries the effect/outcome distinction exactly; this pins
// connectivity and metadata together without evaluator activation semantics.
aburo/lowering:lower(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", mode: 0): l
|> if(l.armcount == 2 and l.armkinds[0] == 1 and l.armkinds[1] == 0 and l.armstarts[0] == 14 and l.armends[0] == 75 and l.armstarts[1] == 76 and l.armends[1] == 110 and l.nodecount == 4 and l.nodearms[0] == -1 and l.nodearms[1] == 0 and l.nodearms[2] == 0 and l.nodearms[3] == 1 and l.nodesteps[0] == 0 and l.nodesteps[1] == 0 and l.nodesteps[2] == 1 and l.nodesteps[3] == 0 and l.nodeedgefrom[0] == -1 and l.nodeedgefrom[1] == 0 and l.nodeedgefrom[2] == 1 and l.nodeedgefrom[3] == 0 and l.nodepipes[0] == 1 and l.nodepipes[1] == 1 and l.nodepipes[2] == 0 and l.nodepipes[3] == 0)
    | then |> std/io:print.ln("PASS LOWER-EFFECT-CARRY-003 effect-body-chain-metadata-and-connectivity consume-count-arm0 edge=row1-to-row2 outcome-arm1")
    | else |> std/io:print.ln("RED LOWER-EFFECT-CARRY-003 wrong-effect-body-chain-carriage")
