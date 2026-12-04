// seed-cell witness — no stream, no in-program print surface.
// evaluates a capture-only program statically and prints the raw boot cells
// at st's base+ordinal offsets. pre-fix: cells 0..3 = 11/0/0/0 (first seed
// only). post-fix: 11/99/98/7 — every declared seed field at its ordinal.
//~ run

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import aburo/evaluator
import std/io

tor z8x { } -> [8]i64
z8x -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }
tor z32x { } -> [32]i64
z32x -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
tor z64x { } -> [64]i64
z64x -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor probe-source { } -> string
probe-source -> "capture(st) {\n    a: 11\n    fl: 99\n    prev: 98\n    pos: 7\n}\n"

probe-source(): src
|> z8x(): c8
|> z32x(): c32
|> z64x(): c64
|> aburo/lowering:lowerexecution(source: src, mode: 0): lx
|> aburo/evaluator:evaluate(source: src, mode: 0, captext: "", capcount: 0, capnamestarts: c8, capnameends: c8, capfieldbase: c8, capfieldcounts: c8, capfieldtext: "", fieldnamestarts: c8, fieldnameends: c8, receiptcount: 0, receiptnodes: c64, receiptdenotations: c64, receiptoutcomes: c64, armoutcomes: c32, deliverycount: 0, deliverynodes: c32, deliveryeffects: c32, deliveryordinals: c32, deliverydenotations: c32, deliverytags: c32, armeffects: c32, receiptactivations: c64, lx.staterootcount, lx.staterootnodes, lx.staterootkinds, lx.storecapacities, lx.staterootfieldcounts, lx.staterootseedexprs, lx.exprcount, lx.expropers, lx.exprlefts, lx.exprrights, lx.exprleafkinds, lx.exprleafstarts, lx.exprleafends, lx.exprleafroots, lx.exprleafslots, lx.exprleafindexexprs, lx.writecount, lx.writenodes, lx.writeordinals, lx.writeroots, lx.writepathkinds, lx.writepathslots, lx.writeindexexprs, lx.writerhsexprs, lx.writeblocks, lx.writeitems, lx.writepathstarts, lx.seedrowcount, lx.seedrowcaptures, lx.seedrowordinals, lx.seedrowexprs): e
|> std/io:print.ln("cells {{ e.cells[0]:d }}/{{ e.cells[1]:d }}/{{ e.cells[2]:d }}/{{ e.cells[3]:d }} muts={{ e.mutationcount:d }}")
