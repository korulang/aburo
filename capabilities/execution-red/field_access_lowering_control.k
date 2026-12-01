// FA-LOWER-CONTROL — substrate control for the field-access vertical,
// pinning exactly what the CURRENT lowering implementation measurably
// carries for `produce(): p |> consume(value: p.floor)` so the red oracle's
// gap is attributable column by column. This control must stay green under
// every honest implementation of the oracle: everything pinned here is
// already-carried evidence the oracle depends on, and a regression here is
// behavior wrongness in landed code, never oracle absence.
//
// Measured 2026-12-01 against src/lowering.k: kind 3 crosses, the whole-path
// span crosses as argvaluestarts/ends, and the resolution edge joins the
// access's BASE reference — resolve-walk consumes the parse-projected
// reference span, which for kind 3 is the base `p` inside the path, never
// the whole path — to the introducing invocation row and introduction span.
// What does NOT cross (the oracle's red): first-field provenance, access
// depth count. Those columns do not exist in the lowering record schema at
// all — a schema absence, not a behavior wrongness in existing columns.
//
// Byte layout of the tracer:
//   produce=0..7  ()=7..9  bindsep=9..11  introduction p=11..12
//   pipe=12..16   consume=16..23  (=23..24  value=24..29  sep=29..31
//   reference p=31..32  dot=32..33  field floor=33..38  )=38..39
//~ run
//~ expect: PASS FA-LOWER-CONTROL-001 kind3-whole-path-carried kind=3 path=31..38 owner=node1
//~ expect: PASS FA-LOWER-CONTROL-002 base-reference-resolved row0 introduction=11..12 distinct-from-reference=31..32
//~ expect: PASS FA-LOWER-CONTROL-003 depth2-base-resolution-carried kind=3 path=31..40 resolved-row0
//~ expect: PASS FA-LOWER-CONTROL-004 plain-reference-unchanged kind=1 value=31..32 resolved-row0

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

// FA-LOWER-CONTROL-001 — kind 3 and the whole-path span cross lowering on
// the consumer's argument row, owned by schedule node 1.
aburo/lowering:lower(source: "produce(): p |> consume(value: p.floor)", mode: 0): l
|> if(l.nodecount == 2 and l.argcount == 1 and l.argnodes[0] == 1 and l.argvaluekinds[0] == 3 and l.argvaluestarts[0] == 31 and l.argvalueends[0] == 38 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS FA-LOWER-CONTROL-001 kind3-whole-path-carried kind=3 path=31..38 owner=node1")
    | else |> std/io:print.ln("RED FA-LOWER-CONTROL-001 kind3-or-path-not-carried")

// FA-LOWER-CONTROL-002 — the base reference of the access resolves
// structurally to introducing invocation row 0 whose introduction span is
// p@11..12. The resolution edge joins the reference INSIDE the access
// (31..32) to the introduction; it never confuses either with the whole
// path and never carries a value.
aburo/lowering:lower(source: "produce(): p |> consume(value: p.floor)", mode: 0): l
|> if(l.argresolveinvocations[0] == 0 and l.argresolvearms[0] == -1 and l.argresolvestarts[0] == 11 and l.argresolveends[0] == 12)
    | then |> std/io:print.ln("PASS FA-LOWER-CONTROL-002 base-reference-resolved row0 introduction=11..12 distinct-from-reference=31..32")
    | else |> std/io:print.ln("RED FA-LOWER-CONTROL-002 base-reference-resolution-broken")

// FA-LOWER-CONTROL-003 — depth-2 `p.floor.x`: base resolution still joins
// row 0 and the longer whole-path span crosses exactly.
aburo/lowering:lower(source: "produce(): p |> consume(value: p.floor.x)", mode: 0): l
|> if(l.argcount == 1 and l.argvaluekinds[0] == 3 and l.argvaluestarts[0] == 31 and l.argvalueends[0] == 40 and l.argresolveinvocations[0] == 0 and l.argresolvestarts[0] == 11 and l.argresolveends[0] == 12)
    | then |> std/io:print.ln("PASS FA-LOWER-CONTROL-003 depth2-base-resolution-carried kind=3 path=31..40 resolved-row0")
    | else |> std/io:print.ln("RED FA-LOWER-CONTROL-003 depth2-base-resolution-broken")

// FA-LOWER-CONTROL-004 — the plain reference stays kind 1 with exact value
// span and the same resolution edge: growing access structure must never
// deform the plain-reference row.
aburo/lowering:lower(source: "produce(): p |> consume(value: p)", mode: 0): l
|> if(l.argcount == 1 and l.argvaluekinds[0] == 1 and l.argvaluestarts[0] == 31 and l.argvalueends[0] == 32 and l.argresolveinvocations[0] == 0 and l.argresolvestarts[0] == 11 and l.argresolveends[0] == 12)
    | then |> std/io:print.ln("PASS FA-LOWER-CONTROL-004 plain-reference-unchanged kind=1 value=31..32 resolved-row0")
    | else |> std/io:print.ln("RED FA-LOWER-CONTROL-004 plain-reference-row-deformed")
