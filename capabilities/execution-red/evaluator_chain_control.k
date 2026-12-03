// EVALUATOR-CHAIN-CONTROL — seam-attribution control for the evaluator
// oracle. Green today. It proves that every input the evaluator seam needs
// for tracer vertical 003 already exists upstream of evaluation:
//   * the lowering seam (implemented in src/lowering.k) produces the ordered
//     schedule nodes, the explicit alias introduction p@11..12, the typed
//     argument edge with reference p@31..32, and the structural resolution
//     edge joining reference to introduction — the exact execution input the
//     evaluator consumes;
//   * the vocabulary context and receipts are plain data rows constructible
//     in pure Koru (the context record below compiles and indexes), so no
//     bridge implementation is required for evaluation decision evidence to
//     be expressible.
// If the lowering half of this control ever goes red, the evaluator oracle's
// reds must be reclassified upstream before anyone touches evaluation.
//~ run
//~ expect: PASS EVALUATOR-CHAIN-CONTROL execution-input-available resolution-edge=31..32-to-11..12 vocabulary-context-expressible

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

tor capnamestarts-t { } -> [8]i64
capnamestarts-t -> [8]i64{ 0, 7, 0, 0, 0, 0, 0, 0 }

tor capnameends-t { } -> [8]i64
capnameends-t -> [8]i64{ 7, 14, 0, 0, 0, 0, 0, 0 }

tor capfieldbase-t { } -> [8]i64
capfieldbase-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor capfieldcounts-t { } -> [8]i64
capfieldcounts-t -> [8]i64{ 0, 1, 0, 0, 0, 0, 0, 0 }

tor fieldnamestarts-t { } -> [8]i64
fieldnamestarts-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor fieldnameends-t { } -> [8]i64
fieldnameends-t -> [8]i64{ 5, 0, 0, 0, 0, 0, 0, 0 }

tor receiptnodes-t { } -> [64]i64
receiptnodes-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptdenotations-t { } -> [64]i64
receiptdenotations-t -> [64]i64{ 777, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

aburo/lowering:lower(source: "produce(): p |> consume(value: p)", mode: 0): l
|> receiptdenotations-t(): rd
|> if(l.nodecount == 2 and l.nodealiasstarts[0] == 11 and l.nodealiasends[0] == 12 and l.nodebindingkinds[0] == 1 and l.nodepipes[0] == 1 and l.nodeedgefrom[1] == 0 and l.argcount == 1 and l.argvaluekinds[0] == 1 and l.argvaluestarts[0] == 31 and l.argvalueends[0] == 32 and l.argresolveinvocations[0] == 0 and l.argresolvestarts[0] == 11 and l.argresolveends[0] == 12 and l.refusalcount == 0 and rd[0] == 777)
    | then |> std/io:print.ln("PASS EVALUATOR-CHAIN-CONTROL execution-input-available resolution-edge=31..32-to-11..12 vocabulary-context-expressible")
    | else |> std/io:print.ln("RED EVALUATOR-CHAIN-CONTROL upstream-evidence-regressed")
