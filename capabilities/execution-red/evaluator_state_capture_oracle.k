// EVALUATOR-STATE-CAPTURE — red-first execution-red oracle for evaluator-owned
// mutable capture state, atomic update blocks, and arithmetic denotations,
// fed EXPLICITLY as constructed rows per the execution-red pattern of
// capabilities/execution-red/evaluator-state-arithmetic-design.md. No surface
// spelling is pressured: state-root rows, expression-tree rows, and write rows
// are abstract integer input evidence standing in for the lowering carriage
// the design assigns to a later parse/lowering lane. Operator identities are
// lane-internal abstract integers: 1 add, 2 sub, 3 mul, 4 truncating div.
// Leaf kinds follow the design: 0 operator/none, 2 literal, 3 capture-field
// read, 4 store-index read, 5 store count. Write path kinds: 1 capture field,
// 2 store indexed row field, 3 store insertion.
//
// Question pressured: capture cells keyed by static introduction node with NO
// generation column accumulate across activation generations in scan order;
// the terminal body reads the final accumulated state; arithmetic produces
// inline plain-int i64 denotations; overflow is loud failure class 7 with zero
// partial writes; division by zero is class 8; a read of a root whose seed
// never evaluated is class 11, never a zero/default.
//
// Structural red expected at pinning: PARSE006 unknown parameter
// 'staterootcount' (and every sibling state/expr/write input row), since
// src/evaluator.k carries no state surface at all. Deliberately outside this
// lane: surface spellings, lowering carriage implementation, guards/control
// rows/iteration (classes 12), narrowing value model, negative literal
// spellings, grids, removal semantics. These expects must not be weakened.
//~ run
//~ expect: PASS EVAL-STATE-001 cross-generation-accumulation three-deliveries mutations1,2,3 terminal-reads-3 no-generation-column
//~ expect: PASS EVAL-STATE-002 seed-and-order-evidence seeds-activationless increment-keys0,1,2 terminal-key-1 failurecount0
//~ expect: PASS EVAL-STATE-003 overflow-loud class7 zero-writes-from-block dispatch-suppressed seed-only-mutation
//~ expect: PASS EVAL-STATE-004 division-by-zero class8 distinct-from-overflow
//~ expect: PASS EVAL-STATE-005 unseeded-read-refusal class11 generation-keyed never-zero

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/evaluator
import std/io

tor capnamestarts-t { } -> [8]i64
capnamestarts-t -> [8]i64{ 0, 13, 24, 36, 48, 52, 0, 0 }

tor capnameends-t { } -> [8]i64
capnameends-t -> [8]i64{ 13, 24, 36, 48, 52, 61, 0, 0 }

tor capfieldbase-t { } -> [8]i64
capfieldbase-t -> [8]i64{ 0, 2, 2, 3, 4, 4, 0, 0 }

tor capfieldcounts-t { } -> [8]i64
capfieldcounts-t -> [8]i64{ 2, 0, 1, 1, 0, 0, 0, 0 }

// capfieldtext is "valuesparevaluevalue": seed cap fields value/spare at rows
// 0/1, consume value row 2, finish value row 3.
tor fieldnamestarts-t { } -> [8]i64
fieldnamestarts-t -> [8]i64{ 0, 5, 10, 15, 0, 0, 0, 0 }

tor fieldnameends-t { } -> [8]i64
fieldnameends-t -> [8]i64{ 5, 10, 15, 20, 0, 0, 0, 0 }

