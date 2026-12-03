// L06-FOR-LOWERING — red-first oracle for bounded integer-range `for`
// lowering evidence, lane L06 of the native Day 1 order. Provisional
// spellings green-lit per SPELLING-PROPOSALS.md L06 rules 1-5.
//
// Question pressured: does lowering carry the bounded-for shape as flat
// rows — owning item, exact line span, both bound expression tree roots
// projected into the shared expression table — plus the arm-carried
// activation payload binding and the block-bodied-for composition refusal
// (C-018), without evaluating trip counts, without unrolling, without
// minting iteration state?
//
// Byte layout of the tracer program:
//   capture(acc) {\n         0..14
//   "    count: 0\n"        15..28
//   }\n                     28..30
//   \n                      30..31
//   for(0..3)\n             31..41   lo 0@35..36 hi 3@38..39
//   "! each i |> captured {\n"       41..64   payload i@48..49
//   "    acc.count: acc.count + i\n" 64..93   target@68..77 rhs-read@79..88 i@91..92
//   }\n                     93..95
//   "| done |> print-int(value: acc.count)\n"  95..133
//
// Compile-time absence of the lowering row surface is the red class while
// the implementation is missing; expects must not be weakened.
//~ run
//~ expect: PASS FORL-001 for=1 item1 line@31..40 lo-literal@35..36 hi-literal@38..39
//~ expect: PASS FORL-002 each-payload@48..49 rhs-binding-leaf-kind1@91..92 capture-read@79..88
//~ expect: PASS FORL-003 block-bodied-for-refusal=1-C-018
//~ expect: PASS FORL-004 ranged-program-refusal=0

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

aburo/lowering:lower(source: "capture(acc) {\n    count: 0\n}\n\nfor(0..3)\n! each i |> captured {\n    acc.count: acc.count + i\n}\n| done |> print-int(value: acc.count)\n", mode: 0): l
|> if(l.forcount == 1 and l.foritems[@as(usize, 0)] == 1 and l.forlinestarts[@as(usize, 0)] == 31 and l.forlineends[@as(usize, 0)] == 40 and l.exprleafkinds[@as(usize, @intCast(l.forloexprs[@as(usize, 0)]))] == 2 and l.exprleafstarts[@as(usize, @intCast(l.forloexprs[@as(usize, 0)]))] == 35 and l.exprleafends[@as(usize, @intCast(l.forloexprs[@as(usize, 0)]))] == 36 and l.exprleafkinds[@as(usize, @intCast(l.forhiexprs[@as(usize, 0)]))] == 2 and l.exprleafstarts[@as(usize, @intCast(l.forhiexprs[@as(usize, 0)]))] == 38 and l.exprleafends[@as(usize, @intCast(l.forhiexprs[@as(usize, 0)]))] == 39)
    | then |> std/io:print.ln("PASS FORL-001 for=1 item1 line@31..40 lo-literal@35..36 hi-literal@38..39")
    | else |> std/io:print.ln("RED FORL-001 for-row-evidence-wrong")

aburo/lowering:lower(source: "capture(acc) {\n    count: 0\n}\n\nfor(0..3)\n! each i |> captured {\n    acc.count: acc.count + i\n}\n| done |> print-int(value: acc.count)\n", mode: 0): l
|> if(l.armcount == 2 and l.payloadstarts[@as(usize, 0)] == 48 and l.payloadends[@as(usize, 0)] == 49 and l.writecount == 1 and l.writeitems[@as(usize, 0)] == 1 and l.writepathstarts[@as(usize, 0)] == 68 and l.writepathends[@as(usize, 0)] == 77 and l.exprleafkinds[@as(usize, @intCast(l.exprrights[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 1 and l.exprleafstarts[@as(usize, @intCast(l.exprrights[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 91 and l.exprleafends[@as(usize, @intCast(l.exprrights[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 92 and l.exprleafkinds[@as(usize, @intCast(l.exprlefts[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 3 and l.exprleafstarts[@as(usize, @intCast(l.exprlefts[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 79)
    | then |> std/io:print.ln("PASS FORL-002 each-payload@48..49 rhs-binding-leaf-kind1@91..92 capture-read@79..88")
    | else |> std/io:print.ln("RED FORL-002 activation-evidence-wrong")

aburo/lowering:lower(source: "capture(acc) {\n    count: 0\n}\n\nfor(0..3) {\n    acc.count: 1\n}\n", mode: 0): l
|> if(l.refusalcount == 1)
    | then |> std/io:print.ln("PASS FORL-003 block-bodied-for-refusal=1-C-018")
    | else |> std/io:print.ln("RED FORL-003 block-bodied-for-refusal-wrong")

aburo/lowering:lower(source: "capture(acc) {\n    count: 0\n}\n\nfor(0..3)\n! each i |> captured {\n    acc.count: acc.count + i\n}\n| done |> print-int(value: acc.count)\n", mode: 0): l
|> if(l.refusalcount == 0)
    | then |> std/io:print.ln("PASS FORL-004 ranged-program-refusal=0")
    | else |> std/io:print.ln("RED FORL-004 ranged-program-refusal-wrong")
