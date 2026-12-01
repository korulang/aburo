// LOWERING-ARM-BODY-CHAIN — execution-red oracle for the next structural
// lowering slice, a multi-step chain inside one outcome arm body:
//
//   fetch-user()
//   | found user |> normalize(value: user): n |> inspect(value: n)
//
// Question pressured: does lowering normalize the parse rows pressured by
// lowering_arm_body_chain_parse_control.k into executable schedule evidence —
// correct arm ownership for both arm-body invocations, the structural
// continuation edge from the armless producer into the arm-body chain head,
// the ordered in-arm chain edge from normalize into inspect, and the two
// resolution edges joining the first reference to the arm payload
// introduction and the second reference to the explicit alias n — without
// evaluating, dispatching, reparsing, or byte scanning?
//
// This oracle pins ownership, in-arm chain connectivity, ordered steps, and
// resolution only. It does not pin outcome conditionality or routing
// semantics, contract validation, evaluator behavior, shadowing, or multi-arm
// scope: the row0→row1 and row1→row2 edges are structural connectivity
// evidence, never a claim about which arm fires or what value flows.
//
// Byte layout:
//   fetch-user=0..10  ()=10..12  newline=12..13
//   |=13..14  found=15..20  payload user=21..25  body pipe trivia=25..29
//   normalize=29..38  (=38..39  value=39..44  sep=44..46  ref user=46..50  )=50..51
//   alias colon=51..52  n=53..54  pipe trivia=54..58
//   inspect=58..65  (=65..66  value=66..71  sep=71..73  ref n=73..74  )=74..75
//~ run
//~ expect: PASS LOWER-ABCHAIN-001 schedule-rows=3 arm-ownership root=-1 normalize-arm=0 inspect-arm=0 steps=0,0,1 alias=n@53..54-on-row1
//~ expect: PASS LOWER-ABCHAIN-002 connectivity producer=row0 arm-chain-head=row1 in-arm-edge=row1-to-row2 terminal-inspect
//~ expect: PASS LOWER-ABCHAIN-003 argument-edges user@46..50-on-row1 n@73..74-on-row2 exact-provenance
//~ expect: PASS LOWER-ABCHAIN-004 payload-resolution user@46..50-to-introduction-user@21..25 producer=row0 arm=0
//~ expect: PASS LOWER-ABCHAIN-005 alias-resolution n@73..74-to-introduction-n@53..54 invocation=row1 never-payload

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

