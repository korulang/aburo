// LOWERING-ARM-CHAIN — execution-red oracle for the documented lowering limit
// behind multi-line leading arms and arm-body argument resolution:
//
//   fetch-user()
//   | found user |> inspect(value: user)
//
// Question pressured: does lowering normalize the parse rows already proven by
// lowering_arm_parse_control.k into executable schedule evidence — the root
// invocation, the outcome-arm body invocation owned by arm row 0, the
// structural continuation edge from fetch-user into inspect, and the resolution
// edge joining argument reference user@44..48 to arm-payload introduction
// user@21..25 — without evaluating, dispatching, reparsing, or byte scanning?
//
// This file uses only fields present in today's lowering record. It therefore
// cannot pin arm ownership itself: `nodearms` and `argresolvearms` are the
// missing lowering-output rows pinned by lowering_arm_surface_oracle.k. The
// pipe/edge assertions here are structural connectivity only. They do not say
// the continuation is unconditional; outcome routing is impossible to represent
// honestly until arm ownership crosses the lowering seam.
//
// Byte layout:
//   fetch-user=0..10  ()=10..12  newline=12..13
//   |=13..14  found=15..20  payload user=21..25  body pipe=25..29
//   inspect=29..36  (=36..37  value=37..42  sep=42..44
//   reference user=44..48  )=48..49
//~ run
//~ expect: PASS LOWER-ARM-001 schedule-rows=2 ordered fetch-user@0..10-step0 inspect@29..36-arm-body-step0
//~ expect: PASS LOWER-ARM-002 continuation-edge producer=row0 consumer=row1 root-edge=-1 terminal-consumer-pipe=0
//~ expect: PASS LOWER-ARM-003 argument-edge owner=row1 label=value@37..42 reference=user@44..48
//~ expect: PASS LOWER-ARM-004 resolution-edge reference=user@44..48 introduction=user@21..25 producer-invocation=row0

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

// LOWER-ARM-001 — two ordered schedule rows in one item. The root invocation
// and the arm-body invocation are both local step 0 because parse steps are
// line-local; ordering and ownership must survive as rows, not be invented by
// scanning source text again.
aburo/lowering:lower(source: "fetch-user()\n| found user |> inspect(value: user)", mode: 0): l
|> if(l.nodecount == 2 and l.nodeitems[0] == 0 and l.nodeitems[1] == 0 and l.nodesteps[0] == 0 and l.nodesteps[1] == 0 and l.nodeverbstarts[0] == 0 and l.nodeverbends[0] == 10 and l.nodecallstarts[0] == 0 and l.nodecallends[0] == 12 and l.nodeverbstarts[1] == 29 and l.nodeverbends[1] == 36 and l.nodecallstarts[1] == 29 and l.nodecallends[1] == 49 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS LOWER-ARM-001 schedule-rows=2 ordered fetch-user@0..10-step0 inspect@29..36-arm-body-step0")
    | else |> std/io:print.ln("RED LOWER-ARM-001 wrong-arm-schedule-rows")

// LOWER-ARM-002 — structural continuation edge: fetch-user row 0 feeds the
// first inspect row 1 through the leading outcome arm's body pipe. Row 0 has
// no producer; row 1 is terminal inside this one-invocation arm body. This is
// connectivity evidence only; its outcome conditionality requires the missing
// arm-ownership rows pinned separately.
aburo/lowering:lower(source: "fetch-user()\n| found user |> inspect(value: user)", mode: 0): l
|> if(l.nodeedgefrom[0] == -1 and l.nodeedgefrom[1] == 0 and l.nodepipes[0] == 1 and l.nodepipes[1] == 0)
    | then |> std/io:print.ln("PASS LOWER-ARM-002 continuation-edge producer=row0 consumer=row1 root-edge=-1 terminal-consumer-pipe=0")
    | else |> std/io:print.ln("RED LOWER-ARM-002 missing-arm-continuation-edge")

// LOWER-ARM-003 — the typed argument interior crosses onto schedule row 1:
// field label value@37..42, separator/trivia 42..44, binding-reference value
// user@44..48. Exact provenance is execution input, not shredder output.
aburo/lowering:lower(source: "fetch-user()\n| found user |> inspect(value: user)", mode: 0): l
|> if(l.argcount == 1 and l.argnodes[0] == 1 and l.arglabelstarts[0] == 37 and l.arglabelends[0] == 42 and l.argsepstarts[0] == 42 and l.argsepends[0] == 44 and l.argvaluekinds[0] == 1 and l.argvaluestarts[0] == 44 and l.argvalueends[0] == 48)
    | then |> std/io:print.ln("PASS LOWER-ARM-003 argument-edge owner=row1 label=value@37..42 reference=user@44..48")
    | else |> std/io:print.ln("RED LOWER-ARM-003 wrong-arm-argument-edge")

// LOWER-ARM-004 — user@44..48 resolves structurally to the arm-payload
// introduction user@21..25. The payload is produced by the invocation whose
// outcome arm this is — schedule row 0 — while the introducing site is the arm
// payload span, never a value or bridge reference. The arm-row half of this
// edge cannot be represented in today's schema and is pinned in the surface
// oracle; even the producer/span half is absent in current lowering.
aburo/lowering:lower(source: "fetch-user()\n| found user |> inspect(value: user)", mode: 0): l
|> if(l.argresolveinvocations[0] == 0 and l.argresolvestarts[0] == 21 and l.argresolveends[0] == 25)
    | then |> std/io:print.ln("PASS LOWER-ARM-004 resolution-edge reference=user@44..48 introduction=user@21..25 producer-invocation=row0")
    | else |> std/io:print.ln("RED LOWER-ARM-004 missing-arm-payload-resolution-edge")
