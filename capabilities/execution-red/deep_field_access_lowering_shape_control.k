// DEEP-LOWER-SHAPE-CONTROL — substrate control for the normalized depth-2+
// segment-carriage extension to lowering execution input. This is not a
// lowering stub and does not lower anything: it constructs one constant
// record so Koru itself proves the scalar plus homogeneous fixed [64]i64
// parallel-table shape expressible end to end. Owner rows in this schema are
// LOWERING argument rows after refusal compaction, never parse argument rows
// copied blindly. Count and overflow are structural completeness evidence.
// No selection, value representation, contract typing, custody, or bridge
// behavior is represented or implied.
//~ run
//~ expect: PASS DEEP-LOWER-SHAPE-CONTROL segment-record-compiles-and-indexes owner-rekeyed count-overflow-explicit

import std/io

tor segment-shape { seed: i64 } -> { argfieldsegmentcount: i64, argfieldsegmentarguments: [64]i64, argfieldsegmentordinals: [64]i64, argfieldsegmentstarts: [64]i64, argfieldsegmentends: [64]i64, argfieldsegmentoverflow: i64 }
segment-shape -> { argfieldsegmentcount: seed, argfieldsegmentarguments: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argfieldsegmentordinals: [64]i64{ 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argfieldsegmentstarts: [64]i64{ 33, 39, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argfieldsegmentends: [64]i64{ 38, 40, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argfieldsegmentoverflow: 0 }

segment-shape(seed: 2): shape |> if(shape.argfieldsegmentcount == 2 and shape.argfieldsegmentarguments[0] == 0 and shape.argfieldsegmentordinals[0] == 0 and shape.argfieldsegmentstarts[0] == 33 and shape.argfieldsegmentends[0] == 38 and shape.argfieldsegmentarguments[1] == 0 and shape.argfieldsegmentordinals[1] == 1 and shape.argfieldsegmentstarts[1] == 39 and shape.argfieldsegmentends[1] == 40 and shape.argfieldsegmentoverflow == 0 and shape.argfieldsegmentordinals[63] == 0)
    | then |> std/io:print.ln("PASS DEEP-LOWER-SHAPE-CONTROL segment-record-compiles-and-indexes owner-rekeyed count-overflow-explicit")
    | else |> std/io:print.ln("RED DEEP-LOWER-SHAPE-CONTROL wrong-shape-values")