tor zeros32-t { } -> [32]i64
zeros32-t -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor neg32-t { } -> [32]i64
neg32-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor zeros64-t { } -> [64]i64
zeros64-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor neg64-t { } -> [64]i64
neg64-t -> [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

// Delivery rows: three line deliveries against producer node 1 (input-lines),
// effect identity 42, ordinals 10/11/12, payload denotations 701/702/703.
tor delnodes-t { } -> [32]i64
delnodes-t -> [32]i64{ 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor deleffects-t { } -> [32]i64
deleffects-t -> [32]i64{ 42, 42, 42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor delordinals-t { } -> [32]i64
delordinals-t -> [32]i64{ 10, 11, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor deldenots-t { } -> [32]i64
deldenots-t -> [32]i64{ 701, 702, 703, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor deltags-t { } -> [32]i64
deltags-t -> [32]i64{ 61, 61, 61, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

// One terminal receipt: producer node 1 answered done outcome 90 payload 900,
// activationless key -1.
tor receiptnodes-t { } -> [64]i64
receiptnodes-t -> [64]i64{ 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptdenots-t { } -> [64]i64
receiptdenots-t -> [64]i64{ 900, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptoutcomes-t { } -> [64]i64
receiptoutcomes-t -> [64]i64{ 90, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptacts-t { } -> [64]i64
receiptacts-t -> [64]i64{ -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor armeffects-t { } -> [32]i64
armeffects-t -> [32]i64{ 42, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor armoutcomes-t { } -> [32]i64
armoutcomes-t -> [32]i64{ -1, 90, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

// ── State/expr/write rows for the accumulation vertical ──
// Program:
//   seed-producer(value: 0, spare: 1)     node 0, static, scan-first
//   input-lines()                         node 1, static producer
//   ! line l |> consume-line(value: l)    node 2, effect arm 0
//   | done n |> finish-lines(value: n)    node 3, terminal arm 1
// digit spans in line 1: '0'@21..22, '1'@31..32.
//
// Roots: 0 = count capture introduced at node 0 seeded by expr 0;
//        1 = result capture introduced at node 0 seeded by expr 0.
// Exprs: 0 = literal leaf '0'@21..22; 1 = capture-read root 0 slot 0;
//        2 = literal leaf '1'@31..32; 3 = add(expr1, expr2).
// Writes: w0 node 2 block 0 ordinal 0 root 0 capture-field slot 0 rhs expr 3;
//         w1 node 3 block 1 ordinal 0 root 1 capture-field slot 0 rhs expr 1.

tor staterootnodes-t { } -> [32]i64
staterootnodes-t -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor staterootkinds-t { } -> [32]i64
staterootkinds-t -> [32]i64{ 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor staterootfieldcounts-t { } -> [32]i64
staterootfieldcounts-t -> [32]i64{ 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor staterootseedexprs-t { } -> [32]i64
staterootseedexprs-t -> [32]i64{ 0, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor expropers-t { } -> [64]i64
expropers-t -> [64]i64{ -1, -1, -1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprlefts-t { } -> [64]i64
exprlefts-t -> [64]i64{ -1, -1, -1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprrights-t { } -> [64]i64
exprrights-t -> [64]i64{ -1, -1, -1, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprleafkinds-t { } -> [64]i64
exprleafkinds-t -> [64]i64{ 2, 3, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprleafstarts-t { } -> [64]i64
exprleafstarts-t -> [64]i64{ 21, -1, 31, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprleafends-t { } -> [64]i64
exprleafends-t -> [64]i64{ 22, -1, 32, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprleafroots-t { } -> [64]i64
exprleafroots-t -> [64]i64{ -1, 0, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprleafslots-t { } -> [64]i64
exprleafslots-t -> [64]i64{ -1, 0, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprleafindexexprs-t { } -> [64]i64
exprleafindexexprs-t -> [64]i64{ -1, -1, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writenodes-t { } -> [64]i64
writenodes-t -> [64]i64{ 2, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writeordinals-t { } -> [64]i64
writeordinals-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writeroots-t { } -> [64]i64
writeroots-t -> [64]i64{ 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writepathkinds-t { } -> [64]i64
writepathkinds-t -> [64]i64{ 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writepathslots-t { } -> [64]i64
writepathslots-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writeindexexprs-t { } -> [64]i64
writeindexexprs-t -> [64]i64{ -1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writerhsexprs-t { } -> [64]i64
writerhsexprs-t -> [64]i64{ 3, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writeblocks-t { } -> [64]i64
writeblocks-t -> [64]i64{ 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

// EVAL-STATE-001/002 — three deliveries increment the capture once per
// generation. Mutation rows in scan order: seed count 0 (key -1), seed
// result 0 (key -1), then 1/2/3 keyed 0/1/2, then the terminal copy of the
// final count into result — denotation exactly 3, keyed -1. The cell itself
// carries no generation column: generation 2 reads what generation 1 wrote.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> delnodes-t(): v6 |> deleffects-t(): v7 |> delordinals-t(): v8 |> deldenots-t(): v9 |> deltags-t(): v10 |> receiptnodes-t(): v11 |> receiptdenots-t(): v12 |> receiptoutcomes-t(): v13 |> receiptacts-t(): v14 |> armeffects-t(): v15 |> armoutcomes-t(): v16 |> zeros32-t(): z32 |> staterootnodes-t(): srn |> staterootkinds-t(): srk |> staterootfieldcounts-t(): srfc |> staterootseedexprs-t(): srse |> expropers-t(): xo |> exprlefts-t(): xl |> exprrights-t(): xr |> exprleafkinds-t(): xlk |> exprleafstarts-t(): xls |> exprleafends-t(): xle |> exprleafroots-t(): xlr |> exprleafslots-t(): xlt |> exprleafindexexprs-t(): xli |> writenodes-t(): wn |> writeordinals-t(): wo |> writeroots-t(): wr |> writepathkinds-t(): wpk |> writepathslots-t(): wps |> writeindexexprs-t(): wie |> writerhsexprs-t(): wre |> writeblocks-t(): wb |> aburo/evaluator:evaluate(source: "seed-producer(value: 0, spare: 1)\ninput-lines()\n! line l |> consume-line(value: l)\n| done n |> finish-lines(value: n)", mode: 0, captext: "seed-producerinput-linesconsume-linefinish-linesbumpseed-host", capcount: 6, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "valuesparevaluevalue", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v11, receiptdenotations: v12, receiptoutcomes: v13, armoutcomes: v16, deliverycount: 3, deliverynodes: v6, deliveryeffects: v7, deliveryordinals: v8, deliverydenotations: v9, deliverytags: v10, armeffects: v15, receiptactivations: v14, staterootcount: 2, staterootnodes: srn, staterootkinds: srk, storecapacities: z32, staterootfieldcounts: srfc, staterootseedexprs: srse, exprcount: 4, expropers: xo, exprlefts: xl, exprrights: xr, exprleafkinds: xlk, exprleafstarts: xls, exprleafends: xle, exprleafroots: xlr, exprleafslots: xlt, exprleafindexexprs: xli, writecount: 2, writenodes: wn, writeordinals: wo, writeroots: wr, writepathkinds: wpk, writepathslots: wps, writeindexexprs: wie, writerhsexprs: wre, writeblocks: wb): e
|> if(e.mutationcount == 6 and e.mutationdenotations[0] == 0 and e.mutationdenotations[1] == 0 and e.mutationdenotations[2] == 1 and e.mutationdenotations[3] == 2 and e.mutationdenotations[4] == 3 and e.mutationdenotations[5] == 3 and e.mutationroots[0] == 0 and e.mutationroots[1] == 1 and e.mutationroots[2] == 0 and e.mutationroots[5] == 1 and e.mutationnodes[2] == 2 and e.mutationnodes[5] == 3 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-STATE-001 cross-generation-accumulation three-deliveries mutations1,2,3 terminal-reads-3 no-generation-column")
    | else |> std/io:print.ln("RED EVAL-STATE-001 cross-generation-accumulation-wrong")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> delnodes-t(): v6 |> deleffects-t(): v7 |> delordinals-t(): v8 |> deldenots-t(): v9 |> deltags-t(): v10 |> receiptnodes-t(): v11 |> receiptdenots-t(): v12 |> receiptoutcomes-t(): v13 |> receiptacts-t(): v14 |> armeffects-t(): v15 |> armoutcomes-t(): v16 |> zeros32-t(): z32 |> staterootnodes-t(): srn |> staterootkinds-t(): srk |> staterootfieldcounts-t(): srfc |> staterootseedexprs-t(): srse |> expropers-t(): xo |> exprlefts-t(): xl |> exprrights-t(): xr |> exprleafkinds-t(): xlk |> exprleafstarts-t(): xls |> exprleafends-t(): xle |> exprleafroots-t(): xlr |> exprleafslots-t(): xlt |> exprleafindexexprs-t(): xli |> writenodes-t(): wn |> writeordinals-t(): wo |> writeroots-t(): wr |> writepathkinds-t(): wpk |> writepathslots-t(): wps |> writeindexexprs-t(): wie |> writerhsexprs-t(): wre |> writeblocks-t(): wb |> aburo/evaluator:evaluate(source: "seed-producer(value: 0, spare: 1)\ninput-lines()\n! line l |> consume-line(value: l)\n| done n |> finish-lines(value: n)", mode: 0, captext: "seed-producerinput-linesconsume-linefinish-linesbumpseed-host", capcount: 6, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "valuesparevaluevalue", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v11, receiptdenotations: v12, receiptoutcomes: v13, armoutcomes: v16, deliverycount: 3, deliverynodes: v6, deliveryeffects: v7, deliveryordinals: v8, deliverydenotations: v9, deliverytags: v10, armeffects: v15, receiptactivations: v14, staterootcount: 2, staterootnodes: srn, staterootkinds: srk, storecapacities: z32, staterootfieldcounts: srfc, staterootseedexprs: srse, exprcount: 4, expropers: xo, exprlefts: xl, exprrights: xr, exprleafkinds: xlk, exprleafstarts: xls, exprleafends: xle, exprleafroots: xlr, exprleafslots: xlt, exprleafindexexprs: xli, writecount: 2, writenodes: wn, writeordinals: wo, writeroots: wr, writepathkinds: wpk, writepathslots: wps, writeindexexprs: wie, writerhsexprs: wre, writeblocks: wb): e
|> if(e.mutationcount == 6 and e.mutationactivations[0] == -1 and e.mutationactivations[1] == -1 and e.mutationactivations[2] == 0 and e.mutationactivations[3] == 1 and e.mutationactivations[4] == 2 and e.mutationactivations[5] == -1 and e.mutationblocks[0] == -1 and e.mutationblocks[5] == 1 and e.failurecount == 0)
    | then |> std/io:print.ln("PASS EVAL-STATE-002 seed-and-order-evidence seeds-activationless increment-keys0,1,2 terminal-key-1 failurecount0")
    | else |> std/io:print.ln("RED EVAL-STATE-002 seed-and-order-evidence-wrong")

// EVAL-STATE-003 — overflow is loud and atomic. The seed reads the exact
// 9223372036854775807 span of the source's first argument; one increment
// overflows i64. Exactly one failure row class 7 at the mutating instance,
// zero writes escape the block (the seed mutation is the only mutation row),
// and the host node's own dispatch is suppressed as work-after-failure.
// Static program: seed-producer node 0, bump node 1. Write w0 node 1 block 0
// ordinal 0 root 0 rhs expr 3 (count+1).
tor expropers-ovf-t { } -> [64]i64
expropers-ovf-t -> [64]i64{ -1, -1, -1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor writenodes-ovf-t { } -> [64]i64
writenodes-ovf-t -> [64]i64{ 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor zeros-rcount1-t { } -> [32]i64
zeros-rcount1-t -> [32]i64{ 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

// digit spans in "seed-producer(value: 9223372036854775807, spare: 1)\nbump()":
// '9...7'@21..40, '1'@50..51.
tor exprleafstarts-ovf-t { } -> [64]i64
exprleafstarts-ovf-t -> [64]i64{ 21, -1, 49, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprleafends-ovf-t { } -> [64]i64
exprleafends-ovf-t -> [64]i64{ 40, -1, 50, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> delnodes-t(): v6 |> deleffects-t(): v7 |> delordinals-t(): v8 |> deldenots-t(): v9 |> deltags-t(): v10 |> receiptnodes-t(): v11 |> receiptdenots-t(): v12 |> receiptoutcomes-t(): v13 |> receiptacts-t(): v14 |> armeffects-t(): v15 |> armoutcomes-t(): v16 |> zeros32-t(): z32 |> staterootnodes-t(): srn |> staterootkinds-t(): srk |> zeros-rcount1-t(): srfc |> staterootseedexprs-t(): srse |> expropers-ovf-t(): xo |> exprlefts-t(): xl |> exprrights-t(): xr |> exprleafkinds-t(): xlk |> exprleafstarts-ovf-t(): xls |> exprleafends-ovf-t(): xle |> exprleafroots-t(): xlr |> exprleafslots-t(): xlt |> exprleafindexexprs-t(): xli |> writenodes-ovf-t(): wn |> writeordinals-t(): wo |> writeroots-t(): wr |> writepathkinds-t(): wpk |> writepathslots-t(): wps |> writeindexexprs-t(): wie |> writerhsexprs-t(): wre |> writeblocks-t(): wb |> aburo/evaluator:evaluate(source: "seed-producer(value: 9223372036854775807, spare: 1)\nbump()", mode: 0, captext: "seed-producerinput-linesconsume-linefinish-linesbumpseed-host", capcount: 6, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "valuesparevaluevalue", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 0, receiptnodes: v11, receiptdenotations: v12, receiptoutcomes: v13, armoutcomes: v16, deliverycount: 0, deliverynodes: v6, deliveryeffects: v7, deliveryordinals: v8, deliverydenotations: v9, deliverytags: v10, armeffects: v15, receiptactivations: v14, staterootcount: 1, staterootnodes: srn, staterootkinds: srk, storecapacities: z32, staterootfieldcounts: srfc, staterootseedexprs: srse, exprcount: 4, expropers: xo, exprlefts: xl, exprrights: xr, exprleafkinds: xlk, exprleafstarts: xls, exprleafends: xle, exprleafroots: xlr, exprleafslots: xlt, exprleafindexexprs: xli, writecount: 1, writenodes: wn, writeordinals: wo, writeroots: wr, writepathkinds: wpk, writepathslots: wps, writeindexexprs: wie, writerhsexprs: wre, writeblocks: wb): e
|> if(e.failurecount == 1 and e.failurenodes[0] == 1 and e.failureclasses[0] == 7 and e.mutationcount == 1 and e.mutationdenotations[0] == 9223372036854775807 and e.dispatchcount == 1 and e.dispatchnodes[0] == 0)
    | then |> std/io:print.ln("PASS EVAL-STATE-003 overflow-loud class7 zero-writes-from-block dispatch-suppressed seed-only-mutation")
    | else |> std/io:print.ln("RED EVAL-STATE-003 overflow-loudness-wrong")

// EVAL-STATE-004 — division by zero is its own class 8, distinct from
// overflow: rhs expr 3 is div(capture-read, literal 0) over a seeded small
// count. Same shape otherwise.
tor expropers-div-t { } -> [64]i64
expropers-div-t -> [64]i64{ -1, -1, -1, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

// digit spans in "seed-producer(value: 4, spare: 0)\nbump()": '4'@21..22,
// '0'@31..32. Expr 2 is the divisor literal leaf 0@31..32.
tor exprleafstarts-div-t { } -> [64]i64
exprleafstarts-div-t -> [64]i64{ 21, -1, 31, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor exprleafends-div-t { } -> [64]i64
exprleafends-div-t -> [64]i64{ 22, -1, 32, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> delnodes-t(): v6 |> deleffects-t(): v7 |> delordinals-t(): v8 |> deldenots-t(): v9 |> deltags-t(): v10 |> receiptnodes-t(): v11 |> receiptdenots-t(): v12 |> receiptoutcomes-t(): v13 |> receiptacts-t(): v14 |> armeffects-t(): v15 |> armoutcomes-t(): v16 |> zeros32-t(): z32 |> staterootnodes-t(): srn |> staterootkinds-t(): srk |> zeros-rcount1-t(): srfc |> staterootseedexprs-t(): srse |> expropers-div-t(): xo |> exprlefts-t(): xl |> exprrights-t(): xr |> exprleafkinds-t(): xlk |> exprleafstarts-div-t(): xls |> exprleafends-div-t(): xle |> exprleafroots-t(): xlr |> exprleafslots-t(): xlt |> exprleafindexexprs-t(): xli |> writenodes-ovf-t(): wn |> writeordinals-t(): wo |> writeroots-t(): wr |> writepathkinds-t(): wpk |> writepathslots-t(): wps |> writeindexexprs-t(): wie |> writerhsexprs-t(): wre |> writeblocks-t(): wb |> aburo/evaluator:evaluate(source: "seed-producer(value: 4, spare: 0)\nbump()", mode: 0, captext: "seed-producerinput-linesconsume-linefinish-linesbumpseed-host", capcount: 6, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "valuesparevaluevalue", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 0, receiptnodes: v11, receiptdenotations: v12, receiptoutcomes: v13, armoutcomes: v16, deliverycount: 0, deliverynodes: v6, deliveryeffects: v7, deliveryordinals: v8, deliverydenotations: v9, deliverytags: v10, armeffects: v15, receiptactivations: v14, staterootcount: 1, staterootnodes: srn, staterootkinds: srk, storecapacities: z32, staterootfieldcounts: srfc, staterootseedexprs: srse, exprcount: 4, expropers: xo, exprlefts: xl, exprrights: xr, exprleafkinds: xlk, exprleafstarts: xls, exprleafends: xle, exprleafroots: xlr, exprleafslots: xlt, exprleafindexexprs: xli, writecount: 1, writenodes: wn, writeordinals: wo, writeroots: wr, writepathkinds: wpk, writepathslots: wps, writeindexexprs: wie, writerhsexprs: wre, writeblocks: wb): e
|> if(e.failurecount == 1 and e.failurenodes[0] == 1 and e.failureclasses[0] == 8 and e.mutationcount == 1 and e.mutationdenotations[0] == 4)
    | then |> std/io:print.ln("PASS EVAL-STATE-004 division-by-zero class8 distinct-from-overflow")
    | else |> std/io:print.ln("RED EVAL-STATE-004 division-by-zero-wrong")

// EVAL-STATE-005 — unseeded read refusal. The capture root is introduced at
// node 3, which sits in the NONMATCHING noise arm and never evaluates; the
// matching line arm's write block reads it. Class 11, keyed to generation 0,
// never a zero/default synthesis. Program:
//   input-lines()                                    node 0
//   ! line l |> consume-line(value: l)               node 1
//   ! noise x |> seed-host()                         node 2 noise arm — wait:
// the noise body is node 2 and the terminal finish-lines node 3; the root
// introduction therefore names node 2, which never scans because effect 43
// is never delivered.
tor staterootnodes-unseeded-t { } -> [32]i64
staterootnodes-unseeded-t -> [32]i64{ 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor armeffects-unseeded-t { } -> [32]i64
armeffects-unseeded-t -> [32]i64{ 42, 43, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor armoutcomes-unseeded-t { } -> [32]i64
armoutcomes-unseeded-t -> [32]i64{ -1, -1, 90, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor writenodes-unseeded-t { } -> [64]i64
writenodes-unseeded-t -> [64]i64{ 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor delnodes-one-t { } -> [32]i64
delnodes-one-t -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor receiptnodes-unseeded-t { } -> [64]i64
receiptnodes-unseeded-t -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> delnodes-one-t(): v6 |> deleffects-t(): v7 |> delordinals-t(): v8 |> deldenots-t(): v9 |> deltags-t(): v10 |> receiptnodes-unseeded-t(): v11 |> receiptdenots-t(): v12 |> receiptoutcomes-t(): v13 |> receiptacts-t(): v14 |> armeffects-unseeded-t(): v15 |> armoutcomes-unseeded-t(): v16 |> zeros32-t(): z32 |> staterootnodes-unseeded-t(): srn |> staterootkinds-t(): srk |> zeros-rcount1-t(): srfc |> staterootseedexprs-t(): srse |> expropers-t(): xo |> exprlefts-t(): xl |> exprrights-t(): xr |> exprleafkinds-t(): xlk |> exprleafstarts-t(): xls |> exprleafends-t(): xle |> exprleafroots-t(): xlr |> exprleafslots-t(): xlt |> exprleafindexexprs-t(): xli |> writenodes-unseeded-t(): wn |> writeordinals-t(): wo |> writeroots-t(): wr |> writepathkinds-t(): wpk |> writepathslots-t(): wps |> writeindexexprs-t(): wie |> writerhsexprs-t(): wre |> writeblocks-t(): wb |> aburo/evaluator:evaluate(source: "input-lines()\n! line l |> consume-line(value: l)\n! noise x |> seed-host()\n| done n |> finish-lines(value: n)", mode: 0, captext: "seed-producerinput-linesconsume-linefinish-linesbumpseed-host", capcount: 6, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "valuesparevaluevalue", fieldnamestarts: v4, fieldnameends: v5, receiptcount: 1, receiptnodes: v11, receiptdenotations: v12, receiptoutcomes: v13, armoutcomes: v16, deliverycount: 1, deliverynodes: v6, deliveryeffects: v7, deliveryordinals: v8, deliverydenotations: v9, deliverytags: v10, armeffects: v15, receiptactivations: v14, staterootcount: 1, staterootnodes: srn, staterootkinds: srk, storecapacities: z32, staterootfieldcounts: srfc, staterootseedexprs: srse, exprcount: 4, expropers: xo, exprlefts: xl, exprrights: xr, exprleafkinds: xlk, exprleafstarts: xls, exprleafends: xle, exprleafroots: xlr, exprleafslots: xlt, exprleafindexexprs: xli, writecount: 1, writenodes: wn, writeordinals: wo, writeroots: wr, writepathkinds: wpk, writepathslots: wps, writeindexexprs: wie, writerhsexprs: wre, writeblocks: wb): e
|> if(e.failurecount == 1 and e.failurenodes[0] == 1 and e.failureclasses[0] == 11 and e.failureactivations[0] == 0 and e.mutationcount == 0)
    | then |> std/io:print.ln("PASS EVAL-STATE-005 unseeded-read-refusal class11 generation-keyed never-zero")
    | else |> std/io:print.ln("RED EVAL-STATE-005 unseeded-read-refusal-wrong")