// LOWER-ABCHAIN-001 — three ordered schedule rows in one item. Arm ownership
// is exact: the root producer is outside any arm body (-1); BOTH normalize
// and inspect are owned by outcome arm row 0. Ordered steps survive as rows:
// the arm-body chain head normalize is step 0, its successor inspect is step
// 1. The explicit alias introduction n@53..54 is normalize's binding evidence
// (kind 1); root and inspect introduce no explicit binding (kind 0, -1 spans).
aburo/lowering:lower(source: "fetch-user()\n| found user |> normalize(value: user): n |> inspect(value: n)", mode: 0): l
|> if(l.nodecount == 3 and l.nodeitems[0] == 0 and l.nodeitems[1] == 0 and l.nodeitems[2] == 0 and l.nodearms[0] == -1 and l.nodearms[1] == 0 and l.nodearms[2] == 0 and l.nodesteps[0] == 0 and l.nodesteps[1] == 0 and l.nodesteps[2] == 1 and l.nodeverbstarts[0] == 0 and l.nodeverbends[0] == 10 and l.nodecallstarts[0] == 0 and l.nodecallends[0] == 12 and l.nodeverbstarts[1] == 29 and l.nodeverbends[1] == 38 and l.nodecallstarts[1] == 29 and l.nodecallends[1] == 51 and l.nodeverbstarts[2] == 58 and l.nodeverbends[2] == 65 and l.nodecallstarts[2] == 58 and l.nodecallends[2] == 75 and l.nodealiasstarts[0] == -1 and l.nodealiasends[0] == -1 and l.nodebindingkinds[0] == 0 and l.nodealiasstarts[1] == 53 and l.nodealiasends[1] == 54 and l.nodebindingkinds[1] == 1 and l.nodealiasstarts[2] == -1 and l.nodealiasends[2] == -1 and l.nodebindingkinds[2] == 0 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS LOWER-ABCHAIN-001 schedule-rows=3 arm-ownership root=-1 normalize-arm=0 inspect-arm=0 steps=0,0,1 alias=n@53..54-on-row1")
    | else |> std/io:print.ln("RED LOWER-ABCHAIN-001 wrong-arm-body-chain-schedule-rows")

// LOWER-ABCHAIN-002 — structural continuation connectivity: producer row 0
// feeds the arm-body chain head row1 (edgefrom=0); row1 feeds row2 through
// the in-arm chain pipe (edgefrom=1); row 0 has no producer; both row0 and
// row1 carry pipe crossings and terminal inspect row2 carries none.
// Connectivity only — never outcome routing, contract validation, or runtime
// branch selection.
aburo/lowering:lower(source: "fetch-user()\n| found user |> normalize(value: user): n |> inspect(value: n)", mode: 0): l
|> if(l.nodeedgefrom[0] == -1 and l.nodeedgefrom[1] == 0 and l.nodeedgefrom[2] == 1 and l.nodepipes[0] == 1 and l.nodepipes[1] == 1 and l.nodepipes[2] == 0)
    | then |> std/io:print.ln("PASS LOWER-ABCHAIN-002 connectivity producer=row0 arm-chain-head=row1 in-arm-edge=row1-to-row2 terminal-inspect")
    | else |> std/io:print.ln("RED LOWER-ABCHAIN-002 wrong-arm-body-chain-connectivity")

// LOWER-ABCHAIN-003 — both typed argument interiors cross onto their owning
// schedule rows with exact provenance: value@39..44 / separator 44..46 /
// binding reference user@46..50 on row1; value@66..71 / separator 71..73 /
// binding reference n@73..74 on row2.
aburo/lowering:lower(source: "fetch-user()\n| found user |> normalize(value: user): n |> inspect(value: n)", mode: 0): l
|> if(l.argcount == 2 and l.argnodes[0] == 1 and l.argnodes[1] == 2 and l.arglabelstarts[0] == 39 and l.arglabelends[0] == 44 and l.argsepstarts[0] == 44 and l.argsepends[0] == 46 and l.argvaluekinds[0] == 1 and l.argvaluestarts[0] == 46 and l.argvalueends[0] == 50 and l.arglabelstarts[1] == 66 and l.arglabelends[1] == 71 and l.argsepstarts[1] == 71 and l.argsepends[1] == 73 and l.argvaluekinds[1] == 1 and l.argvaluestarts[1] == 73 and l.argvalueends[1] == 74)
    | then |> std/io:print.ln("PASS LOWER-ABCHAIN-003 argument-edges user@46..50-on-row1 n@73..74-on-row2 exact-provenance")
    | else |> std/io:print.ln("RED LOWER-ABCHAIN-003 wrong-arm-body-chain-argument-edges")

// LOWER-ABCHAIN-004 — the first reference user@46..50 resolves structurally
// to the found arm's payload introduction user@21..25. The invocation half of
// the edge is the armless producer row 0; the arm half is arm row 0. The
// introducing site is the arm payload span, never a value or bridge
// reference.
aburo/lowering:lower(source: "fetch-user()\n| found user |> normalize(value: user): n |> inspect(value: n)", mode: 0): l
|> if(l.argresolveinvocations[0] == 0 and l.argresolvearms[0] == 0 and l.argresolvestarts[0] == 21 and l.argresolveends[0] == 25)
    | then |> std/io:print.ln("PASS LOWER-ABCHAIN-004 payload-resolution user@46..50-to-introduction-user@21..25 producer=row0 arm=0")
    | else |> std/io:print.ln("RED LOWER-ABCHAIN-004 missing-arm-payload-resolution-edge")

// LOWER-ABCHAIN-005 — the second reference n@73..74 resolves structurally to
// the explicit alias introduction n@53..54 on schedule row 1 — the chain's
// own preceding step inside the same arm body. The arm half of this edge is
// -1: an explicit invocation alias is not an arm payload introduction, and
// the resolution never confuses the two introduction kinds nor resolves the
// payload spelling backward into the alias.
aburo/lowering:lower(source: "fetch-user()\n| found user |> normalize(value: user): n |> inspect(value: n)", mode: 0): l
|> if(l.argresolveinvocations[1] == 1 and l.argresolvearms[1] == -1 and l.argresolvestarts[1] == 53 and l.argresolveends[1] == 54)
    | then |> std/io:print.ln("PASS LOWER-ABCHAIN-005 alias-resolution n@73..74-to-introduction-n@53..54 invocation=row1 never-payload")
    | else |> std/io:print.ln("RED LOWER-ABCHAIN-005 wrong-explicit-alias-resolution-edge")
