// L03-ARITHMETIC-TREE — red-first oracle for integer arithmetic expression
// tree shape in lowering rows, lane L03 per SPELLING-PROPOSALS.md rules
// 1-6 and INT-SPELL-001/002/004. Precedence and left-associativity are
// parse-owned tree shape: by the time lowering rows exist the tree IS the
// precedence ruling, so these assertions score row topology, never values.
//
// Program layout (capture seed positions):
//   capture(acc) {\n              0..14
//   "    plain: 0\n"             15..27
//   "    grouped: 0\n"           28..43
//   }\n                          44..45
//   \n                           46
//   captured {\n                 47..57
//   "    acc.plain: 2 + 3 * 4\n" 58..86  rhs@67..76 2@67 plus@68-69 3@71 star@72-73 4@75
//   "    acc.grouped: (2 + 3) * 4\n" 87..117 rhs@103..113
//   }\n
//
// Compile-time absence of the lowering row surface is the red class while
// the implementation is missing; expects must not be weakened.
//~ run
//~ expect: PASS INTT-001 precedence-mul-below-add root=add right-oper=3-mul
//~ expect: PASS INTT-002 parens-override root=mul left-oper=1-add
//~ expect: PASS INTT-003 left-associativity-chain root=sub left-oper=2-sub
//~ expect: PASS INTT-004 capture-read-leaf-kind3-in-rhs

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

aburo/lowering:lower(source: "capture(acc) {\n    plain: 0\n}\n\ncaptured {\n    acc.plain: 2 + 3 * 4\n}\n", mode: 0): l
|> if(l.expropers[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))] == 1 and l.expropers[@as(usize, @intCast(l.exprrights[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 3 and l.exprleafkinds[@as(usize, @intCast(l.exprlefts[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 2)
    | then |> std/io:print.ln("PASS INTT-001 precedence-mul-below-add root=add right-oper=3-mul")
    | else |> std/io:print.ln("RED INTT-001 precedence-tree-shape-wrong")

aburo/lowering:lower(source: "capture(acc) {\n    grouped: 0\n}\n\ncaptured {\n    acc.grouped: (2 + 3) * 4\n}\n", mode: 0): l
|> if(l.expropers[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))] == 3 and l.expropers[@as(usize, @intCast(l.exprlefts[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 1 and l.exprleafkinds[@as(usize, @intCast(l.exprrights[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 2)
    | then |> std/io:print.ln("PASS INTT-002 parens-override root=mul left-oper=1-add")
    | else |> std/io:print.ln("RED INTT-002 paren-tree-shape-wrong")

aburo/lowering:lower(source: "capture(acc) {\n    x: 0\n}\n\ncaptured {\n    acc.x: 10 - 4 - 3\n}\n", mode: 0): l
|> if(l.expropers[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))] == 2 and l.expropers[@as(usize, @intCast(l.exprlefts[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 2 and l.exprleafkinds[@as(usize, @intCast(l.exprrights[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 2)
    | then |> std/io:print.ln("PASS INTT-003 left-associativity-chain root=sub left-oper=2-sub")
    | else |> std/io:print.ln("RED INTT-003 associativity-shape-wrong")

aburo/lowering:lower(source: "capture(acc) {\n    count: 0\n}\n\ncaptured {\n    acc.count: acc.count + 1\n}\n", mode: 0): l
|> if(l.writecount == 1 and l.refusalcount == 0 and l.exprleafkinds[@as(usize, @intCast(l.exprlefts[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 3)
    | then |> std/io:print.ln("PASS INTT-004 capture-read-leaf-kind3-in-rhs")
    | else |> std/io:print.ln("RED INTT-004 capture-read-leaf-wrong")
