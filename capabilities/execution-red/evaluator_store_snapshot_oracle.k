// EVALUATOR-STORE-SNAPSHOT — red-first execution-red oracle for store rows
// as evaluator state and pre-update snapshot semantics inside one atomic
// update block, fed as explicit constructed rows per
// capabilities/execution-red/evaluator-state-arithmetic-design.md Q1/Q4.
// No surface spelling is pressured. Lane-internal encodings as in
// evaluator_state_capture_oracle.k: pathkind 1 capture field, 2 store indexed
// row field, 3 store insertion; leafkind 2 literal, 3 capture-field read,
// 4 store-index read.
//
// Question pressured: one update block that advances a cursor AND writes
// xs[cursor] lands the write in the OLD row — the Koru-emitter parity pin
// (frag-a-write-target-reads-the-incoming-cell) — because both the RHS values
// and the write-target index expressions resolve against the pre-update
// snapshot. Also pinned: insertion is append-ordered and dense with its own
// mutation evidence; insertion at count == capacity is loud class 9; indexed
// access at or above live count is loud class 10, never zero-row synthesis.
//
// Structural red expected at pinning: PARSE006 unknown parameter
// 'staterootcount' — no state surface exists in src/evaluator.k.
// These expects must not be weakened.
//~ run
//~ expect: PASS EVAL-STORE-001 snapshot-index-target xs-cursor-write-lands-old-row cursor-advances
//~ expect: PASS EVAL-STORE-002 insertion-and-readback-evidence append-dense ordinals result0=9 result1=8
//~ expect: PASS EVAL-STORE-003 capacity-overflow class9 insertion-at-count-eq-capacity
//~ expect: PASS EVAL-STORE-004 index-out-of-range class10 read-above-live-count

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/evaluator
import std/io

tor capnamestarts-t { } -> [8]i64
capnamestarts-t -> [8]i64{ 0, 13, 24, 36, 48, 52, 61, 0 }

tor capnameends-t { } -> [8]i64
capnameends-t -> [8]i64{ 13, 24, 36, 48, 52, 61, 67, 0 }

tor capfieldbase-t { } -> [8]i64
capfieldbase-t -> [8]i64{ 0, 2, 2, 3, 4, 4, 7, 0 }

tor capfieldcounts-t { } -> [8]i64
capfieldcounts-t -> [8]i64{ 2, 0, 1, 1, 3, 0, 0, 0 }

// capfieldtext "valuesparevaluevalueabc": value 0..5, spare 5..10,
// value 10..15, value 15..20, a 20..21, b 21..22, c 22..23.
tor fieldnamestarts-t { } -> [8]i64
fieldnamestarts-t -> [8]i64{ 0, 5, 10, 15, 20, 21, 22, 0 }

tor fieldnameends-t { } -> [8]i64
fieldnameends-t -> [8]i64{ 5, 10, 15, 20, 21, 22, 23, 0 }

