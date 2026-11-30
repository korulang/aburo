// PARSE-API-SHAPE-CONTROL — control for the oracle's pure-Koru data shape.
// The evaluator input contract chosen by these probes is one record of
// homogeneous fixed arrays plus scalar counts/verdicts. This control does not
// implement or mock the parse API; it measures the already-shipping itemizer
// record to prove that pure Koru consumers can receive and field/index-read
// that shape. The parse API probes use spans and stable integer indices for
// the same reason: no dynamically-sized heterogeneous AST is assumed.
//~ run
//~ expect: PASS PARSE-API-SHAPE-CONTROL fixed-record-parallel-arrays-consumable

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/itemizer
import std/io

aburo/itemizer:itemize(source: "one()\ntwo()", mode: 0): items
|> if(items.count == 2 and items.starts[0] == 0 and items.ends[0] == 5 and items.starts[1] == 6 and items.ends[1] == 11 and items.verdict == 0)
    | then |> std/io:print.ln("PASS PARSE-API-SHAPE-CONTROL fixed-record-parallel-arrays-consumable")
    | else |> std/io:print.ln("RED PARSE-API-SHAPE-CONTROL shape-not-consumable")
