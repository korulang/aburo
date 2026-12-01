// PARSE-API-MULTIARG — red-first oracle for comma-separated multi-argument
// typed invocation surfaces, tracer shape `sum(a: x, b: y)` (SPEC §3, §4.3,
// §10.1).
//
// Ruledness evidence, enumerated before pinning: the multi-argument named
// invocation shape is not an invention of this lane. SPEC §4.3's RULED
// branch-payload-access direction spells `use(a: binding.a, b: binding.b)`;
// the README design-center example spells `fetch-repository(owner:
// "korulang", name: "koru")`; SPEC §7's ruled user-defined verb direction
// projects contracts like `sum { a: i32, b: i32 }` whose invocation surface
// is exactly this shape. What is measured absent is the surface itself:
// parse-api-red/multi_argument_surface_control.k pins that the strict slice
// refuses `consume(aa: x, ab: x)` at the comma (pos=13) and projects no rows.
//
// Minimal schema pressured here, and no more:
//   argumentcommastarts: [64]i64   exact source-global comma-separator spans
//   argumentcommarends:  [64]i64   (parallel to the existing argument rows)
// plus the behavioral extension that one invocation may own multiple typed
// argument rows. Every other needed column already exists:
// argumentinvocations (owner row), argumentordinals (zero-based ordinal,
// currently always written 0), label/colon-separator/value/reference spans.
//
// Comma ownership ruling, defended once: each comma separator row attaches to
// the argument it FOLLOWS, so the final argument of every invocation carries
// comma -1 and exactly (count-1) commas exist per invocation. This mirrors
// the existing argsep discipline — a separator is owned by and positioned
// after its element — and keeps every argument row self-contained: its own
// label, colon, value, and list-trailing punctuation cite one contiguous
// citation region for surgical transformation. The alternative (preceding
// comma ownership) carries identical information; what the schema discipline
// forbids is omitting the commas entirely, because the comma grammar admits
// surrounding whitespace (`[ \t]*,[ \t]*`, mirroring argsep), so comma bytes
// are NOT exactly recoverable from neighboring argument spans the way
// whitespace-forbidding access dots were in the deep-access lane. Explicit
// columns are the only honest reading of SPEC §10.1's "punctuation and trivia
// recoverable" ruling here.
//
// This schema invents nothing outside the ruled protocol: no literals (kind 2
// stays reserved pending the OPEN value model), no positional arguments, no
// expression language, no contract typing, no duplicate-label semantics
// (parse is vocabulary-blind; repeated labels are contract-validation
// pressure, never parse evidence), no value semantics. Nested invocation
// inside any argument position remains recognized-and-suppressed per the
// existing argnest discipline (SPEC §10.1 RULED illegality).
//
// Red classification measured first (2026-12-02 baseline): neither comma
// column exists in src/parse_api.k, so the first red is compile-time absence
// of the extended flat record schema — classified PARSE API-DESIGN GAP /
// multi-argument schema gap. Beneath it, the strict grammar itself refuses at
// the comma (measured by the surface control), so implementation is grammar
// plus projection work, not projection alone. Not upstream Koru:
// api_record_shape_control.k proves the substrate expresses scalar plus
// homogeneous fixed [64]i64 parallel tables. These expects must not be
// weakened to green the board.
//
// Byte layouts are pinned per probe below.
//~ run
//~ expect: PASS PARSE-API-MULTIARG-001 two-argument-rows owner=inv0 ordinals=0,1 comma=8..10-final-absent
//~ expect: PASS PARSE-API-MULTIARG-002 spec-4.3-field-access-shape kinds=3,3 refs-exact
//~ expect: PASS PARSE-API-MULTIARG-003 chain-context owner=inv1 unbound-reference-projects-exactly
//~ expect: PASS PARSE-API-MULTIARG-004 three-argument-ordering ordinals=0,1,2 commas=6..8,12..14,-1
//~ expect: PASS PARSE-API-MULTIARG-005 nested-in-second-position-recognized-not-accepted rows=0 malformed=0
//~ expect: PASS PARSE-API-MULTIARG-006 single-invocation-overflow count=65 overflow=1 invocationoverflow=0 row63-exact

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

