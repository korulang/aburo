// LOWERING-ARM-PARSE-CONTROL — seam-attribution control for the leading-arm
// lowering oracle over:
//
//   fetch-user()
//   | found user |> inspect(value: user)
//
// Green means parse_api already exposes every structural input this narrow
// vertical needs: the root invocation row, the leading outcome-arm row and
// payload introduction, the arm-body invocation row owned by that arm, and the
// typed argument interior for user@44..48. No parse evidence row is missing
// for this exact vertical: in the scan order pinned here row 0 is the sole
// armless producer preceding arm row 0, so lowering can normalize the producer
// edge without reparsing or byte scanning. If this control goes red, reds in
// the lowering arm oracle are upstream parse-evidence reds until reclassified.
//~ run
//~ expect: PASS LOWERING-ARM-PARSE-CONTROL evidence-available producer=row0 arm=row0-body-owner=row1 payload=user@21..25 reference=user@44..48

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/parse_api
import std/io

aburo/parse_api:parse(source: "fetch-user()\n| found user |> inspect(value: user)", mode: 0): p
|> if(p.itemcount == 1 and p.itemstarts[0] == 0 and p.itemends[0] == 49 and p.itemmalformed[0] == 0 and p.itemunboundchain[0] == 0 and p.armcount == 1 and p.armitems[0] == 0 and p.armkinds[0] == 0 and p.armstarts[0] == 13 and p.armends[0] == 49 and p.kindstarts[0] == 13 and p.kindends[0] == 14 and p.namestarts[0] == 15 and p.nameends[0] == 20 and p.payloadstarts[0] == 21 and p.payloadends[0] == 25 and p.bodystarts[0] == 25 and p.bodyends[0] == 49 and p.invocationcount == 2 and p.invocationitems[0] == 0 and p.invocationitems[1] == 0 and p.invocationsteps[0] == 0 and p.invocationsteps[1] == 0 and p.invocationarms[0] == -1 and p.invocationarms[1] == 0 and p.verbstarts[0] == 0 and p.verbends[0] == 10 and p.callstarts[0] == 0 and p.callends[0] == 12 and p.bindstarts[0] == -1 and p.verbstarts[1] == 29 and p.verbends[1] == 36 and p.callstarts[1] == 29 and p.callends[1] == 49 and p.bindstarts[1] == -1 and p.argumentcount == 1 and p.argumentinvocations[0] == 1 and p.argumentordinals[0] == 0 and p.argumentlabelstarts[0] == 37 and p.argumentlabelends[0] == 42 and p.argumentseparatorstarts[0] == 42 and p.argumentseparatorends[0] == 44 and p.argumentvaluekinds[0] == 1 and p.argumentvaluestarts[0] == 44 and p.argumentvalueends[0] == 48 and p.argumentreferencestarts[0] == 44 and p.argumentreferenceends[0] == 48)
    | then |> std/io:print.ln("PASS LOWERING-ARM-PARSE-CONTROL evidence-available producer=row0 arm=row0-body-owner=row1 payload=user@21..25 reference=user@44..48")
    | else |> std/io:print.ln("RED LOWERING-ARM-PARSE-CONTROL parse-evidence-regressed")
