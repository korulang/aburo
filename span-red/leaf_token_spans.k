// SPAN-TREE-003 — red-first probe: terminal/leaf nodes carry token spans, not
// merely whole-rule text or the convenience innermost-leaf string projection.
//~ run
//~ expect: PASS SPAN-TREE-003 leaf-span token=7 span=1..2

import std/parser
import std/io

std/parser:grammar(nums)
! value v |> std/parser:match(v)
    | `-?[0-9]+` n -> n
    | array a -> a
! array a |> std/parser:match(a)
    | `\[` _ |> std/parser:sub(value): v |> std/parser:lit("]") -> v

std/parser:parse("[7]", grammar: nums)
| value { kids } |> if(kids.len == 1 and kids[0].kids.len == 1 and kids[0].kids[0].kids.len == 1 and kids[0].kids[0].kids[0].text == "7" and kids[0].kids[0].kids[0].start == 1 and kids[0].kids[0].kids[0].end == 2)
    | then |> std/io:print.ln("PASS SPAN-TREE-003 leaf-span token={{ kids[0].kids[0].kids[0].text:s }} span={{ kids[0].kids[0].kids[0].start:d }}..{{ kids[0].kids[0].kids[0].end:d }}")
    | else |> std/io:print.ln("RED SPAN-TREE-003 wrong-leaf-span root-kids={{ kids.len:d }}")
| parse-error { line, col, expected, found } |> std/io:print.ln("RED SPAN-TREE-003 parse-error {{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")
