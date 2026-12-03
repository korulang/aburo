// EVALUATOR-OUTCOME-SHAPE-CONTROL — substrate control for the minimal
// outcome-routing extension to evaluator decision evidence. This is not an
// evaluator stub and does not evaluate anything: it constructs the exact
// scalar plus homogeneous fixed-array rows so Koru itself proves the shape is
// expressible end to end. The input rows are abstract structural evidence:
// armoutcomes is indexed by lowering arm row and carries opaque outcome
// identities; receiptoutcomes is parallel to the existing receipt rows. The
// output rows make the selected producer node, receipt outcome identity,
// matched structural arm row, and opaque payload denotation inspectable.
// No outcome spelling/pattern machinery, contract typing, resource validation,
// value representation, custody, semantic minting, invocation, or bridge
// behavior is represented or implied.
//~ run
//~ expect: PASS OUTCOME-EVAL-SHAPE-CONTROL outcome-record-and-context-rows-compile abstract-identity opaque-denotation

import std/io

tor armoutcomes-t { } -> [32]i64
armoutcomes-t -> [32]i64{ 0, 1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor receiptoutcomes-t { } -> [64]i64
receiptoutcomes-t -> [64]i64{ 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor outcome-shape { seed: i64 } -> { outcomecount: i64, outcomenodes: [64]i64, outcomeidentities: [64]i64, outcomearms: [64]i64, outcomedenotations: [64]i64 }
outcome-shape -> { outcomecount: seed, outcomenodes: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, outcomeidentities: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, outcomearms: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, outcomedenotations: [64]i64{ 777, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 } }

armoutcomes-t(): ao |> receiptoutcomes-t(): ro |> outcome-shape(seed: 1): shape |> if(shape.outcomecount == 1 and shape.outcomenodes[0] == 0 and shape.outcomeidentities[0] == 0 and shape.outcomearms[0] == 0 and shape.outcomedenotations[0] == 777 and shape.outcomenodes[63] == 0 and ao[0] == 0 and ao[1] == 1 and ao[2] == -1 and ro[0] == 0 and ro[1] == -1)
    | then |> std/io:print.ln("PASS OUTCOME-EVAL-SHAPE-CONTROL outcome-record-and-context-rows-compile abstract-identity opaque-denotation")
    | else |> std/io:print.ln("RED OUTCOME-EVAL-SHAPE-CONTROL wrong-shape-values")
