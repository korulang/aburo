// FA-PARSE-CONTROL — seam-attribution control for the field-access vertical,
// tracer shape `produce(): p |> consume(value: p.floor)`.
//
// Question pressured: is the parse seam already carrying every structural
// fact the execution-input slice needs — typed kind 3, whole-path span, base
// reference span distinct from the path, dot citation, first field segment
// provenance, and access depth — so that any red in the lowering oracle is
// attributable to the lowering schema/behavior and never to missing parse
// evidence? This control must stay green under every honest implementation;
// if it ever goes red the attribution of the lowering oracle's red flips to
// the parse seam and the oracle must be re-read in that light.
//
// Byte layout of the tracer:
//   produce=0..7  ()=7..9  bindsep=9..11  introduction p=11..12
//   pipe=12..16   consume=16..23  (=23..24  value=24..29  sep=29..31
//   reference p=31..32  dot=32..33  field floor=33..38  )=38..39
//
// Documented parse-evidence boundary (measured, pinned in
// parse-api-red/argument_interior_rows.k PARSE-API-ARGS-003): for depth>1
// paths the projection carries the FIRST field segment span plus the total
// field count; per-segment spans for segments 2..n are not projected. That
// is parse-surface pressure, not silent correctness, and it bounds what any
// execution-input slice for deep paths can honestly carry.
//~ run
//~ expect: PASS FA-PARSE-CONTROL-001 access-row-complete kind=3 path=31..38 ref=31..32 dot=32..33 field=33..38 count=1
//~ expect: PASS FA-PARSE-CONTROL-002 depth2-count-carried count=2 path=31..40 first-field=33..38 tail-segments-unprojected
//~ expect: PASS FA-PARSE-CONTROL-003 plain-reference-boundary kind=1 count=0 no-access-structure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/parse_api
import std/io

// FA-PARSE-CONTROL-001 — the depth-1 tracer row is structurally complete at
// the parse seam: kind 3 field-access, whole path p.floor@31..38, base
// reference p@31..32 distinct from the path, dot cited 32..33, first field
// floor@33..38, depth count 1.
aburo/parse_api:parse(source: "produce(): p |> consume(value: p.floor)", mode: 0): p
|> if(p.argumentcount == 1 and p.argumentinvocations[0] == 1 and p.argumentvaluekinds[0] == 3 and p.argumentvaluestarts[0] == 31 and p.argumentvalueends[0] == 38 and p.argumentreferencestarts[0] == 31 and p.argumentreferenceends[0] == 32 and p.argumentdotstarts[0] == 32 and p.argumentdotends[0] == 33 and p.argumentfieldstarts[0] == 33 and p.argumentfieldends[0] == 38 and p.argumentfieldcounts[0] == 1)
    | then |> std/io:print.ln("PASS FA-PARSE-CONTROL-001 access-row-complete kind=3 path=31..38 ref=31..32 dot=32..33 field=33..38 count=1")
    | else |> std/io:print.ln("RED FA-PARSE-CONTROL-001 parse-evidence-incomplete-or-wrong")

// FA-PARSE-CONTROL-002 — depth-2 `p.floor.x`: the count says 2 and the first
// segment structure survives exactly; segments past the first are the
// documented unprojected pressure.
aburo/parse_api:parse(source: "produce(): p |> consume(value: p.floor.x)", mode: 0): p
|> if(p.argumentcount == 1 and p.argumentvaluekinds[0] == 3 and p.argumentvaluestarts[0] == 31 and p.argumentvalueends[0] == 40 and p.argumentreferencestarts[0] == 31 and p.argumentreferenceends[0] == 32 and p.argumentfieldstarts[0] == 33 and p.argumentfieldends[0] == 38 and p.argumentfieldcounts[0] == 2)
    | then |> std/io:print.ln("PASS FA-PARSE-CONTROL-002 depth2-count-carried count=2 path=31..40 first-field=33..38 tail-segments-unprojected")
    | else |> std/io:print.ln("RED FA-PARSE-CONTROL-002 depth2-parse-evidence-wrong")

// FA-PARSE-CONTROL-003 — the plain reference `consume(value: p)` stays kind 1
// with count 0 and absent field/dot spans: the recognition boundary between
// the two typed node kinds is exact at the parse seam.
aburo/parse_api:parse(source: "produce(): p |> consume(value: p)", mode: 0): p
|> if(p.argumentcount == 1 and p.argumentvaluekinds[0] == 1 and p.argumentvaluestarts[0] == 31 and p.argumentvalueends[0] == 32 and p.argumentreferencestarts[0] == 31 and p.argumentreferenceends[0] == 32 and p.argumentdotstarts[0] == -1 and p.argumentfieldstarts[0] == -1 and p.argumentfieldcounts[0] == 0)
    | then |> std/io:print.ln("PASS FA-PARSE-CONTROL-003 plain-reference-boundary kind=1 count=0 no-access-structure")
    | else |> std/io:print.ln("RED FA-PARSE-CONTROL-003 plain-reference-boundary-broken")
