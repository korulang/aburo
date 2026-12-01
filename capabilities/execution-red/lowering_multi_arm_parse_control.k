// LOWERING-MULTI-ARM-PARSE-CONTROL — seam-attribution control for the
// two-outcome-arm lowering oracle over:
//
//   fetch-user()
//   | found user |> inspect(value: user)
//   | missing hole |> report(value: hole)
//
// Green means parse_api already exposes every structural input this narrow
// vertical needs: one item spanning all three lines, two outcome-arm rows in
// scan order with their distinct payload introductions, three invocation rows
// whose arm ownership distinguishes the armless root producer (arm -1) from
// each arm-body invocation (arms 0 and 1), and both typed argument interiors.
// No parse evidence row is missing for this exact vertical. If this control
// goes red, reds in the multi-arm lowering oracle are upstream parse-evidence
// reds until reclassified.
//
// Byte layout:
//   fetch-user=0..10  ()=10..12  newline=12..13
//   arm0 |=13..14  found=15..20  payload user=21..25  body=25..49
//   inspect=29..36  value=37..42  sep=42..44  reference user=44..48  )=48..49
//   newline=49..50
//   arm1 |=50..51  missing=52..59  payload hole=60..64  body=64..87
//   report=68..74  value=75..80  sep=80..82  reference hole=82..86  )=86..87
//~ run
//~ expect: PASS LOWERING-MULTI-ARM-PARSE-CONTROL evidence-available item=0..87 arms=2 invocations=3 payload=user@21..25,hole@60..64 references=44..48,82..86

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/parse_api
import std/io

aburo/parse_api:parse(source: "fetch-user()\n| found user |> inspect(value: user)\n| missing hole |> report(value: hole)", mode: 0): p
|> if(p.itemcount == 1 and p.itemstarts[0] == 0 and p.itemends[0] == 87 and p.itemmalformed[0] == 0 and p.itemunboundchain[0] == 0 and p.armcount == 2 and p.armitems[0] == 0 and p.armitems[1] == 0 and p.armkinds[0] == 0 and p.armkinds[1] == 0 and p.armstarts[0] == 13 and p.armends[0] == 49 and p.armstarts[1] == 50 and p.armends[1] == 87 and p.namestarts[0] == 15 and p.nameends[0] == 20 and p.namestarts[1] == 52 and p.nameends[1] == 59 and p.payloadstarts[0] == 21 and p.payloadends[0] == 25 and p.payloadstarts[1] == 60 and p.payloadends[1] == 64 and p.bodystarts[0] == 25 and p.bodyends[0] == 49 and p.bodystarts[1] == 64 and p.bodyends[1] == 87 and p.invocationcount == 3 and p.invocationitems[0] == 0 and p.invocationitems[1] == 0 and p.invocationitems[2] == 0 and p.invocationsteps[0] == 0 and p.invocationsteps[1] == 0 and p.invocationsteps[2] == 0 and p.invocationarms[0] == -1 and p.invocationarms[1] == 0 and p.invocationarms[2] == 1 and p.verbstarts[0] == 0 and p.verbends[0] == 10 and p.callstarts[0] == 0 and p.callends[0] == 12 and p.verbstarts[1] == 29 and p.verbends[1] == 36 and p.callstarts[1] == 29 and p.callends[1] == 49 and p.verbstarts[2] == 68 and p.verbends[2] == 74 and p.callstarts[2] == 68 and p.callends[2] == 87 and p.bindstarts[0] == -1 and p.bindstarts[1] == -1 and p.bindstarts[2] == -1 and p.argumentcount == 2 and p.argumentinvocations[0] == 1 and p.argumentinvocations[1] == 2 and p.argumentlabelstarts[0] == 37 and p.argumentlabelends[0] == 42 and p.argumentlabelstarts[1] == 75 and p.argumentlabelends[1] == 80 and p.argumentseparatorstarts[0] == 42 and p.argumentseparatorends[0] == 44 and p.argumentseparatorstarts[1] == 80 and p.argumentseparatorends[1] == 82 and p.argumentvaluekinds[0] == 1 and p.argumentvaluekinds[1] == 1 and p.argumentvaluestarts[0] == 44 and p.argumentvalueends[0] == 48 and p.argumentvaluestarts[1] == 82 and p.argumentvalueends[1] == 86 and p.argumentreferencestarts[0] == 44 and p.argumentreferenceends[0] == 48 and p.argumentreferencestarts[1] == 82 and p.argumentreferenceends[1] == 86)
    | then |> std/io:print.ln("PASS LOWERING-MULTI-ARM-PARSE-CONTROL evidence-available item=0..87 arms=2 invocations=3 payload=user@21..25,hole@60..64 references=44..48,82..86")
    | else |> std/io:print.ln("RED LOWERING-MULTI-ARM-PARSE-CONTROL parse-evidence-regressed")
