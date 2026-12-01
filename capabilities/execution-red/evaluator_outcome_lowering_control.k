// EVALUATOR-OUTCOME-LOWERING-CONTROL — seam-attribution control for
// evaluator outcome-arm routing over the already-green two-arm lowering
// vertical:
//
//   fetch-user()
//   | found user |> inspect(value: user)
//   | missing hole |> report(value: hole)
//
// Green means lowering already exposes every structural fact the routing
// oracle is allowed to consume: one armless producer row, exactly owned arm
// body rows keyed by stable lowering arm row, structural continuation edges,
// and per-arm payload-resolution edges whose invocation half is the producer
// and whose arm half is the payload-introducing arm. Outcome SPELLING joins
// and contract coverage are deliberately abstracted out of this lane: the
// oracle supplies armoutcomes rows indexed by these lowering arm rows. If
// this control goes red, evaluator outcome-routing reds are upstream
// lowering-evidence reds until reclassified.
//
// The third probe also pins the sibling-item schedule shape needed for the
// failure-isolation oracle: rows 0/1/2 belong to item 0 and the trailing
// marker row belongs to item 1 outside all arms.
//~ run
//~ expect: PASS OUTCOME-EVAL-LOWERING-CONTROL-001 structural-arm-evidence available ownership+continuation+payload-resolution
//~ expect: PASS OUTCOME-EVAL-LOWERING-CONTROL-002 reversed-arm-order structural-row-identities-remain-explicit
//~ expect: PASS OUTCOME-EVAL-LOWERING-CONTROL-003 sibling-item-schedule-evidence rows0-2-item0 row3-item1

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

aburo/lowering:lower(source: "fetch-user()\n| found user |> inspect(value: user)\n| missing hole |> report(value: hole)", mode: 0): l
|> if(l.nodecount == 3 and l.nodeitems[0] == 0 and l.nodeitems[1] == 0 and l.nodeitems[2] == 0 and l.nodearms[0] == -1 and l.nodearms[1] == 0 and l.nodearms[2] == 1 and l.nodeedgefrom[0] == -1 and l.nodeedgefrom[1] == 0 and l.nodeedgefrom[2] == 0 and l.argcount == 2 and l.argnodes[0] == 1 and l.argnodes[1] == 2 and l.argresolveinvocations[0] == 0 and l.argresolvearms[0] == 0 and l.argresolvestarts[0] == 21 and l.argresolveends[0] == 25 and l.argresolveinvocations[1] == 0 and l.argresolvearms[1] == 1 and l.argresolvestarts[1] == 60 and l.argresolveends[1] == 64 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS OUTCOME-EVAL-LOWERING-CONTROL-001 structural-arm-evidence available ownership+continuation+payload-resolution")
    | else |> std/io:print.ln("RED OUTCOME-EVAL-LOWERING-CONTROL-001 lowering-evidence-regressed")

aburo/lowering:lower(source: "fetch-user()\n| missing hole |> report(value: hole)\n| found user |> inspect(value: user)", mode: 0): l
|> if(l.nodecount == 3 and l.nodearms[0] == -1 and l.nodearms[1] == 0 and l.nodearms[2] == 1 and l.nodeedgefrom[1] == 0 and l.nodeedgefrom[2] == 0 and l.argcount == 2 and l.argnodes[0] == 1 and l.argnodes[1] == 2 and l.argresolveinvocations[0] == 0 and l.argresolvearms[0] == 0 and l.argresolveinvocations[1] == 0 and l.argresolvearms[1] == 1 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS OUTCOME-EVAL-LOWERING-CONTROL-002 reversed-arm-order structural-row-identities-remain-explicit")
    | else |> std/io:print.ln("RED OUTCOME-EVAL-LOWERING-CONTROL-002 reversed-arm-structure-regressed")

aburo/lowering:lower(source: "fetch-user()\n| found user |> bogosity(value: user)\n| missing hole |> report(value: hole)\nmarker()", mode: 0): l
|> if(l.nodecount == 4 and l.nodeitems[0] == 0 and l.nodeitems[1] == 0 and l.nodeitems[2] == 0 and l.nodeitems[3] == 1 and l.nodearms[0] == -1 and l.nodearms[1] == 0 and l.nodearms[2] == 1 and l.nodearms[3] == -1 and l.nodeedgefrom[3] == -1 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS OUTCOME-EVAL-LOWERING-CONTROL-003 sibling-item-schedule-evidence rows0-2-item0 row3-item1")
    | else |> std/io:print.ln("RED OUTCOME-EVAL-LOWERING-CONTROL-003 sibling-item-structure-missing")
