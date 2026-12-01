// EVALUATOR-FA-CONTROL — seam-attribution control for the field-access
// evaluator oracle. Green today. It proves that every structural input the
// evaluator seam needs for `produce(): p |> consume(value: p.floor)` already
// exists upstream of evaluation: lowering carries typed kind 3, whole-path
// provenance, the base-reference resolution edge, exact first-field
// provenance, and access depth; the plain-reference boundary is undeformed;
// and the vocabulary/receipt context rows remain plain constructible data
// (already pinned by evaluator_chain_control.k in this board). If this
// control goes red, the evaluator oracle's red must be reclassified upstream
// before anyone touches evaluation.
//
// Byte layout of the tracer:
//   produce=0..7  ()=7..9  bindsep=9..11  introduction p=11..12
//   pipe=12..16   consume=16..23  (=23..24  value=24..29  sep=29..31
//   reference p=31..32  dot=32..33  field floor=33..38  )=38..39
//~ run
//~ expect: PASS EVAL-FA-CONTROL-001 access-execution-input-complete kind=3 path=31..38 base-resolution=row0 field=33..38 depth=1
//~ expect: PASS EVAL-FA-CONTROL-002 depth2-input-honesty-gate count=2 first-field-preserved base-resolved
//~ expect: PASS EVAL-FA-CONTROL-003 plain-reference-input-boundary kind=1 count=0 absent-field-spans

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

// EVAL-FA-CONTROL-001 — the evaluator's structural input is complete for the
// depth-1 tracer: kind/path/base-resolution plus exact first-field provenance
// and depth all cross lowering.
aburo/lowering:lower(source: "produce(): p |> consume(value: p.floor)", mode: 0): l
|> if(l.nodecount == 2 and l.argcount == 1 and l.argnodes[0] == 1 and l.argvaluekinds[0] == 3 and l.argvaluestarts[0] == 31 and l.argvalueends[0] == 38 and l.argresolveinvocations[0] == 0 and l.argresolvearms[0] == -1 and l.argresolvestarts[0] == 11 and l.argresolveends[0] == 12 and l.argfieldstarts[0] == 33 and l.argfieldends[0] == 38 and l.argfieldcounts[0] == 1 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS EVAL-FA-CONTROL-001 access-execution-input-complete kind=3 path=31..38 base-resolution=row0 field=33..38 depth=1")
    | else |> std/io:print.ln("RED EVAL-FA-CONTROL-001 access-input-incomplete")

// EVAL-FA-CONTROL-002 — depth-2 input carries the honesty gate: count 2,
// first-field span exact, lengthened whole path exact, and the base still
// resolved. Tail segments remain unprojected parse-surface pressure; the
// count is exactly what makes that incompleteness machine-visible.
aburo/lowering:lower(source: "produce(): p |> consume(value: p.floor.x)", mode: 0): l
|> if(l.argcount == 1 and l.argvaluekinds[0] == 3 and l.argvaluestarts[0] == 31 and l.argvalueends[0] == 40 and l.argresolveinvocations[0] == 0 and l.argresolvestarts[0] == 11 and l.argresolveends[0] == 12 and l.argfieldstarts[0] == 33 and l.argfieldends[0] == 38 and l.argfieldcounts[0] == 2)
    | then |> std/io:print.ln("PASS EVAL-FA-CONTROL-002 depth2-input-honesty-gate count=2 first-field-preserved base-resolved")
    | else |> std/io:print.ln("RED EVAL-FA-CONTROL-002 depth2-input-regressed")

// EVAL-FA-CONTROL-003 — plain-reference input remains recognizably plain:
// kind 1, count 0, absent (-1) field spans, same base resolution edge. The
// evaluator boundary oracle depends on this distinction never collapsing.
aburo/lowering:lower(source: "produce(): p |> consume(value: p)", mode: 0): l
|> if(l.argcount == 1 and l.argvaluekinds[0] == 1 and l.argvaluestarts[0] == 31 and l.argvalueends[0] == 32 and l.argresolveinvocations[0] == 0 and l.argresolvestarts[0] == 11 and l.argresolveends[0] == 12 and l.argfieldcounts[0] == 0 and l.argfieldstarts[0] == -1 and l.argfieldends[0] == -1)
    | then |> std/io:print.ln("PASS EVAL-FA-CONTROL-003 plain-reference-input-boundary kind=1 count=0 absent-field-spans")
    | else |> std/io:print.ln("RED EVAL-FA-CONTROL-003 plain-reference-input-deformed")