// MULTIARG-001 — the canonical tracer. Byte layout of `sum(a: x, b: y)`:
//   sum=0..3 (=3 a=4..5 sep=5..7 x=7..8 comma=8..10 b=10..11 sep=11..13
//   y=13..14 )=14
// Both argument rows are owned by invocation row 0 in source order; the first
// carries the trailing comma separator 8..10, the final carries none.
aburo/parse_api:parse(source: "sum(a: x, b: y)", mode: 0): p
|> if(p.invocationcount == 1 and p.argumentcount == 2 and p.argumentoverflow == 0 and p.argumentinvocations[0] == 0 and p.argumentordinals[0] == 0 and p.argumentlabelstarts[0] == 4 and p.argumentlabelends[0] == 5 and p.argumentseparatorstarts[0] == 5 and p.argumentseparatorends[0] == 7 and p.argumentvaluekinds[0] == 1 and p.argumentvaluestarts[0] == 7 and p.argumentvalueends[0] == 8 and p.argumentreferencestarts[0] == 7 and p.argumentreferenceends[0] == 8 and p.argumentcommastarts[0] == 8 and p.argumentcommaends[0] == 10 and p.argumentinvocations[1] == 0 and p.argumentordinals[1] == 1 and p.argumentlabelstarts[1] == 10 and p.argumentlabelends[1] == 11 and p.argumentseparatorstarts[1] == 11 and p.argumentseparatorends[1] == 13 and p.argumentvaluekinds[1] == 1 and p.argumentvaluestarts[1] == 13 and p.argumentvalueends[1] == 14 and p.argumentreferencestarts[1] == 13 and p.argumentreferenceends[1] == 14 and p.argumentcommastarts[1] == -1 and p.argumentcommaends[1] == -1)
    | then |> std/io:print.ln("PASS PARSE-API-MULTIARG-001 two-argument-rows owner=inv0 ordinals=0,1 comma=8..10-final-absent")
    | else |> std/io:print.ln("RED PARSE-API-MULTIARG-001 two-argument-rows-absent-or-wrong")

// MULTIARG-002 — SPEC §4.3's ruled branch-payload-access spelling
// `use(a: binding.a, b: binding.b)`: field access in every argument position,
// not only the first. Byte layout:
//   use=0..3 (=3 a=4..5 sep=5..7 binding=7..14 dot=14..15 a=15..16
//   comma=16..18 b=18..19 sep=19..21 binding=21..28 dot=28..29 b=29..30 )=30
aburo/parse_api:parse(source: "use(a: binding.a, b: binding.b)", mode: 0): p
|> if(p.invocationcount == 1 and p.argumentcount == 2 and p.argumentinvocations[0] == 0 and p.argumentordinals[0] == 0 and p.argumentvaluekinds[0] == 3 and p.argumentvaluestarts[0] == 7 and p.argumentvalueends[0] == 16 and p.argumentreferencestarts[0] == 7 and p.argumentreferenceends[0] == 14 and p.argumentfieldstarts[0] == 15 and p.argumentfieldends[0] == 16 and p.argumentcommastarts[0] == 16 and p.argumentcommaends[0] == 18 and p.argumentinvocations[1] == 0 and p.argumentordinals[1] == 1 and p.argumentlabelstarts[1] == 18 and p.argumentlabelends[1] == 19 and p.argumentvaluekinds[1] == 3 and p.argumentvaluestarts[1] == 21 and p.argumentvalueends[1] == 30 and p.argumentreferencestarts[1] == 21 and p.argumentreferenceends[1] == 28 and p.argumentfieldstarts[1] == 29 and p.argumentfieldends[1] == 30 and p.argumentcommastarts[1] == -1)
    | then |> std/io:print.ln("PASS PARSE-API-MULTIARG-002 spec-4.3-field-access-shape kinds=3,3 refs-exact")
    | else |> std/io:print.ln("RED PARSE-API-MULTIARG-002 field-access-multi-argument-absent-or-wrong")

// MULTIARG-003 — chain context and unbound-reference neutrality. Byte layout
// of `produce(): x |> combine(a: x, b: missing)`:
//   produce=0..7 ()=7..9 bindsep=9..11 x=11..12 pipe=12..16 combine=16..23
//   (=23 a=24..25 sep=25..27 x=27..28 comma=28..30 b=30..31 sep=31..33
//   missing=33..40 )=40
// Both argument rows are owned by the SECOND invocation row (chain step 1).
// The unbound reference `missing` projects with exactly the same row shape as
// the chain-resolvable `x`: parse evidence never resolves bindings, and an
// unresolved reference is lowering/evaluator evidence, never a parse absence.
aburo/parse_api:parse(source: "produce(): x |> combine(a: x, b: missing)", mode: 0): p
|> if(p.invocationcount == 2 and p.invocationsteps[0] == 0 and p.invocationsteps[1] == 1 and p.argumentcount == 2 and p.argumentinvocations[0] == 1 and p.argumentordinals[0] == 0 and p.argumentlabelstarts[0] == 24 and p.argumentlabelends[0] == 25 and p.argumentvaluekinds[0] == 1 and p.argumentreferencestarts[0] == 27 and p.argumentreferenceends[0] == 28 and p.argumentcommastarts[0] == 28 and p.argumentcommaends[0] == 30 and p.argumentinvocations[1] == 1 and p.argumentordinals[1] == 1 and p.argumentlabelstarts[1] == 30 and p.argumentlabelends[1] == 31 and p.argumentvaluekinds[1] == 1 and p.argumentreferencestarts[1] == 33 and p.argumentreferenceends[1] == 40 and p.argumentcommastarts[1] == -1)
    | then |> std/io:print.ln("PASS PARSE-API-MULTIARG-003 chain-context owner=inv1 unbound-reference-projects-exactly")
    | else |> std/io:print.ln("RED PARSE-API-MULTIARG-003 chain-context-or-unbound-projection-wrong")

