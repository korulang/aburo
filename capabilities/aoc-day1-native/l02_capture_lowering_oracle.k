// L02-CAPTURE-LOWERING — red-first oracle for capture seed/update/read
// lowering evidence, lanes L02+L03 of the native Day 1 order. Provisional
// spellings green-lit per SPELLING-PROPOSALS.md L02/L02 rules 1-5 and L03
// rules 1-6.
//
// Question pressured: does lowering carry capture seed, structured update,
// and capture-read expression structure as flat rows — capture root
// introduction with exact name span, seed writes with field spans and
// right-hand-side expression rows, atomic-update write rows with fully
// qualified target paths, block identity, written-order ordinals, and
// expression trees whose shape is the precedence ruling — without
// evaluating, without snapshotting, without minting state?
//
// This oracle is written against the L02/L03 lowering row surface documented
// in JOIN-POINTS-L02-L03.md in this directory. While that surface is absent
// the file cannot compile and the red class is compile-time absence
// (MISSING IMPLEMENTATION), the same class discipline as
// lowering_chain_oracle.k in execution-red. The expects must not be
// weakened to make the board green.
//
// Byte layout of the tracer program:
//   capture(acc) {\n      0..14    rootname acc@8..11
//   "    count: 0\n"     15..27   field count@19..24 seed-expr 0@26..27
//   }\n                  28..29
//   \n                   30
//   captured {\n         31..41
//   "    acc.count: acc.count + 1\n"  42..70
//                        target path acc.count@46..55
//                        rhs acc.count@57..66 plus@67 lit1@69..70
//   }\n                  71..72
//   \n                   73
//   print-int(value: acc.count)  74..101
//~ run
//~ expect: PASS CAPL-001 capture-root=1 name@8..11 seeds=1 seed-field@19..24 seed-expr-literal@26..27
//~ expect: PASS CAPL-002 write=1 block0-ordinal0 qualified-target@46..55 rhs-root-oper=1-add
//~ expect: PASS CAPL-003 rhs-tree-left-capture-read@57..66 right-literal@69..70 snapshot-shape-not-value
//~ expect: PASS CAPL-004 terminal-read-print-int invocation-carried capture-rows-do-not-schedule

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

aburo/lowering:lower(source: "capture(acc) {\n    count: 0\n}\n\ncaptured {\n    acc.count: acc.count + 1\n}\n\nprint-int(value: acc.count)", mode: 0): l
|> if(l.capcount == 1 and l.capnamestarts[@as(usize, 0)] == 8 and l.capnameends[@as(usize, 0)] == 11 and l.seedcount == 1 and l.seedcaptures[@as(usize, 0)] == 0 and l.seedordinals[@as(usize, 0)] == 0 and l.seedfieldstarts[@as(usize, 0)] == 19 and l.seedfieldends[@as(usize, 0)] == 24 and l.exprleafkinds[@as(usize, @intCast(l.seedexprs[@as(usize, 0)]))] == 2 and l.exprleafstarts[@as(usize, @intCast(l.seedexprs[@as(usize, 0)]))] == 26 and l.exprleafends[@as(usize, @intCast(l.seedexprs[@as(usize, 0)]))] == 27)
    | then |> std/io:print.ln("PASS CAPL-001 capture-root=1 name@8..11 seeds=1 seed-field@19..24 seed-expr-literal@26..27")
    | else |> std/io:print.ln("RED CAPL-001 capture-seed-evidence-wrong")

aburo/lowering:lower(source: "capture(acc) {\n    count: 0\n}\n\ncaptured {\n    acc.count: acc.count + 1\n}\n\nprint-int(value: acc.count)", mode: 0): l
|> if(l.writecount == 1 and l.writeblocks[@as(usize, 0)] == 0 and l.writeordinals[@as(usize, 0)] == 0 and l.writepathkinds[@as(usize, 0)] == 1 and l.writepathstarts[@as(usize, 0)] == 46 and l.writepathends[@as(usize, 0)] == 55 and l.writeroots[@as(usize, 0)] == 0 and l.expropers[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))] == 1)
    | then |> std/io:print.ln("PASS CAPL-002 write=1 block0-ordinal0 qualified-target@46..55 rhs-root-oper=1-add")
    | else |> std/io:print.ln("RED CAPL-002 write-row-evidence-wrong")

aburo/lowering:lower(source: "capture(acc) {\n    count: 0\n}\n\ncaptured {\n    acc.count: acc.count + 1\n}\n\nprint-int(value: acc.count)", mode: 0): l
|> if(l.exprlefts[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))] >= 0 and l.exprleafkinds[@as(usize, @intCast(l.exprlefts[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 3 and l.exprleafstarts[@as(usize, @intCast(l.exprlefts[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 57 and l.exprleafends[@as(usize, @intCast(l.exprlefts[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 66 and l.exprleafkinds[@as(usize, @intCast(l.exprrights[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 2 and l.exprleafstarts[@as(usize, @intCast(l.exprrights[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 69 and l.exprleafends[@as(usize, @intCast(l.exprrights[@as(usize, @intCast(l.writerhsexprs[@as(usize, 0)]))]))] == 70)
    | then |> std/io:print.ln("PASS CAPL-003 rhs-tree-left-capture-read@57..66 right-literal@69..70 snapshot-shape-not-value")
    | else |> std/io:print.ln("RED CAPL-003 rhs-expression-tree-shape-wrong")

aburo/lowering:lower(source: "capture(acc) {\n    count: 0\n}\n\ncaptured {\n    acc.count: acc.count + 1\n}\n\nprint-int(value: acc.count)", mode: 0): l
|> if(l.nodecount == 1 and l.nodeverbstarts[@as(usize, 0)] == 74 and l.nodeverbends[@as(usize, 0)] == 83 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS CAPL-004 terminal-read-print-int invocation-carried capture-rows-do-not-schedule")
    | else |> std/io:print.ln("RED CAPL-004 schedule-shape-wrong")
