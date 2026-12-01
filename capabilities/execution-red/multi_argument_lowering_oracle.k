// LOWERING-MULTIARG — execution-red oracle for ownership-aware multi-row
// typed argument carriage across the lowering/execution-input seam, tracer
// shape `produce(): p |> consume(a: p, b: p)`.
//
// Question pressured: does lowering carry EVERY typed argument row of a
// multi-argument invocation — in exact source order, owned by the correct
// schedule node, each reference/access base resolved independently — or does
// it keep the one-row-per-invocation moving cursor that was correct only for
// the single-row projection?
//
// Measured baseline (2026-12-02, this session): the parse seam is green —
// parse-api-red/multi_argument_rows.k passes all six boards and
// multi_argument_lowering_parse_control.k in this directory proves the exact
// probe evidence exists. Lowering measured today on
// `produce(): p |> consume(a: p, b: p)`: argcount != 2 — the moving cursor
// joins at most one row per invocation and never advances past the second
// row, so rows 2..n of a multi-argument invocation are silently absent and
// every downstream invocation's rows are stranded behind them. That is the
// precise semantic red these expects pin; they must not be weakened to green
// the board.
//
// Everything pinned here uses columns that already exist in the lowering
// record, so this file compiles today and the red is measured semantic
// wrongness, classified MISSING IMPLEMENTATION (multi-row carriage) — not a
// schema gap, not upstream Koru, not parse evidence. The ordinal/comma
// provenance extension is pinned separately in
// multi_argument_lowering_schema_oracle.k because those columns do not yet
// exist and their red is compile-time schema absence.
//
// Deliberately not pinned: literals, positional arguments, contract typing
// beyond existing spelling joins, duplicate-label semantics (parse is
// vocabulary-blind; repeated labels are contract-validation pressure), value
// semantics, bridge behavior. Nested invocation inside any argument position
// remains recognized-and-suppressed parse evidence: no executable rows exist
// to lower, and lowering invents none.
//~ run
//~ expect: PASS LOWER-MARG-001 two-argument-rows-carried argcount=2 both-owned-by-node1 source-order
//~ expect: PASS LOWER-MARG-002 per-argument-resolution distinct-introductions p-to-inv0 q-to-inv1
//~ expect: PASS LOWER-MARG-003 chain-tail-cursor-alignment third-row-owned-by-node2 argcount=3
//~ expect: PASS LOWER-MARG-004 access-base-per-argument kind3-row0-then-kind1-row1 bases-resolve-inv0
//~ expect: PASS LOWER-MARG-005 unbound-second-argument-projects row1-resolve-minus1 no-invention
//~ expect: PASS LOWER-MARG-006 nested-in-second-position-nothing-crosses nodecount=0 argcount=0
//~ expect: PASS LOWER-MARG-007 single-invocation-overflow argcount=64 argoverflow=1 nodeoverflow=0 row63-exact

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