// MULTIARG-004 — ordering is ordinal evidence, not scan-position inference.
// Byte layout of `v(a: x, b: y, c: z)`:
//   v=0 (=1 a=2..3 sep=3..5 x=5..6 comma=6..8 b=8..9 sep=9..11 y=11..12
//   comma=12..14 c=14..15 sep=15..17 z=17..18 )=18
// Three rows in source order; commas trail rows 0 and 1 exactly; row 2 is
// final and carries none.
aburo/parse_api:parse(source: "v(a: x, b: y, c: z)", mode: 0): p
|> if(p.invocationcount == 1 and p.argumentcount == 3 and p.argumentoverflow == 0 and p.argumentordinals[0] == 0 and p.argumentordinals[1] == 1 and p.argumentordinals[2] == 2 and p.argumentinvocations[0] == 0 and p.argumentinvocations[1] == 0 and p.argumentinvocations[2] == 0 and p.argumentlabelstarts[0] == 2 and p.argumentlabelends[0] == 3 and p.argumentlabelstarts[1] == 8 and p.argumentlabelends[1] == 9 and p.argumentlabelstarts[2] == 14 and p.argumentlabelends[2] == 15 and p.argumentreferencestarts[0] == 5 and p.argumentreferenceends[0] == 6 and p.argumentreferencestarts[1] == 11 and p.argumentreferenceends[1] == 12 and p.argumentreferencestarts[2] == 17 and p.argumentreferenceends[2] == 18 and p.argumentcommastarts[0] == 6 and p.argumentcommaends[0] == 8 and p.argumentcommastarts[1] == 12 and p.argumentcommaends[1] == 14 and p.argumentcommastarts[2] == -1 and p.argumentcommaends[2] == -1)
    | then |> std/io:print.ln("PASS PARSE-API-MULTIARG-004 three-argument-ordering ordinals=0,1,2 commas=6..8,12..14,-1")
    | else |> std/io:print.ln("RED PARSE-API-MULTIARG-004 three-argument-ordering-absent-or-wrong")

// MULTIARG-005 — widening the argument list must not smuggle nested
// invocation in through later positions. `sum(a: x, b: other(y))` carries
// argnest in the second argument: the line remains grammatical (recognized,
// malformed=0) and the ruled illegality suppression still projects no
// executable rows — the same evidence tuple the chain-tail argnest probe
// pins in the execution-red nested-invocation board.
aburo/parse_api:parse(source: "sum(a: x, b: other(y))", mode: 0): p
|> if(p.itemcount == 1 and p.itemmalformed[0] == 0 and p.invocationcount == 0 and p.argumentcount == 0)
    | then |> std/io:print.ln("PASS PARSE-API-MULTIARG-005 nested-in-second-position-recognized-not-accepted rows=0 malformed=0")
    | else |> std/io:print.ln("RED PARSE-API-MULTIARG-005 nested-in-second-position-missed-or-misclassified")

// MULTIARG-006 — capacity/overflow boundaries, resolution-clean in ONE
// invocation. The surface control documented that resolution-clean argument
// overflow was unreachable while one invocation could carry at most one
// argument; multi-argument surface closes that measurement-shape limitation.
// 65 arguments `n: x` in one invocation: label k at 2+6k, separator 3+6k..5+6k,
// reference 5+6k..6+6k, comma 6+6k..8+6k. Logical count 65, exactly one
// overflowed row, row 63 is the last representable row (ordinal 63, label
// 380..381, reference 383..384, comma 384..386), and — the point of the probe —
// invocationcount stays 1 with invocationoverflow 0: argument overflow is now
// isolable from invocation overflow. Repeated labels are deliberate: parse is
// vocabulary-blind and duplicate-label meaning is contract-validation
// pressure, so this probe measures capacity and nothing else.
aburo/parse_api:parse(source: "v(n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x, n: x)", mode: 0): p
|> if(p.invocationcount == 1 and p.invocationoverflow == 0 and p.argumentcount == 65 and p.argumentoverflow == 1 and p.argumentinvocations[63] == 0 and p.argumentordinals[63] == 63 and p.argumentlabelstarts[63] == 380 and p.argumentlabelends[63] == 381 and p.argumentreferencestarts[63] == 383 and p.argumentreferenceends[63] == 384 and p.argumentcommastarts[63] == 384 and p.argumentcommaends[63] == 386)
    | then |> std/io:print.ln("PASS PARSE-API-MULTIARG-006 single-invocation-overflow count=65 overflow=1 invocationoverflow=0 row63-exact")
    | else |> std/io:print.ln("RED PARSE-API-MULTIARG-006 single-invocation-overflow-evidence-absent-or-wrong")
