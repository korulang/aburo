// LOWERING-ARM-BODY-CHAIN-PARSE-CONTROL — seam-attribution control for the
// arm-body chain lowering oracle over:
//
//   fetch-user()
//   | found user |> normalize(value: user): n |> inspect(value: n)
//
// Green means parse_api already exposes every structural input this narrow
// vertical needs: one item spanning both lines, one outcome-arm row with its
// payload introduction user@21..25, three invocation rows whose arm ownership
// distinguishes the armless root producer (arm -1) from both arm-body
// invocations (arm 0), ordered in-arm chain steps (normalize step 0, inspect
// step 1), the explicit alias introduction n@53..54 on the normalize row, and
// both typed argument interiors with exact provenance. If this control is red,
// reds in the arm-body chain lowering oracle are upstream parse-evidence reds
// until reclassified.
//
// First measured 2026-12-02: RED. The strict grammar slice in src/itemizer.k
// does not admit explicit alias introduction after a non-leading call: tail
// and armbody productions only continue with `pipe call`, never
// `pipe call bindsep binding`, so a mid-chain `: n` is malformed structure
// inside arm bodies and outside them alike (measured: the alias-less chain
// `| found user |> normalize(value: user) |> inspect(value: user)` parses
// clean with steps 0,0,1; the same chain with `: n` on normalize is
// malformed=1, and even the armless `produce(): p |> consume(value: p): c |>
// inspect(value: c)` is malformed=1). The gap is missing parse evidence in
// the strict grammar slice, not lowering behavior and not surface schema.
//
// Byte layout:
//   fetch-user=0..10  ()=10..12  newline=12..13
//   |=13..14  found=15..20  payload user=21..25  body pipe trivia=25..29
//   normalize=29..38  (=38..39  value=39..44  sep=44..46  ref user=46..50  )=50..51
//   alias colon=51..52  n=53..54  pipe trivia=54..58
//   inspect=58..65  (=65..66  value=66..71  sep=71..73  ref n=73..74  )=74..75
//~ run
//~ expect: PASS LOWERING-ARM-BODY-CHAIN-PARSE-CONTROL evidence-available item=0..75 arm=1 invocations=3 steps=0,0,1 payload=user@21..25 alias=n@53..54 references=46..50,73..74

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/parse_api
import std/io

aburo/parse_api:parse(source: "fetch-user()\n| found user |> normalize(value: user): n |> inspect(value: n)", mode: 0): p
|> if(p.itemcount == 1 and p.itemstarts[0] == 0 and p.itemends[0] == 75 and p.itemmalformed[0] == 0 and p.itemunboundchain[0] == 0 and p.armcount == 1 and p.armitems[0] == 0 and p.armkinds[0] == 0 and p.armstarts[0] == 13 and p.armends[0] == 75 and p.namestarts[0] == 15 and p.nameends[0] == 20 and p.payloadstarts[0] == 21 and p.payloadends[0] == 25 and p.bodystarts[0] == 25 and p.bodyends[0] == 75 and p.invocationcount == 3 and p.invocationitems[0] == 0 and p.invocationitems[1] == 0 and p.invocationitems[2] == 0 and p.invocationsteps[0] == 0 and p.invocationsteps[1] == 0 and p.invocationsteps[2] == 1 and p.invocationarms[0] == -1 and p.invocationarms[1] == 0 and p.invocationarms[2] == 0 and p.verbstarts[0] == 0 and p.verbends[0] == 10 and p.callstarts[0] == 0 and p.callends[0] == 12 and p.bindstarts[0] == -1 and p.verbstarts[1] == 29 and p.verbends[1] == 38 and p.callstarts[1] == 29 and p.callends[1] == 51 and p.bindstarts[1] == 53 and p.bindends[1] == 54 and p.verbstarts[2] == 58 and p.verbends[2] == 65 and p.callstarts[2] == 58 and p.callends[2] == 75 and p.bindstarts[2] == -1 and p.argumentcount == 2 and p.argumentinvocations[0] == 1 and p.argumentinvocations[1] == 2 and p.argumentlabelstarts[0] == 39 and p.argumentlabelends[0] == 44 and p.argumentseparatorstarts[0] == 44 and p.argumentseparatorends[0] == 46 and p.argumentvaluekinds[0] == 1 and p.argumentvaluestarts[0] == 46 and p.argumentvalueends[0] == 50 and p.argumentreferencestarts[0] == 46 and p.argumentreferenceends[0] == 50 and p.argumentlabelstarts[1] == 66 and p.argumentlabelends[1] == 71 and p.argumentseparatorstarts[1] == 71 and p.argumentseparatorends[1] == 73 and p.argumentvaluekinds[1] == 1 and p.argumentvaluestarts[1] == 73 and p.argumentvalueends[1] == 74 and p.argumentreferencestarts[1] == 73 and p.argumentreferenceends[1] == 74)
    | then |> std/io:print.ln("PASS LOWERING-ARM-BODY-CHAIN-PARSE-CONTROL evidence-available item=0..75 arm=1 invocations=3 steps=0,0,1 payload=user@21..25 alias=n@53..54 references=46..50,73..74")
    | else |> std/io:print.ln("RED LOWERING-ARM-BODY-CHAIN-PARSE-CONTROL parse-evidence-missing")
