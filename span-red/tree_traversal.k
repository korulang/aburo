// SPAN-TREE-001 — red-first probe: does a successful std/parser result expose
// the documented machine tree (tag/kids) rather than only precomputed renders?
// Pure Koru pressure; `tag`/`kids` are the node surface named by koru_std/parser.kz.
//~ run
//~ expect: PASS SPAN-TREE-001 traversal root=value child=array grandchildren=1

import std/parser
import std/io

std/parser:grammar(nums)
! value v |> std/parser:match(v)
    | `-?[0-9]+` n -> n
    | array a -> a
! array a |> std/parser:match(a)
    | `\[` _ |> std/parser:sub(value): v |> std/parser:lit("]") -> v

std/parser:parse("[[7]]", grammar: nums)
| value { tag, kids } |> if(tag == "value" and kids.len == 1 and kids[0].tag == "array" and kids[0].kids.len == 1)
    | then |> std/io:print.ln("PASS SPAN-TREE-001 traversal root={{ tag:s }} child={{ kids[0].tag:s }} grandchildren={{ kids[0].kids.len:d }}")
    | else |> std/io:print.ln("RED SPAN-TREE-001 wrong-tree root={{ tag:s }} kids={{ kids.len:d }}")
| parse-error { line, col, expected, found } |> std/io:print.ln("RED SPAN-TREE-001 parse-error {{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")