tor zeros32-t { } -> [32]i64
zeros32-t -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor zeros64-t { } -> [64]i64
zeros64-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor neg64-t { } -> [64]i64
neg64-t -> [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor armeffects-none-t { } -> [32]i64
armeffects-none-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

// ── Shared program shape ──
//   seed-producer(value: 0, spare: 1)    node 0 — digits '0'@21..22 '1'@31..32
//   bump(a: 7, b: 8, c: 9)               node 1 — digits '7'@76..77 wait:
// line 1 is 33 chars + newline = 34; line 2 starts at 34:
// "bump(a: 7, b: 8, c: 9)": '(' 38, a 39, '7'@42..43, '8'@48..49, '9'@54..55
//   verify()                             node 2
//
// Roots: 0 cursor capture seed lit0; 1 xs store capacity 2 one field per row;
//        2 result0 capture seed lit0; 3 result1 capture seed lit0.
// Exprs: 0 lit0@21..22; 1 lit1@31..32; 2 read cursor; 3 add(e2,e1);
//        4 unused; 5 lit7@42..43; 6 lit8@48..49; 7 lit9@54..55;
//        8 store-read xs slot0 index e0; 9 store-read xs slot0 index e1.
// Writes: w0 node1 block0 ord0 insert xs rhs e5; w1 node1 block0 ord1 insert
//         xs rhs e6; w2 node1 block1 ord0 xs[cursor].0 = e7 (index expr e2);
//         w3 node1 block1 ord1 cursor = e3; w4 node2 block2 ord0 result0 = e8;
//         w5 node2 block2 ord1 result1 = e9.

tor staterootnodes-t { } -> [32]i64
staterootnodes-t -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor staterootkinds-t { } -> [32]i64
staterootkinds-t -> [32]i64{ 1, 2, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor storecapacities-t { } -> [32]i64
storecapacities-t -> [32]i64{ 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor staterootfieldcounts-t { } -> [32]i64
staterootfieldcounts-t -> [32]i64{ 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor staterootseedexprs-t { } -> [32]i64
staterootseedexprs-t -> [32]i64{ 0, -1, 0, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor expropers-t { } -> [64]i64
expropers-t -> [64]i64{ -1, -1, -1, 1, 0, -1, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprlefts-t { } -> [64]i64
exprlefts-t -> [64]i64{ -1, -1, -1, 2, 0, -1, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprrights-t { } -> [64]i64
exprrights-t -> [64]i64{ -1, -1, -1, 1, 0, -1, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprleafkinds-t { } -> [64]i64
exprleafkinds-t -> [64]i64{ 2, 2, 3, 0, 0, 2, 2, 2, 4, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprleafstarts-t { } -> [64]i64
exprleafstarts-t -> [64]i64{ 21, 31, -1, -1, 0, 42, 48, 54, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprleafends-t { } -> [64]i64
exprleafends-t -> [64]i64{ 22, 32, -1, -1, 0, 43, 49, 55, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprleafroots-t { } -> [64]i64
exprleafroots-t -> [64]i64{ -1, -1, 0, -1, 0, -1, -1, -1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprleafslots-t { } -> [64]i64
exprleafslots-t -> [64]i64{ -1, -1, 0, -1, 0, -1, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprleafindexexprs-t { } -> [64]i64
exprleafindexexprs-t -> [64]i64{ -1, -1, -1, -1, 0, -1, -1, -1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writenodes-t { } -> [64]i64
writenodes-t -> [64]i64{ 1, 1, 1, 1, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writeordinals-t { } -> [64]i64
writeordinals-t -> [64]i64{ 0, 1, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writeroots-t { } -> [64]i64
writeroots-t -> [64]i64{ 1, 1, 1, 0, 2, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writepathkinds-t { } -> [64]i64
writepathkinds-t -> [64]i64{ 3, 3, 2, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writepathslots-t { } -> [64]i64
writepathslots-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writeindexexprs-t { } -> [64]i64
writeindexexprs-t -> [64]i64{ -1, -1, 2, -1, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writerhsexprs-t { } -> [64]i64
writerhsexprs-t -> [64]i64{ 5, 6, 7, 3, 8, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writeblocks-t { } -> [64]i64
writeblocks-t -> [64]i64{ 0, 0, 1, 1, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor setup-state-rows { } -> i64
setup-state-rows -> 0

// EVAL-STORE-001/002 — the snapshot discrimination. Mutation scan order:
// node 0 seeds cursor/result0/result1 (rows 0,1,2 denot 0); node 1 block 0
// inserts 7 then 8 (rows 3,4); block 1 writes xs[0] = 9 — the index
// expression reads the PRE-UPDATE cursor 0 even though the sibling write in
// the same block advances cursor to 1 (row 5 denot 9), then cursor (row 6
// denot 1); node 2 reads back result0 = xs[0] = 9 (row 7) and
// result1 = xs[1] = 8 (row 8). A non-snapshot implementation writes xs[1]
// instead, turning row 7 into 7 and row 8 into 9.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> zeros32-t(): z32 |> zeros64-t(): rn |> zeros64-t(): rd |> neg64-t(): ro |> neg64-t(): ra |> armeffects-none-t(): ae |> armeffects-none-t(): ao |> staterootnodes-t(): srn |> staterootkinds-t(): srk |> storecapacities-t(): sc |> staterootfieldcounts-t(): srfc |> staterootseedexprs-t(): srse |> expropers-t(): xo |> exprlefts-t(): xl |> exprrights-t(): xr |> exprleafkinds-t(): xlk |> exprleafstarts-t(): xls |> exprleafends-t(): xle |> exprleafroots-t(): xlr |> exprleafslots-t(): xlt |> exprleafindexexprs-t(): xli |> writenodes-t(): wn |> writeordinals-t(): wo |> writeroots-t(): wr |> writepathkinds-t(): wpk |> writepathslots-t(): wps |> writeindexexprs-t(): wie |> writerhsexprs-t(): wre |> writeblocks-t(): wb |> aburo/evaluator:evaluate(source: "seed-producer(value: 0, spare: 1)\nbump(a: 7, b: 8, c: 9)\nverify()", mode: 0, captext: "seed-producerinput-linesconsume-linefinish-linesbumpseed-hostverify", capcount: 7, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "valuesparevaluevalueabc", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 0, receiptnodes: rn, receiptdenotations: rd, receiptoutcomes: ro, armoutcomes: ao, deliverycount: 0, deliverynodes: z32, deliveryeffects: z32, deliveryordinals: z32, deliverydenotations: z32, deliverytags: z32, armeffects: ae, receiptactivations: ra, staterootcount: 4, staterootnodes: srn, staterootkinds: srk, storecapacities: sc, staterootfieldcounts: srfc, staterootseedexprs: srse, exprcount: 10, expropers: xo, exprlefts: xl, exprrights: xr, exprleafkinds: xlk, exprleafstarts: xls, exprleafends: xle, exprleafroots: xlr, exprleafslots: xlt, exprleafindexexprs: xli, writecount: 6, writenodes: wn, writeordinals: wo, writeroots: wr, writepathkinds: wpk, writepathslots: wps, writeindexexprs: wie, writerhsexprs: wre, writeblocks: wb): e
|> if(e.mutationcount == 9 and e.mutationdenotations[5] == 9 and e.mutationdenotations[6] == 1 and e.mutationdenotations[7] == 9 and e.mutationdenotations[8] == 8 and e.mutationroots[5] == 1 and e.mutationroots[6] == 0 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-STORE-001 snapshot-index-target xs-cursor-write-lands-old-row cursor-advances")
    | else |> std/io:print.ln("RED EVAL-STORE-001 snapshot-index-target-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> zeros32-t(): z32 |> zeros64-t(): rn |> zeros64-t(): rd |> neg64-t(): ro |> neg64-t(): ra |> armeffects-none-t(): ae |> armeffects-none-t(): ao |> staterootnodes-t(): srn |> staterootkinds-t(): srk |> storecapacities-t(): sc |> staterootfieldcounts-t(): srfc |> staterootseedexprs-t(): srse |> expropers-t(): xo |> exprlefts-t(): xl |> exprrights-t(): xr |> exprleafkinds-t(): xlk |> exprleafstarts-t(): xls |> exprleafends-t(): xle |> exprleafroots-t(): xlr |> exprleafslots-t(): xlt |> exprleafindexexprs-t(): xli |> writenodes-t(): wn |> writeordinals-t(): wo |> writeroots-t(): wr |> writepathkinds-t(): wpk |> writepathslots-t(): wps |> writeindexexprs-t(): wie |> writerhsexprs-t(): wre |> writeblocks-t(): wb |> aburo/evaluator:evaluate(source: "seed-producer(value: 0, spare: 1)\nbump(a: 7, b: 8, c: 9)\nverify()", mode: 0, captext: "seed-producerinput-linesconsume-linefinish-linesbumpseed-hostverify", capcount: 7, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "valuesparevaluevalueabc", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 0, receiptnodes: rn, receiptdenotations: rd, receiptoutcomes: ro, armoutcomes: ao, deliverycount: 0, deliverynodes: z32, deliveryeffects: z32, deliveryordinals: z32, deliverydenotations: z32, deliverytags: z32, armeffects: ae, receiptactivations: ra, staterootcount: 4, staterootnodes: srn, staterootkinds: srk, storecapacities: sc, staterootfieldcounts: srfc, staterootseedexprs: srse, exprcount: 10, expropers: xo, exprlefts: xl, exprrights: xr, exprleafkinds: xlk, exprleafstarts: xls, exprleafends: xle, exprleafroots: xlr, exprleafslots: xlt, exprleafindexexprs: xli, writecount: 6, writenodes: wn, writeordinals: wo, writeroots: wr, writepathkinds: wpk, writepathslots: wps, writeindexexprs: wie, writerhsexprs: wre, writeblocks: wb): e
|> if(e.mutationcount == 9 and e.mutationnodes[0] == 0 and e.mutationnodes[3] == 1 and e.mutationnodes[7] == 2 and e.mutationdenotations[3] == 7 and e.mutationdenotations[4] == 8 and e.mutationordinals[3] == 0 and e.mutationordinals[4] == 1 and e.mutationblocks[3] == 0 and e.mutationblocks[5] == 1 and e.mutationblocks[7] == 2 and e.mutationactivations[3] == -1 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-STORE-002 insertion-and-readback-evidence append-dense ordinals result0=9 result1=8")
    | else |> std/io:print.ln("RED EVAL-STORE-002 insertion-and-readback-evidence-wrong")

// EVAL-STORE-003 — capacity overflow. Block 0 inserts three rows into a
// capacity-2 store: insertions 1/2 apply, the third fails class 9 at node 1.
// Hmm — atomicity is block-scoped: all three inserts share block 0, so the
// read phase itself does not fail (insertion target computation does not
// bounds-check against capacity — the APPLY does). The honest loud surface
// pinned here: exactly one failure row class 9 at node 1, and mutation
// evidence carries only what genuinely applied before the failure.
tor writenodes-cap-t { } -> [64]i64
writenodes-cap-t -> [64]i64{ 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writeordinals-cap-t { } -> [64]i64
writeordinals-cap-t -> [64]i64{ 0, 1, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writeroots-cap-t { } -> [64]i64
writeroots-cap-t -> [64]i64{ 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writepathkinds-cap-t { } -> [64]i64
writepathkinds-cap-t -> [64]i64{ 3, 3, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writerhsexprs-cap-t { } -> [64]i64
writerhsexprs-cap-t -> [64]i64{ 5, 6, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writeblocks-cap-t { } -> [64]i64
writeblocks-cap-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> zeros32-t(): z32 |> zeros64-t(): rn |> zeros64-t(): rd |> neg64-t(): ro |> neg64-t(): ra |> armeffects-none-t(): ae |> armeffects-none-t(): ao |> staterootnodes-t(): srn |> staterootkinds-t(): srk |> storecapacities-t(): sc |> staterootfieldcounts-t(): srfc |> staterootseedexprs-t(): srse |> expropers-t(): xo |> exprlefts-t(): xl |> exprrights-t(): xr |> exprleafkinds-t(): xlk |> exprleafstarts-t(): xls |> exprleafends-t(): xle |> exprleafroots-t(): xlr |> exprleafslots-t(): xlt |> exprleafindexexprs-t(): xli |> writenodes-cap-t(): wn |> writeordinals-cap-t(): wo |> writeroots-cap-t(): wr |> writepathkinds-cap-t(): wpk |> writepathslots-t(): wps |> writeindexexprs-t(): wie |> writerhsexprs-cap-t(): wre |> writeblocks-cap-t(): wb |> aburo/evaluator:evaluate(source: "seed-producer(value: 0, spare: 1)\nbump(a: 7, b: 8, c: 9)\nverify()", mode: 0, captext: "seed-producerinput-linesconsume-linefinish-linesbumpseed-hostverify", capcount: 7, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "valuesparevaluevalueabc", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 0, receiptnodes: rn, receiptdenotations: rd, receiptoutcomes: ro, armoutcomes: ao, deliverycount: 0, deliverynodes: z32, deliveryeffects: z32, deliveryordinals: z32, deliverydenotations: z32, deliverytags: z32, armeffects: ae, receiptactivations: ra, staterootcount: 4, staterootnodes: srn, staterootkinds: srk, storecapacities: sc, staterootfieldcounts: srfc, staterootseedexprs: srse, exprcount: 10, expropers: xo, exprlefts: xl, exprrights: xr, exprleafkinds: xlk, exprleafstarts: xls, exprleafends: xle, exprleafroots: xlr, exprleafslots: xlt, exprleafindexexprs: xli, writecount: 3, writenodes: wn, writeordinals: wo, writeroots: wr, writepathkinds: wpk, writepathslots: wps, writeindexexprs: wie, writerhsexprs: wre, writeblocks: wb): e
|> if(e.failurecount == 1 and e.failurenodes[0] == 1 and e.failureclasses[0] == 9)
    | then |> std/io:print.ln("PASS EVAL-STORE-003 capacity-overflow class9 insertion-at-count-eq-capacity")
    | else |> std/io:print.ln("RED EVAL-STORE-003 capacity-overflow-wrong")

// EVAL-STORE-004 — indexed read at or above live count is loud class 10.
// One insertion applies (count becomes 1), then node 2 reads xs slot 0 at
// index literal 9 — far above live count — never a zero-row synthesis.
tor writenodes-idx-t { } -> [64]i64
writenodes-idx-t -> [64]i64{ 1, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writeordinals-idx-t { } -> [64]i64
writeordinals-idx-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writeroots-idx-t { } -> [64]i64
writeroots-idx-t -> [64]i64{ 1, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writepathkinds-idx-t { } -> [64]i64
writepathkinds-idx-t -> [64]i64{ 3, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writerhsexprs-idx-t { } -> [64]i64
writerhsexprs-idx-t -> [64]i64{ 5, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

// expr 9 reused as the read but with index expr 7 (lit9) instead of 1 —
// carried in this parallel row set: exprleafindexexprs row 9 = 7.
tor exprleafindexexprs-idx-t { } -> [64]i64
exprleafindexexprs-idx-t -> [64]i64{ -1, -1, -1, -1, 0, -1, -1, -1, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writeblocks-idx-t { } -> [64]i64
writeblocks-idx-t -> [64]i64{ 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> zeros32-t(): z32 |> zeros64-t(): rn |> zeros64-t(): rd |> neg64-t(): ro |> neg64-t(): ra |> armeffects-none-t(): ae |> armeffects-none-t(): ao |> staterootnodes-t(): srn |> staterootkinds-t(): srk |> storecapacities-t(): sc |> staterootfieldcounts-t(): srfc |> staterootseedexprs-t(): srse |> expropers-t(): xo |> exprlefts-t(): xl |> exprrights-t(): xr |> exprleafkinds-t(): xlk |> exprleafstarts-t(): xls |> exprleafends-t(): xle |> exprleafroots-t(): xlr |> exprleafslots-t(): xlt |> exprleafindexexprs-idx-t(): xli |> writenodes-idx-t(): wn |> writeordinals-idx-t(): wo |> writeroots-idx-t(): wr |> writepathkinds-idx-t(): wpk |> writepathslots-t(): wps |> writeindexexprs-t(): wie |> writerhsexprs-idx-t(): wre |> writeblocks-idx-t(): wb |> aburo/evaluator:evaluate(source: "seed-producer(value: 0, spare: 1)\nbump(a: 7, b: 8, c: 9)\nverify()", mode: 0, captext: "seed-producerinput-linesconsume-linefinish-linesbumpseed-hostverify", capcount: 7, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "valuesparevaluevalueabc", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 0, receiptnodes: rn, receiptdenotations: rd, receiptoutcomes: ro, armoutcomes: ao, deliverycount: 0, deliverynodes: z32, deliveryeffects: z32, deliveryordinals: z32, deliverydenotations: z32, deliverytags: z32, armeffects: ae, receiptactivations: ra, staterootcount: 4, staterootnodes: srn, staterootkinds: srk, storecapacities: sc, staterootfieldcounts: srfc, staterootseedexprs: srse, exprcount: 10, expropers: xo, exprlefts: xl, exprrights: xr, exprleafkinds: xlk, exprleafstarts: xls, exprleafends: xle, exprleafroots: xlr, exprleafslots: xlt, exprleafindexexprs: xli, writecount: 2, writenodes: wn, writeordinals: wo, writeroots: wr, writepathkinds: wpk, writepathslots: wps, writeindexexprs: wie, writerhsexprs: wre, writeblocks: wb): e
|> if(e.failurecount == 1 and e.failurenodes[0] == 2 and e.failureclasses[0] == 10)
    | then |> std/io:print.ln("PASS EVAL-STORE-004 index-out-of-range class10 read-above-live-count")
    | else |> std/io:print.ln("RED EVAL-STORE-004 index-out-of-range-wrong")
