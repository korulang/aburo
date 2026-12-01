// FA-LOWER — execution-red oracle for the structural execution-input slice
// of field access through a binding, tracer shape
// `produce(): p |> consume(value: p.floor)` (SPEC §10.1: field access such
// as `payload.floor` is an initial typed protocol node).
//
// Question pressured: does lowering's execution input carry the complete
// STRUCTURAL slice of a field access — typed kind 3, whole-path provenance,
// base reference resolution edge, first field segment provenance, and access
// depth — so that a consumer never has to byte-scan source interiors to
// recover what the parse seam already knew? Structural evidence only: this
// oracle pins no value representation, no field selection semantics, and no
// contract typing, all of which are SPEC-OPEN or bridge-owned.
//
// Red classification, measured 2026-12-01: this oracle is written against a
// lowering record extended with argfieldstarts/argfieldends/argfieldcounts.
// Those columns DO NOT EXIST in src/lowering.k today — the red is
// compile-time absence (measured: the record type reaches zig emission and fails there with `no field named argfieldstarts in struct lower_event.Output` — koru record-type absence surfacing as a backend type error on the missing
// fields), classified as LOWERING SCHEMA GAP. The construction mirrors the
// original lowering chain oracle used against its then-absent module. While
// the schema gap stands no semantic claim in this file is scored; once the
// columns exist, semantic wrongness becomes scoreable separately and these
// expects must not be weakened to green the board. The controls pin the
// attribution: field_access_parse_control (parse evidence complete, green)
// plus field_access_lowering_control (kind 3, whole-path span, and base
// reference resolution already cross, green) isolate the red to exactly the
// field-provenance and depth columns.
//
// Byte layout of the tracer:
//   produce=0..7  ()=7..9  bindsep=9..11  introduction p=11..12
//   pipe=12..16   consume=16..23  (=23..24  value=24..29  sep=29..31
//   reference p=31..32  dot=32..33  field floor=33..38  )=38..39
//
// Deliberate exclusions, ruled before pinning:
//   * dot spans are NOT execution input. For depth 1 the dot position is
//     structurally determined by the carried spans (it is exactly the gap
//     referenceend..fieldstart), and punctuation recoverability through
//     immutable source evidence is a parse-seam guarantee (SPEC §10.1). The
//     dot is trivia the dispatch seam never consumes; carrying it would
//     duplicate evidence, not add it.
//   * per-segment spans for depth>1 tails are NOT pinned: the parse
//     projection itself carries only the first segment plus the count
//     (FA-PARSE-CONTROL-002). Depth>1 execution input is therefore honestly
//     INCOMPLETE even after this oracle greens — the depth count is exactly
//     the evidence that lets a consumer refuse deep paths instead of
//     silently mis-reading them. Growing per-segment projection is
//     parse-surface pressure, classified here, not pinned.
//
// Evaluator consumption assessment (src/evaluator.k, measured 2026-12-01):
// honest consumption of this slice WITHOUT a value-model ruling is possible
// up to a precise ceiling. The evaluator's relation to denotations is
// opaque passage; resolving the base reference to its denotation token and
// carrying the access as structural composition — base token plus exact
// field spans plus depth — is opaque passage of structure, not selection.
// Actually SELECTING the field value out of the denotation is value-model/
// bridge semantics and may never be pinned at this seam. Today's behavior
// is worse than both honest options, measured: for `p.floor` the evaluator
// dispatches consume with dargdenotations[0] = -1 and failurecount = 0 —
// evidence indistinguishable from an unpinned non-reference value, a silent
// drop of structure lowering already carries (the resolved base) and of the
// access itself. That is not a fallback an oracle may bless; it is the red
// this slice exists to make impossible, because once field evidence crosses
// lowering the evaluator has no honest reason to emit -1 for a resolvable
// access.
//~ run
//~ expect: PASS FA-LOWER-001 kind3-whole-path-carried kind=3 path=31..38 owner=node1
//~ expect: PASS FA-LOWER-002 base-reference-resolution-edge row0 introduction=11..12 reference-inside-access-not-path
//~ expect: PASS FA-LOWER-003 first-field-provenance field=floor@33..38 exact distinct-from-path-and-reference
//~ expect: PASS FA-LOWER-004 access-depth-carried count=1-for-tracer
//~ expect: PASS FA-LOWER-005 depth2-count=2 first-field-preserved path=31..40 base-resolved
//~ expect: PASS FA-LOWER-006 plain-reference-boundary kind=1 count=0 field-spans-absent
//~ expect: PASS FA-LOWER-007 unbound-chain-access-refusal refusalcount=1 nodecount=0 argcount=0

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

