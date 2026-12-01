// DEEP-EVAL-SHAPE-CONTROL — substrate control for the normalized depth-2+
// segment-carriage extension to the evaluator decision record. This is not an
// evaluator stub and does not evaluate anything: it constructs one constant
// record so Koru itself proves the scalar plus homogeneous fixed [64]i64
// parallel-table shape expressible end to end. Owner rows in this schema are
// DISPATCH-ARGUMENT rows after decision compaction, never lowering argument
// rows copied blindly. Count and overflow are structural completeness
// evidence. No selected field value, value representation, contract typing,
// custody, or bridge behavior is represented or implied.
//~ run
//~ expect: PASS DEEP-EVAL-SHAPE-CONTROL segment-record-compiles-and-indexes owner-rekeyed count-overflow-explicit

import std/io

tor segment-shape { seed: i64 } -> { dargaccesssegmentcount: i64, dargaccesssegmentarguments: [64]i64, dargaccesssegmentordinals: [64]i64, dargaccesssegmentstarts: [64]i64, dargaccesssegmentends: [64]i64, dargaccesssegmentoverflow: i64 }
segment-shape -> { dargaccesssegmentcount: seed, dargaccesssegmentarguments: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargaccesssegmentordinals: [64]i64{ 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargaccesssegmentstarts: [64]i64{ 33, 39, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargaccesssegmentends: [64]i64{ 38, 40, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargaccesssegmentoverflow: 0 }

segment-shape(seed: 2): shape |> if(shape.dargaccesssegmentcount == 2 and shape.dargaccesssegmentarguments[0] == 0 and shape.dargaccesssegmentordinals[0] == 0 and shape.dargaccesssegmentstarts[0] == 33 and shape.dargaccesssegmentends[0] == 38 and shape.dargaccesssegmentarguments[1] == 0 and shape.dargaccesssegmentordinals[1] == 1 and shape.dargaccesssegmentstarts[1] == 39 and shape.dargaccesssegmentends[1] == 40 and shape.dargaccesssegmentoverflow == 0 and shape.dargaccesssegmentordinals[63] == 0)
    | then |> std/io:print.ln("PASS DEEP-EVAL-SHAPE-CONTROL segment-record-compiles-and-indexes owner-rekeyed count-overflow-explicit")
    | else |> std/io:print.ln("RED DEEP-EVAL-SHAPE-CONTROL wrong-shape-values")
