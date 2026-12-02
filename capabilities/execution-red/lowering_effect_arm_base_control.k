// LOWERING-EFFECT-ARM-BASE-CONTROL — seam-attribution control for the
// canonical generic mixed protocol. Green means current lowering already
// normalizes arm ownership, producer-to-arm-body connectivity, in-arm chain
// connectivity, and payload/alias resolution using the fields it has today.
// The oracle's compile red is therefore attributable precisely to missing
// lowered arm-metadata carriage, not parse evidence and not these structural
// edges.
//~ run
//~ expect: PASS LOWER-EFFECT-BASE-001 canonical-connectivity root-edges=-1,0,0 pipes=1,0,0 arm-ownership=-1,0,1
//~ expect: PASS LOWER-EFFECT-BASE-002 canonical-resolution l-to-effect-payload n-to-outcome-payload producer-row0
//~ expect: PASS LOWER-EFFECT-BASE-003 effect-body-chain consume-row1-count-row2 edge=row1-to-row2 c-resolves-to-alias@50..51

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

aburo/lowering:lower(source: "input-lines()\n! line l |> consume-line(value: l)\n| done n |> finish-lines(value: n)", mode: 0): l
|> if(l.nodecount == 3 and l.nodearms[0] == -1 and l.nodearms[1] == 0 and l.nodearms[2] == 1 and l.nodeedgefrom[0] == -1 and l.nodeedgefrom[1] == 0 and l.nodeedgefrom[2] == 0 and l.nodepipes[0] == 1 and l.nodepipes[1] == 0 and l.nodepipes[2] == 0 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS LOWER-EFFECT-BASE-001 canonical-connectivity root-edges=-1,0,0 pipes=1,0,0 arm-ownership=-1,0,1")
    | else |> std/io:print.ln("RED LOWER-EFFECT-BASE-001 canonical-connectivity-regressed")

aburo/lowering:lower(source: "input-lines()\n! line l |> consume-line(value: l)\n| done n |> finish-lines(value: n)", mode: 0): l
|> if(l.argcount == 2 and l.argnodes[0] == 1 and l.argresolveinvocations[0] == 0 and l.argresolvearms[0] == 0 and l.argresolvestarts[0] == 21 and l.argresolveends[0] == 22 and l.argnodes[1] == 2 and l.argresolveinvocations[1] == 0 and l.argresolvearms[1] == 1 and l.argresolvestarts[1] == 56 and l.argresolveends[1] == 57)
    | then |> std/io:print.ln("PASS LOWER-EFFECT-BASE-002 canonical-resolution l-to-effect-payload n-to-outcome-payload producer-row0")
    | else |> std/io:print.ln("RED LOWER-EFFECT-BASE-002 canonical-payload-resolution-regressed")

aburo/lowering:lower(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", mode: 0): l
|> if(l.nodecount == 4 and l.nodearms[0] == -1 and l.nodearms[1] == 0 and l.nodearms[2] == 0 and l.nodearms[3] == 1 and l.nodesteps[0] == 0 and l.nodesteps[1] == 0 and l.nodesteps[2] == 1 and l.nodesteps[3] == 0 and l.nodeedgefrom[0] == -1 and l.nodeedgefrom[1] == 0 and l.nodeedgefrom[2] == 1 and l.nodeedgefrom[3] == 0 and l.nodepipes[0] == 1 and l.nodepipes[1] == 1 and l.nodepipes[2] == 0 and l.nodepipes[3] == 0 and l.argresolveinvocations[1] == 1 and l.argresolvearms[1] == -1 and l.argresolvestarts[1] == 50 and l.argresolveends[1] == 51)
    | then |> std/io:print.ln("PASS LOWER-EFFECT-BASE-003 effect-body-chain consume-row1-count-row2 edge=row1-to-row2 c-resolves-to-alias@50..51")
    | else |> std/io:print.ln("RED LOWER-EFFECT-BASE-003 effect-body-chain-or-alias-resolution-regressed")
