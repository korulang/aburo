// LOWERING-MULTI-ARM — execution-red oracle for the narrow two-outcome-arm
// vertical (SPEC C-009, alternative handling arms in one item):
//
//   fetch-user()
//   | found user |> inspect(value: user)
//   | missing hole |> report(value: hole)
//
// Question pressured: does lowering normalize the parse rows already proven
// by lowering_multi_arm_parse_control.k into executable schedule evidence —
// correct arm ownership for both arm bodies, structural continuation edges
// from the armless producer into BOTH arm-body first nodes, and payload
// resolution separately within each arm — without evaluating, dispatching,
// reparsing, or byte scanning?
//
// This oracle pins ownership, connectivity, and resolution only. It does not
// pin outcome conditionality or routing semantics, contract coverage, runtime
// branch selection, or evaluator behavior: the row0→row1 and row0→row2 edges
// are structural connectivity evidence that the producer feeds both arm-body
// chains, never a claim about which arm fires.
//
// Byte layout:
//   fetch-user=0..10  ()=10..12  newline=12..13
//   arm0 |=13..14  found=15..20  payload user=21..25  body=25..49
//   inspect=29..36  value=37..42  sep=42..44  reference user=44..48  )=48..49
//   newline=49..50
//   arm1 |=50..51  missing=52..59  payload hole=60..64  body=64..87
//   report=68..74  value=75..80  sep=80..82  reference hole=82..86  )=86..87
//~ run
//~ expect: PASS LOWER-MARM-001 schedule-rows=3 arm-ownership root=-1 inspect-arm=0 report-arm=1
//~ expect: PASS LOWER-MARM-002 continuation-edges producer=row0 consumers=row1,row2 root-edge=-1 arm-bodies-terminal
//~ expect: PASS LOWER-MARM-003 per-arm-resolution user->found-payload@21..25-arm0 hole->missing-payload@60..64-arm1 producer=row0
//~ expect: PASS LOWER-MARM-004 no-cross-arm-contamination user-in-missing-arm-body unresolved

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

// LOWER-MARM-001 — three ordered schedule rows in one item. Arm ownership is
// exact: the root producer is outside any arm body (-1), inspect is owned by
// outcome arm row 0, report by outcome arm row 1. Without this ownership the
// continuation edges are indistinguishable from unconditional chain dataflow.
aburo/lowering:lower(source: "fetch-user()\n| found user |> inspect(value: user)\n| missing hole |> report(value: hole)", mode: 0): l
|> if(l.nodecount == 3 and l.nodeitems[0] == 0 and l.nodeitems[1] == 0 and l.nodeitems[2] == 0 and l.nodearms[0] == -1 and l.nodearms[1] == 0 and l.nodearms[2] == 1 and l.nodeverbstarts[0] == 0 and l.nodeverbends[0] == 10 and l.nodecallstarts[0] == 0 and l.nodecallends[0] == 12 and l.nodeverbstarts[1] == 29 and l.nodeverbends[1] == 36 and l.nodecallstarts[1] == 29 and l.nodecallends[1] == 49 and l.nodeverbstarts[2] == 68 and l.nodeverbends[2] == 74 and l.nodecallstarts[2] == 68 and l.nodecallends[2] == 87 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS LOWER-MARM-001 schedule-rows=3 arm-ownership root=-1 inspect-arm=0 report-arm=1")
    | else |> std/io:print.ln("RED LOWER-MARM-001 wrong-multi-arm-schedule-rows")

// LOWER-MARM-002 — structural continuation connectivity: producer row 0 feeds
// the first node of EACH arm body (row1 edgefrom=0, row2 edgefrom=0); row 0
// itself has no producer; both arm-body single-invocation chains are terminal
// (no pipe crossing out of either body). Connectivity only — never outcome
// routing or runtime branch selection.
aburo/lowering:lower(source: "fetch-user()\n| found user |> inspect(value: user)\n| missing hole |> report(value: hole)", mode: 0): l
|> if(l.nodeedgefrom[0] == -1 and l.nodeedgefrom[1] == 0 and l.nodeedgefrom[2] == 0 and l.nodepipes[0] == 1 and l.nodepipes[1] == 0 and l.nodepipes[2] == 0)
    | then |> std/io:print.ln("PASS LOWER-MARM-002 continuation-edges producer=row0 consumers=row1,row2 root-edge=-1 arm-bodies-terminal")
    | else |> std/io:print.ln("RED LOWER-MARM-002 wrong-multi-arm-continuation-edges")

// LOWER-MARM-003 — per-arm payload resolution. The reference user@44..48 in
// arm 0's body resolves to the found arm's payload introduction user@21..25
// (resolution arm row 0); the reference hole@82..86 in arm 1's body resolves
// to the missing arm's payload introduction hole@60..64 (resolution arm row
// 1). Both invocation halves join the armless producer row 0. Each resolution
// stays inside its own arm: distinct spans, distinct arm rows.
aburo/lowering:lower(source: "fetch-user()\n| found user |> inspect(value: user)\n| missing hole |> report(value: hole)", mode: 0): l
|> if(l.argcount == 2 and l.argnodes[0] == 1 and l.argnodes[1] == 2 and l.argresolveinvocations[0] == 0 and l.argresolvearms[0] == 0 and l.argresolvestarts[0] == 21 and l.argresolveends[0] == 25 and l.argresolveinvocations[1] == 0 and l.argresolvearms[1] == 1 and l.argresolvestarts[1] == 60 and l.argresolveends[1] == 64)
    | then |> std/io:print.ln("PASS LOWER-MARM-003 per-arm-resolution user->found-payload@21..25-arm0 hole->missing-payload@60..64-arm1 producer=row0")
    | else |> std/io:print.ln("RED LOWER-MARM-003 wrong-per-arm-resolution")

// LOWER-MARM-004 — cross-arm contamination negative control: same vertical
// except the missing arm's body references user@82..86, the OTHER arm's
// payload spelling. That reference must not resolve to arm 0's payload
// introduction — an arm body may join only its own arm's payload (or a
// preceding explicit alias, of which there are none here). Resolution rows
// stay -1: unresolved is honest lowering evidence; borrowing a sibling arm's
// payload would be contamination.
aburo/lowering:lower(source: "fetch-user()\n| found user |> inspect(value: user)\n| missing hole |> report(value: user)", mode: 0): l
|> if(l.argcount == 2 and l.argresolveinvocations[1] == -1 and l.argresolvearms[1] == -1 and l.argresolvestarts[1] == -1 and l.argresolveends[1] == -1)
    | then |> std/io:print.ln("PASS LOWER-MARM-004 no-cross-arm-contamination user-in-missing-arm-body unresolved")
    | else |> std/io:print.ln("RED LOWER-MARM-004 cross-arm-resolution-contamination")