// FA-LOWER-001 — the access types as kind 3 on the consumer's argument row
// with the whole-path span 31..38 exact. Already carried today; re-pinned
// here because the full slice contract includes it and regression here is
// behavior wrongness.
aburo/lowering:lower(source: "produce(): p |> consume(value: p.floor)", mode: 0): l
|> if(l.nodecount == 2 and l.argcount == 1 and l.argnodes[0] == 1 and l.argvaluekinds[0] == 3 and l.argvaluestarts[0] == 31 and l.argvalueends[0] == 38 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS FA-LOWER-001 kind3-whole-path-carried kind=3 path=31..38 owner=node1")
    | else |> std/io:print.ln("RED FA-LOWER-001 kind3-or-path-wrong")

// FA-LOWER-002 — the resolution edge joins the access's BASE reference to
// introducing invocation row 0, introduction span p@11..12. The reference
// inside the access (31..32) is neither the introduction nor the whole
// path; resolution joins exactly the base.
aburo/lowering:lower(source: "produce(): p |> consume(value: p.floor)", mode: 0): l
|> if(l.argresolveinvocations[0] == 0 and l.argresolvearms[0] == -1 and l.argresolvestarts[0] == 11 and l.argresolveends[0] == 12)
    | then |> std/io:print.ln("PASS FA-LOWER-002 base-reference-resolution-edge row0 introduction=11..12 reference-inside-access-not-path")
    | else |> std/io:print.ln("RED FA-LOWER-002 base-resolution-edge-wrong")

// FA-LOWER-003 — first field segment provenance crosses exactly:
// floor@33..38 in argfieldstarts/argfieldends, distinct from both the whole
// path (31..38) and the base reference (31..32). Without this column no
// consumer can even spell-join the accessed field against contract or
// structured-value evidence without forbidden interior byte-scanning.
aburo/lowering:lower(source: "produce(): p |> consume(value: p.floor)", mode: 0): l
|> if(l.argfieldstarts[0] == 33 and l.argfieldends[0] == 38)
    | then |> std/io:print.ln("PASS FA-LOWER-003 first-field-provenance field=floor@33..38 exact distinct-from-path-and-reference")
    | else |> std/io:print.ln("RED FA-LOWER-003 first-field-provenance-dropped-or-wrong")

// FA-LOWER-004 — access depth crosses as argfieldcounts: 1 for the tracer.
// The count is the honesty gate for deep paths: a consumer seeing count>1
// knows the carried per-segment evidence is incomplete and must refuse or
// defer rather than silently evaluate a prefix.
aburo/lowering:lower(source: "produce(): p |> consume(value: p.floor)", mode: 0): l
|> if(l.argfieldcounts[0] == 1)
    | then |> std/io:print.ln("PASS FA-LOWER-004 access-depth-carried count=1-for-tracer")
    | else |> std/io:print.ln("RED FA-LOWER-004 depth-count-dropped-or-wrong")

// FA-LOWER-005 — depth-2 `p.floor.x`: count 2, first-field span and
// lengthened whole path exact, base reference still resolved to row 0.
// Segments past the first are documented parse-surface pressure and are
// deliberately not pinned.
aburo/lowering:lower(source: "produce(): p |> consume(value: p.floor.x)", mode: 0): l
|> if(l.argvaluekinds[0] == 3 and l.argvaluestarts[0] == 31 and l.argvalueends[0] == 40 and l.argfieldstarts[0] == 33 and l.argfieldends[0] == 38 and l.argfieldcounts[0] == 2 and l.argresolveinvocations[0] == 0 and l.argresolvestarts[0] == 11 and l.argresolveends[0] == 12)
    | then |> std/io:print.ln("PASS FA-LOWER-005 depth2-count=2 first-field-preserved path=31..40 base-resolved")
    | else |> std/io:print.ln("RED FA-LOWER-005 depth2-row-wrong")

// FA-LOWER-006 — recognition boundary: the plain reference carries kind 1,
// depth 0, absent field spans. No phantom access structure may appear on a
// reference row, and no access row may collapse to a bare reference.
aburo/lowering:lower(source: "produce(): p |> consume(value: p)", mode: 0): l
|> if(l.argcount == 1 and l.argvaluekinds[0] == 1 and l.argvaluestarts[0] == 31 and l.argvalueends[0] == 32 and l.argfieldcounts[0] == 0 and l.argfieldstarts[0] == -1 and l.argfieldends[0] == -1 and l.argresolveinvocations[0] == 0)
    | then |> std/io:print.ln("PASS FA-LOWER-006 plain-reference-boundary kind=1 count=0 field-spans-absent")
    | else |> std/io:print.ln("RED FA-LOWER-006 plain-reference-boundary-broken")

// FA-LOWER-007 — the ruled illegal unbound chain stays a lowering-originated
// composition refusal when the argument is an access: hidden dataflow may
// not run regardless of argument shape.
aburo/lowering:lower(source: "produce() |> consume(value: p.floor)", mode: 0): l
|> if(l.refusalcount == 1 and l.nodecount == 0 and l.argcount == 0)
    | then |> std/io:print.ln("PASS FA-LOWER-007 unbound-chain-access-refusal refusalcount=1 nodecount=0 argcount=0")
    | else |> std/io:print.ln("RED FA-LOWER-007 unbound-chain-access-not-refused")
