// L04-SWITCH-LOWERING — red-first oracle for comparison-plus-switch guard
// lowering evidence, lane L04 of the native Day 1 order. Provisional
// spellings green-lit per SPELLING-PROPOSALS.md L04 rules 1-5.
//
// Question pressured: does lowering carry switch guard structure as flat
// rows — exact guard-arm line span joined to its arm row, comparison
// operator identity (1 `==`, 2 `>`), operand expression tree roots whose
// shape is the precedence ruling, written-order evidence — plus the
// non-final-default composition refusal — without evaluating, without
// branch selection, without minting control state?
//
// Byte layout of the tracer program:
//   capture(scan) {\n        0..15
//   "    hit: 1\n"          16..27
//   "    marker: 0\n"       27..41
//   }\n                     41..43
//   \n                      43..44
//   switch()\n              44..53
//   "| [scan.hit == 1] |> captured {\n"  53..85  guard scan.hit@56..64 `1`@68..69
//   "    scan.marker: 7\n"  85..105   target scan.marker@89..101 rhs 7@103..104
//   }\n                     105..107
//   "| default |> captured {\n"        107..131
//   "    scan.marker: 9\n"  131..151  target scan.marker@135..147
//   }\n                     151..153
//
// Compile-time absence of the lowering row surface is the red class while
// the implementation is missing; expects must not be weakened.
//~ run
//~ expect: PASS SWL-001 guard=1 armline@53..84 cmpoper=1-eq left-capture-read@56..64 right-literal@68..69
//~ expect: PASS SWL-002 writes=2 blocks0+1 qualified-targets@89..100+134..145 item1
//~ expect: PASS SWL-003 nonfinal-default-refusal=1
//~ expect: PASS SWL-004 ordered-program-refusal=0 firsttrue-order-evidence-scan-ordered

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

aburo/lowering:lower(source: "capture(scan) {\n    hit: 1\n    marker: 0\n}\n\nswitch()\n| [scan.hit == 1] |> captured {\n    scan.marker: 7\n}\n| default |> captured {\n    scan.marker: 9\n}\n", mode: 0): l
|> if(l.guardcount == 1 and l.guardlinestarts[@as(usize, 0)] == 53 and l.guardlineends[@as(usize, 0)] == 84 and l.guardcmpopers[@as(usize, 0)] == 1 and l.exprleafkinds[@as(usize, @intCast(l.guardlefts[@as(usize, 0)]))] == 3 and l.exprleafstarts[@as(usize, @intCast(l.guardlefts[@as(usize, 0)]))] == 56 and l.exprleafends[@as(usize, @intCast(l.guardlefts[@as(usize, 0)]))] == 64 and l.exprleafkinds[@as(usize, @intCast(l.guardrights[@as(usize, 0)]))] == 2 and l.exprleafstarts[@as(usize, @intCast(l.guardrights[@as(usize, 0)]))] == 68 and l.exprleafends[@as(usize, @intCast(l.guardrights[@as(usize, 0)]))] == 69 and l.guardarms[@as(usize, 0)] >= 0)
    | then |> std/io:print.ln("PASS SWL-001 guard=1 armline@53..84 cmpoper=1-eq left-capture-read@56..64 right-literal@68..69")
    | else |> std/io:print.ln("RED SWL-001 guard-row-evidence-wrong")

aburo/lowering:lower(source: "capture(scan) {\n    hit: 1\n    marker: 0\n}\n\nswitch()\n| [scan.hit == 1] |> captured {\n    scan.marker: 7\n}\n| default |> captured {\n    scan.marker: 9\n}\n", mode: 0): l
|> if(l.writecount == 2 and l.writeblocks[@as(usize, 0)] == 0 and l.writeblocks[@as(usize, 1)] == 1 and l.writeordinals[@as(usize, 0)] == 0 and l.writeordinals[@as(usize, 1)] == 0 and l.writepathstarts[@as(usize, 0)] == 89 and l.writepathends[@as(usize, 0)] == 100 and l.writepathstarts[@as(usize, 1)] == 134 and l.writepathends[@as(usize, 1)] == 145 and l.writeitems[@as(usize, 0)] == 1 and l.writeitems[@as(usize, 1)] == 1)
    | then |> std/io:print.ln("PASS SWL-002 writes=2 blocks0+1 qualified-targets@89..100+134..145 item1")
    | else |> std/io:print.ln("RED SWL-002 arm-block-write-evidence-wrong")

aburo/lowering:lower(source: "capture(scan) {\n    hit: 1\n}\n\nswitch()\n| default |> captured {\n    scan.hit: 0\n}\n| [scan.hit == 1] |> captured {\n    scan.hit: 2\n}\n", mode: 0): l
|> if(l.refusalcount == 1)
    | then |> std/io:print.ln("PASS SWL-003 nonfinal-default-refusal=1")
    | else |> std/io:print.ln("RED SWL-003 nonfinal-default-refusal-wrong")

aburo/lowering:lower(source: "capture(scan) {\n    hit: 1\n    marker: 0\n}\n\nswitch()\n| [scan.hit == 1] |> captured {\n    scan.marker: 7\n}\n| default |> captured {\n    scan.marker: 9\n}\n", mode: 0): l
|> if(l.refusalcount == 0)
    | then |> std/io:print.ln("PASS SWL-004 ordered-program-refusal=0 firsttrue-order-evidence-scan-ordered")
    | else |> std/io:print.ln("RED SWL-004 ordered-program-refusal-wrong")
