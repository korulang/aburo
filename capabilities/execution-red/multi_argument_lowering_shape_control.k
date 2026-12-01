// MARG-LOWER-SHAPE-CONTROL — substrate control for the comma-provenance
// schema extension to lowering execution input. This is not a lowering stub
// and does not lower anything: it constructs one constant record so Koru
// itself proves the scalar plus homogeneous fixed [64]i64 parallel-table
// shape expressible end to end. The base lowering record shape is already
// proven by lowering_exact_shape_control.k; this control covers only the two
// columns the multi-argument carriage lane adds: the trailing
// comma-separator citation spans. The values carried are the golden
// extension rows for the tracer `produce(): p |> consume(a: p, b: p)`: row 0
// comma 28..30, row 1 comma absent. Ordinals are deliberately not part of
// the extension — ordinal ordering is already machine-checkable through the
// exact per-row spans, so an ordinal column would be redundant evidence. No
// duplicate semantics, contract typing, or value representation is
// represented or implied — punctuation provenance only.
//~ run
//~ expect: PASS MARG-LOWER-SHAPE-CONTROL comma-record-compiles-and-indexes trailing-comma-ownership

import std/io

tor marg-shape { seed: i64 } -> { argcount: i64, argcommastarts: [64]i64, argcommaends: [64]i64 }
marg-shape -> { argcount: seed, argcommastarts: [64]i64{ 28, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argcommaends: [64]i64{ 30, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 } }

marg-shape(seed: 2): shape |> if(shape.argcount == 2 and shape.argcommastarts[0] == 28 and shape.argcommaends[0] == 30 and shape.argcommastarts[1] == -1 and shape.argcommaends[1] == -1 and shape.argcommastarts[63] == 0)
    | then |> std/io:print.ln("PASS MARG-LOWER-SHAPE-CONTROL comma-record-compiles-and-indexes trailing-comma-ownership")
    | else |> std/io:print.ln("RED MARG-LOWER-SHAPE-CONTROL wrong-shape-values")
