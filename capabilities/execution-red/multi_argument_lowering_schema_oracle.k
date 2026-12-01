// LOWERING-MULTIARG-SCHEMA — execution-red oracle for the comma-provenance
// extension of the lowering record schema.
//
// Question pressured: do the trailing comma-separator citation spans cross
// the lowering seam — or is punctuation structure that SPEC §15.0 requires
// to survive shredded at the first seam that does not need it for dispatch?
//
// Scope ruling, against the parse lane's recorded design direction
// (b00bbd7: "neither seam needs new columns; the follow-up lane is
// behavioral cursor-by-ownership plus comma columns crossing lowering"):
// ordinals are NOT pinned as lowering columns. Ordinal ordering is already
// machine-checkable through the exact per-row label/value spans every
// argument row carries — rows are scan-ordered and never reorder — so an
// ordinal column would be redundant evidence, and this lane pins nothing it
// cannot pressure. Comma columns are different: the comma grammar admits
// surrounding whitespace (`[ \t]*,[ \t]*`, mirroring argsep), so comma bytes
// are NOT exactly recoverable from neighboring argument spans.
// concepts/frag-program-representation-must-survive-seams rules that
// lowering must not destroy what surgical transformation needs; argsep
// already crosses for exactly this reason. Comma ownership follows the
// parse-api ruling: each comma attaches to the argument it FOLLOWS, final
// argument carries -1.
//
// Red classification measured first (2026-12-02): neither argcommastarts nor
// argcommaends exists in src/lowering.k's record, so the first red is
// compile-time absence of the extended schema — classified LOWERING
// API-DESIGN GAP / multi-argument comma-provenance schema gap. The measured
// failure surface is a backend zig emission error (no field named
// 'argcommastarts' in the lower Output struct): Koru compiles the record
// access through and the absence materializes in emitted zig. Not upstream
// Koru: multi_argument_lowering_shape_control.k proves the substrate
// expresses the extension columns, and the base record shape is proven by
// lowering_exact_shape_control.k. Not missing parse evidence:
// multi_argument_lowering_parse_control.k proves the rows exist upstream.
// Compile-time absence and semantic wrongness are separate red classes by
// construction: while the columns are absent this file cannot compile, so
// no semantic claim is scored. These expects must not be weakened to green
// the board.
//~ run
//~ expect: PASS LOWER-MARG-SCHEMA-001 commas-cross comma=28..30-final-minus1
//~ expect: PASS LOWER-MARG-SCHEMA-002 three-argument-commas commas=6..8,12..14,-1 owners-exact
//~ expect: PASS LOWER-MARG-SCHEMA-003 chain-tail-commas middle-rows-ordered tail-row-comma-minus1

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

// LOWER-MARG-SCHEMA-001 — comma citations cross exactly on the tracer
// `produce(): p |> consume(a: p, b: p)`: row 0 carries 28..30, final row 1
// carries -1/-1 (trailing-comma ownership per the parse-api ruling).
aburo/lowering:lower(source: "produce(): p |> consume(a: p, b: p)", mode: 0): l
|> if(l.argcount == 2 and l.argcommastarts[0] == 28 and l.argcommaends[0] == 30 and l.argcommastarts[1] == -1 and l.argcommaends[1] == -1)
    | then |> std/io:print.ln("PASS LOWER-MARG-SCHEMA-001 commas-cross comma=28..30-final-minus1")
    | else |> std/io:print.ln("RED LOWER-MARG-SCHEMA-001 commas-absent-or-wrong")

// LOWER-MARG-SCHEMA-002 — three-argument comma exactness on the bare tracer
// `v(a: x, b: y, c: z)`: commas 6..8 and 12..14 trailing rows 0 and 1, final
// row 2 absent, all three rows owned by the single schedule node. Byte
// layout:
//   v=0 (=1 a=2..3 sep=3..5 x=5..6 comma=6..8 b=8..9 sep=9..11 y=11..12
//   comma=12..14 c=14..15 sep=15..17 z=17..18 )=18
aburo/lowering:lower(source: "v(a: x, b: y, c: z)", mode: 0): l
|> if(l.argcount == 3 and l.argnodes[0] == 0 and l.argnodes[1] == 0 and l.argnodes[2] == 0 and l.argcommastarts[0] == 6 and l.argcommaends[0] == 8 and l.argcommastarts[1] == 12 and l.argcommaends[1] == 14 and l.argcommastarts[2] == -1 and l.argcommaends[2] == -1)
    | then |> std/io:print.ln("PASS LOWER-MARG-SCHEMA-002 three-argument-commas commas=6..8,12..14,-1 owners-exact")
    | else |> std/io:print.ln("RED LOWER-MARG-SCHEMA-002 three-argument-commas-wrong")

// LOWER-MARG-SCHEMA-003 — comma provenance survives chain context: in
// `produce(): p |> consume(a: p, b: p): r |> use(c: p)` the middle rows keep
// their exact commas (28..30 trailing row 0, -1 on row 1) and the tail
// invocation's single row — final in its own list — carries -1.
aburo/lowering:lower(source: "produce(): p |> consume(a: p, b: p): r |> use(c: p)", mode: 0): l
|> if(l.argcount == 3 and l.argcommastarts[0] == 28 and l.argcommaends[0] == 30 and l.argcommastarts[1] == -1 and l.argcommastarts[2] == -1 and l.argcommaends[2] == -1)
    | then |> std/io:print.ln("PASS LOWER-MARG-SCHEMA-003 chain-tail-commas middle-rows-ordered tail-row-comma-minus1")
    | else |> std/io:print.ln("RED LOWER-MARG-SCHEMA-003 chain-tail-commas-wrong")