// LOWER-MARG-001 — the canonical tracer. Byte layout:
//   produce=0..7 ()=7..9 bindsep=9..11 intro p=11..12 pipe=12..16
//   consume=16..23 (=23 a=24..25 sep=25..27 p=27..28 comma=28..30 b=30..31
//   sep=31..33 p=33..34 )=34..35
// Both argument rows cross lowering owned by consumer schedule node 1, in
// source order, each with exact label/separator/value provenance and each
// reference resolved independently to the same introduction p@11..12 on
// invocation row 0.
aburo/lowering:lower(source: "produce(): p |> consume(a: p, b: p)", mode: 0): l
|> if(l.nodecount == 2 and l.argcount == 2 and l.argnodes[0] == 1 and l.argnodes[1] == 1 and l.arglabelstarts[0] == 24 and l.arglabelends[0] == 25 and l.argsepstarts[0] == 25 and l.argsepends[0] == 27 and l.argvaluekinds[0] == 1 and l.argvaluestarts[0] == 27 and l.argvalueends[0] == 28 and l.argresolveinvocations[0] == 0 and l.argresolvestarts[0] == 11 and l.argresolveends[0] == 12 and l.arglabelstarts[1] == 30 and l.arglabelends[1] == 31 and l.argsepstarts[1] == 31 and l.argsepends[1] == 33 and l.argvaluekinds[1] == 1 and l.argvaluestarts[1] == 33 and l.argvalueends[1] == 34 and l.argresolveinvocations[1] == 0 and l.argresolvestarts[1] == 11 and l.argresolveends[1] == 12 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS LOWER-MARG-001 two-argument-rows-carried argcount=2 both-owned-by-node1 source-order")
    | else |> std/io:print.ln("RED LOWER-MARG-001 two-argument-carriage-absent-or-wrong")

// LOWER-MARG-002 — resolution is per argument row, never per invocation. In
// `produce(): p |> make(): q |> combine(a: p, b: q)` the two references
// resolve to DIFFERENT introductions: a's p@40..41 joins invocation row 0
// introduction 11..12; b's q@46..47 joins invocation row 1 introduction
// 24..25. Byte layout:
//   make=16..20 ()=20..22 bindsep=22..24 q=24..25 pipe=25..29 combine=29..36
//   (=36 a=37..38 sep=38..40 p=40..41 comma=41..43 b=43..44 sep=44..46
//   q=46..47 )=47..48
aburo/lowering:lower(source: "produce(): p |> make(): q |> combine(a: p, b: q)", mode: 0): l
|> if(l.nodecount == 3 and l.argcount == 2 and l.argnodes[0] == 2 and l.argnodes[1] == 2 and l.arglabelstarts[0] == 37 and l.arglabelends[0] == 38 and l.argresolveinvocations[0] == 0 and l.argresolvestarts[0] == 11 and l.argresolveends[0] == 12 and l.arglabelstarts[1] == 43 and l.arglabelends[1] == 44 and l.argresolveinvocations[1] == 1 and l.argresolvestarts[1] == 24 and l.argresolveends[1] == 25)
    | then |> std/io:print.ln("PASS LOWER-MARG-002 per-argument-resolution distinct-introductions p-to-inv0 q-to-inv1")
    | else |> std/io:print.ln("RED LOWER-MARG-002 per-argument-resolution-wrong")

// LOWER-MARG-003 — the discriminating cursor probe. In
// `produce(): p |> consume(a: p, b: p): r |> use(c: p)` the middle invocation
// carries two rows and the tail invocation one. A one-row-per-invocation
// moving cursor strands the tail row behind the middle row it never
// consumed; ownership-aware carriage carries all three rows with owners
// 1,1,2. The middle result is explicitly bound because every non-terminal
// producer crosses a pipe; byte layout of the tail: pipe=38..42 use=42..45
// (=45 c=46..47 sep=47..49 p=49..50 )=50..51.
aburo/lowering:lower(source: "produce(): p |> consume(a: p, b: p): r |> use(c: p)", mode: 0): l
|> if(l.nodecount == 3 and l.argcount == 3 and l.argnodes[0] == 1 and l.argnodes[1] == 1 and l.argnodes[2] == 2 and l.arglabelstarts[2] == 46 and l.arglabelends[2] == 47 and l.argvaluestarts[2] == 49 and l.argvalueends[2] == 50 and l.argresolveinvocations[2] == 0 and l.argresolvestarts[2] == 11 and l.argresolveends[2] == 12)
    | then |> std/io:print.ln("PASS LOWER-MARG-003 chain-tail-cursor-alignment third-row-owned-by-node2 argcount=3")
    | else |> std/io:print.ln("RED LOWER-MARG-003 chain-tail-carriage-misaligned")

// LOWER-MARG-004 — kind-3 access structure and kind-1 plain reference in
// sibling positions of one invocation. Byte layout of
// `produce(): p |> consume(a: p.floor, b: p)`:
//   a=24..25 sep=25..27 p=27..28 dot=28..29 floor=29..34 comma=34..36
//   b=36..37 sep=37..39 p=39..40 )=40..41
// Row 0 carries the access path 27..34, base reference resolution to
// invocation row 0 introduction 11..12, first field 29..34 count 1; row 1 is
// the plain reference with count 0 and absent field spans. The access base
// resolution is per row, exactly parallel to the plain-reference path.
aburo/lowering:lower(source: "produce(): p |> consume(a: p.floor, b: p)", mode: 0): l
|> if(l.argcount == 2 and l.argnodes[0] == 1 and l.argnodes[1] == 1 and l.argvaluekinds[0] == 3 and l.argvaluestarts[0] == 27 and l.argvalueends[0] == 34 and l.argresolveinvocations[0] == 0 and l.argresolvestarts[0] == 11 and l.argresolveends[0] == 12 and l.argfieldstarts[0] == 29 and l.argfieldends[0] == 34 and l.argfieldcounts[0] == 1 and l.argvaluekinds[1] == 1 and l.argvaluestarts[1] == 39 and l.argvalueends[1] == 40 and l.argresolveinvocations[1] == 0 and l.argfieldcounts[1] == 0 and l.argfieldstarts[1] == -1)
    | then |> std/io:print.ln("PASS LOWER-MARG-004 access-base-per-argument kind3-row0-then-kind1-row1 bases-resolve-inv0")
    | else |> std/io:print.ln("RED LOWER-MARG-004 mixed-kind-carriage-wrong")

// LOWER-MARG-005 — an unbound reference in the SECOND argument position
// projects and lowers exactly like a bound one: parse evidence never
// resolves bindings, and lowering carries the structural row with resolution
// row -1. Byte layout of `produce(): p |> consume(a: p, b: missing)`:
//   b=30..31 sep=31..33 missing=33..40 )=40..41
// Nothing is invented: no resolution edge exists for `missing`, and the row
// says so explicitly.
aburo/lowering:lower(source: "produce(): p |> consume(a: p, b: missing)", mode: 0): l
|> if(l.argcount == 2 and l.argnodes[0] == 1 and l.argnodes[1] == 1 and l.argresolveinvocations[0] == 0 and l.argresolvestarts[0] == 11 and l.arglabelstarts[1] == 30 and l.arglabelends[1] == 31 and l.argvaluestarts[1] == 33 and l.argvalueends[1] == 40 and l.argresolveinvocations[1] == -1 and l.argresolvestarts[1] == -1 and l.argresolveends[1] == -1)
    | then |> std/io:print.ln("PASS LOWER-MARG-005 unbound-second-argument-projects row1-resolve-minus1 no-invention")
    | else |> std/io:print.ln("RED LOWER-MARG-005 unbound-second-argument-carriage-wrong")

// LOWER-MARG-006 — nested invocation in the second argument position of
// `sum(a: x, b: other(y))` is recognized-and-suppressed parse evidence: the
// parse projection carries no executable rows for the item, so lowering
// carries no schedule nodes, no argument rows, and originates no refusal —
// the illegality is ruled at recognition, not at composition.
aburo/lowering:lower(source: "sum(a: x, b: other(y))", mode: 0): l
|> if(l.nodecount == 0 and l.argcount == 0 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS LOWER-MARG-006 nested-in-second-position-nothing-crosses nodecount=0 argcount=0")
    | else |> std/io:print.ln("RED LOWER-MARG-006 nested-suppression-broken")

// LOWER-MARG-007 — capacity boundary, resolution-clean inside ONE
// invocation: 65 `n: x` arguments. The multi-argument surface finally
// isolates argument overflow from invocation overflow (nodeoverflow 0,
// invocationcount 1). Lowering carries the 64 representable rows — all owned
// by the single schedule node, row 63 exact at label 380..381 reference
// 383..384 — and the completeness count argoverflow 1 crosses explicitly.
// Repeated labels are deliberate: parse is vocabulary-blind and
// duplicate-label meaning is contract-validation pressure, so this probe
// measures capacity and nothing else. argcount is pinned as the count of
// representable carried rows, consistent with the existing lowering
// convention; the logical incompleteness is the overflow count's evidence.
aburo/lowering:lower(source: "v(n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x)", mode: 0): l
|> if(l.nodecount == 1 and l.nodeoverflow == 0 and l.argcount == 64 and l.argoverflow == 1 and l.argnodes[63] == 0 and l.argnodes[0] == 0 and l.arglabelstarts[63] == 380 and l.arglabelends[63] == 381 and l.argvaluestarts[63] == 383 and l.argvalueends[63] == 384)
    | then |> std/io:print.ln("PASS LOWER-MARG-007 single-invocation-overflow argcount=64 argoverflow=1 nodeoverflow=0 row63-exact")
    | else |> std/io:print.ln("RED LOWER-MARG-007 single-invocation-overflow-carriage-wrong")
