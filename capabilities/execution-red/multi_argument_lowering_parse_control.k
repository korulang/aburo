// MARG-PARSE-CONTROL — seam-attribution control for the multi-argument
// lowering/evaluator carriage vertical, tracer shape
// `produce(): p |> consume(a: p, b: p)`.
//
// Question pressured: is the parse seam already carrying every structural
// fact the execution-input slice needs — multiple typed argument rows per
// invocation in exact ordinal order, owner rows, comma separators, per-row
// reference/access-base spans — so that any red in the multi-argument
// lowering oracle is attributable to the lowering schema/behavior and never
// to missing parse evidence? This control must stay green under every honest
// implementation; if it ever goes red the attribution of the lowering
// oracle's red flips to the parse seam and the oracle must be re-read in that
// light.
//
// Byte layout of the tracer:
//   produce=0..7  ()=7..9  bindsep=9..11  introduction p=11..12
//   pipe=12..16   consume=16..23  (=23  a=24..25  sep=25..27  ref p=27..28
//   comma=28..30  b=30..31  sep=31..33  ref p=33..34  )=34..35
//
// Comma ownership follows the parse-api ruling: each comma row attaches to
// the argument it FOLLOWS, so the final argument carries comma -1. The comma
// grammar admits surrounding whitespace, so comma bytes are not exactly
// recoverable from neighboring argument spans; the explicit columns are the
// only honest reading of SPEC §10.1's punctuation-recoverable ruling.
//~ run
//~ expect: PASS MARG-PARSE-CONTROL-001 two-row-evidence-complete owner=inv1 ordinals=0,1 comma=28..30-final-absent
//~ expect: PASS MARG-PARSE-CONTROL-002 chain-tail-evidence third-invocation-row owner=inv2 ordinal=0
//~ expect: PASS MARG-PARSE-CONTROL-003 mixed-kind-evidence access-row-then-plain-row kinds=3,1

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/parse_api
import std/io

// MARG-PARSE-CONTROL-001 — the tracer's two argument rows are structurally
// complete at the parse seam: both owned by invocation row 1, zero-based
// ordinals in source order, exact label/separator/reference spans per row,
// comma 28..30 trailing row 0 and absent on final row 1.
aburo/parse_api:parse(source: "produce(): p |> consume(a: p, b: p)", mode: 0): p
|> if(p.invocationcount == 2 and p.argumentcount == 2 and p.argumentinvocations[0] == 1 and p.argumentinvocations[1] == 1 and p.argumentordinals[0] == 0 and p.argumentordinals[1] == 1 and p.argumentlabelstarts[0] == 24 and p.argumentlabelends[0] == 25 and p.argumentreferencestarts[0] == 27 and p.argumentreferenceends[0] == 28 and p.argumentcommastarts[0] == 28 and p.argumentcommaends[0] == 30 and p.argumentlabelstarts[1] == 30 and p.argumentlabelends[1] == 31 and p.argumentreferencestarts[1] == 33 and p.argumentreferenceends[1] == 34 and p.argumentcommastarts[1] == -1 and p.argumentcommaends[1] == -1)
    | then |> std/io:print.ln("PASS MARG-PARSE-CONTROL-001 two-row-evidence-complete owner=inv1 ordinals=0,1 comma=28..30-final-absent")
    | else |> std/io:print.ln("RED MARG-PARSE-CONTROL-001 parse-evidence-incomplete-or-wrong")

// MARG-PARSE-CONTROL-002 — chain-tail ownership: in
// `produce(): p |> consume(a: p, b: p) |> use(c: p)` the third invocation's
// single argument is owned by invocation row 2 with ordinal 0, while the
// middle invocation's two rows stay owned by row 1. Byte layout of the tail:
//   pipe=35..39  use=39..42  (=42  c=43..44  sep=44..46  ref p=46..47  )=47..48
aburo/parse_api:parse(source: "produce(): p |> consume(a: p, b: p) |> use(c: p)", mode: 0): p
|> if(p.invocationcount == 3 and p.argumentcount == 3 and p.argumentinvocations[0] == 1 and p.argumentinvocations[1] == 1 and p.argumentinvocations[2] == 2 and p.argumentordinals[2] == 0 and p.argumentlabelstarts[2] == 43 and p.argumentlabelends[2] == 44 and p.argumentreferencestarts[2] == 46 and p.argumentreferenceends[2] == 47)
    | then |> std/io:print.ln("PASS MARG-PARSE-CONTROL-002 chain-tail-evidence third-invocation-row owner=inv2 ordinal=0")
    | else |> std/io:print.ln("RED MARG-PARSE-CONTROL-002 chain-tail-parse-evidence-wrong")

// MARG-PARSE-CONTROL-003 — mixed kinds per position: in
// `produce(): p |> consume(a: p.floor, b: p)` the first row is kind 3
// field-access (path 27..34, base reference 27..28, first field 29..34,
// count 1) and the second row is kind 1 plain reference 39..40. Byte layout:
//   a=24..25  sep=25..27  p=27..28  dot=28..29  floor=29..34  comma=34..36
//   b=36..37  sep=37..39  p=39..40  )=40..41
aburo/parse_api:parse(source: "produce(): p |> consume(a: p.floor, b: p)", mode: 0): p
|> if(p.argumentcount == 2 and p.argumentvaluekinds[0] == 3 and p.argumentvaluestarts[0] == 27 and p.argumentvalueends[0] == 34 and p.argumentreferencestarts[0] == 27 and p.argumentreferenceends[0] == 28 and p.argumentfieldstarts[0] == 29 and p.argumentfieldends[0] == 34 and p.argumentfieldcounts[0] == 1 and p.argumentvaluekinds[1] == 1 and p.argumentreferencestarts[1] == 39 and p.argumentreferenceends[1] == 40)
    | then |> std/io:print.ln("PASS MARG-PARSE-CONTROL-003 mixed-kind-evidence access-row-then-plain-row kinds=3,1")
    | else |> std/io:print.ln("RED MARG-PARSE-CONTROL-003 mixed-kind-parse-evidence-wrong")
