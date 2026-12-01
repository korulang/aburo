// PARSE-API-ARGS — semantic typed argument-interior rows for lowering.
// The flat invocation argument span is not execution input: lowering needs
// owning invocation row, exact label and separator citations, typed value
// kind, exact value provenance, and enough field-access structure to keep the
// base reference distinct from the access path. kind 2 is deliberately
// reserved for literals until the value model rules literal spelling.
//~ run
//~ expect: PASS PARSE-API-ARGS-001 reference-row owner=1 label=value@24..29 sep=29..31 value=p@31..32
//~ expect: PASS PARSE-API-ARGS-002 access-row kind=3 value=p.floor@31..38 ref=p@31..32 dot=32..33 field=floor@33..38
//~ expect: PASS PARSE-API-ARGS-003 access-count=2 first-structure-preserved value=p.floor.x@31..40
//~ expect: PASS PARSE-API-ARGS-004 arm-body-row owner=1 label=value@37..42 reference=user@44..48
//~ expect: PASS PARSE-API-ARGS-005 count=65 overflow=1 capacity-evidence-explicit

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

aburo/parse_api:parse(source: "produce(): p |> consume(value: p)", mode: 0): p
|> if(p.argumentcount == 1 and p.argumentoverflow == 0 and p.argumentinvocations[0] == 1 and p.argumentordinals[0] == 0 and p.argumentlabelstarts[0] == 24 and p.argumentlabelends[0] == 29 and p.argumentseparatorstarts[0] == 29 and p.argumentseparatorends[0] == 31 and p.argumentvaluekinds[0] == 1 and p.argumentvaluestarts[0] == 31 and p.argumentvalueends[0] == 32 and p.argumentreferencestarts[0] == 31 and p.argumentreferenceends[0] == 32 and p.argumentdotstarts[0] == -1 and p.argumentdotends[0] == -1 and p.argumentfieldstarts[0] == -1 and p.argumentfieldends[0] == -1 and p.argumentfieldcounts[0] == 0)
    | then |> std/io:print.ln("PASS PARSE-API-ARGS-001 reference-row owner=1 label=value@24..29 sep=29..31 value=p@31..32")
    | else |> std/io:print.ln("RED PARSE-API-ARGS-001 reference-row-absent-or-wrong")

aburo/parse_api:parse(source: "produce(): p |> consume(value: p.floor)", mode: 0): p
|> if(p.argumentcount == 1 and p.argumentinvocations[0] == 1 and p.argumentlabelstarts[0] == 24 and p.argumentlabelends[0] == 29 and p.argumentseparatorstarts[0] == 29 and p.argumentseparatorends[0] == 31 and p.argumentvaluekinds[0] == 3 and p.argumentvaluestarts[0] == 31 and p.argumentvalueends[0] == 38 and p.argumentreferencestarts[0] == 31 and p.argumentreferenceends[0] == 32 and p.argumentdotstarts[0] == 32 and p.argumentdotends[0] == 33 and p.argumentfieldstarts[0] == 33 and p.argumentfieldends[0] == 38 and p.argumentfieldcounts[0] == 1)
    | then |> std/io:print.ln("PASS PARSE-API-ARGS-002 access-row kind=3 value=p.floor@31..38 ref=p@31..32 dot=32..33 field=floor@33..38")
    | else |> std/io:print.ln("RED PARSE-API-ARGS-002 access-row-absent-or-wrong")

aburo/parse_api:parse(source: "produce(): p |> consume(value: p.floor.x)", mode: 0): p
|> if(p.argumentcount == 1 and p.argumentvaluekinds[0] == 3 and p.argumentvaluestarts[0] == 31 and p.argumentvalueends[0] == 40 and p.argumentreferencestarts[0] == 31 and p.argumentreferenceends[0] == 32 and p.argumentdotstarts[0] == 32 and p.argumentdotends[0] == 33 and p.argumentfieldstarts[0] == 33 and p.argumentfieldends[0] == 38 and p.argumentfieldcounts[0] == 2)
    | then |> std/io:print.ln("PASS PARSE-API-ARGS-003 access-count=2 first-structure-preserved value=p.floor.x@31..40")
    | else |> std/io:print.ln("RED PARSE-API-ARGS-003 multi-access-structure-absent-or-wrong")

aburo/parse_api:parse(source: "fetch-user()\n| found user |> inspect(value: user)", mode: 0): p
|> if(p.argumentcount == 1 and p.argumentinvocations[0] == 1 and p.argumentordinals[0] == 0 and p.argumentlabelstarts[0] == 37 and p.argumentlabelends[0] == 42 and p.argumentseparatorstarts[0] == 42 and p.argumentseparatorends[0] == 44 and p.argumentvaluekinds[0] == 1 and p.argumentvaluestarts[0] == 44 and p.argumentvalueends[0] == 48 and p.argumentreferencestarts[0] == 44 and p.argumentreferenceends[0] == 48)
    | then |> std/io:print.ln("PASS PARSE-API-ARGS-004 arm-body-row owner=1 label=value@37..42 reference=user@44..48")
    | else |> std/io:print.ln("RED PARSE-API-ARGS-004 arm-body-row-absent-or-wrong")


aburo/parse_api:parse(source: "v(n: x) |> v(n: x) |> v(n: x) |> v(n: x)\nv(n: x) |> v(n: x) |> v(n: x) |> v(n: x)\nv(n: x) |> v(n: x) |> v(n: x) |> v(n: x)\nv(n: x) |> v(n: x) |> v(n: x) |> v(n: x)\nv(n: x) |> v(n: x) |> v(n: x) |> v(n: x)\nv(n: x) |> v(n: x) |> v(n: x) |> v(n: x)\nv(n: x) |> v(n: x) |> v(n: x) |> v(n: x)\nv(n: x) |> v(n: x) |> v(n: x) |> v(n: x)\nv(n: x) |> v(n: x) |> v(n: x) |> v(n: x)\nv(n: x) |> v(n: x) |> v(n: x) |> v(n: x)\nv(n: x) |> v(n: x) |> v(n: x) |> v(n: x)\nv(n: x) |> v(n: x) |> v(n: x) |> v(n: x)\nv(n: x) |> v(n: x) |> v(n: x) |> v(n: x)\nv(n: x) |> v(n: x) |> v(n: x) |> v(n: x)\nv(n: x) |> v(n: x) |> v(n: x) |> v(n: x)\nv(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x)", mode: 0): p
|> if(p.invocationcount == 65 and p.argumentcount == 65 and p.argumentoverflow == 1 and p.argumentinvocations[63] == 63 and p.argumentvaluekinds[63] == 1)
    | then |> std/io:print.ln("PASS PARSE-API-ARGS-005 count=65 overflow=1 capacity-evidence-explicit")
    | else |> std/io:print.ln("RED PARSE-API-ARGS-005 overflow-evidence-absent-or-wrong")
