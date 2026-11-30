// SPAN-TREE-002 — red-first probe: nested successful parse nodes carry exact
// byte start/end offsets. `start`/`end` are the oracle's pressure names for the
// positions the generated parser already knows internally but does not expose.
//~ run
//~ expect: PASS SPAN-TREE-002 nested-spans root=0..5 array=0..5 inner-value=1..4

import std/parser
import std/io

std/parser:grammar(nums)
! value v |> std/parser:match(v)
    | `-?[0-9]+` n -> n
    | array a -> a
! array a |> std/parser:match(a)
    | `\[` _ |> std/parser:sub(value): v |> std/parser:lit("]") -> v

std/parser:parse("[[7]]", grammar: nums)
| value { start, end, kids } |> if(start == 0 and end == 5 and kids.len == 1 and kids[0].start == 0 and kids[0].end == 5 and kids[0].kids.len == 1 and kids[0].kids[0].start == 1 and kids[0].kids[0].end == 4)
    | then |> std/io:print.ln("PASS SPAN-TREE-002 nested-spans root={{ start:d }}..{{ end:d }} array={{ kids[0].start:d }}..{{ kids[0].end:d }} inner-value={{ kids[0].kids[0].start:d }}..{{ kids[0].kids[0].end:d }}")
    | else |> std/io:print.ln("RED SPAN-TREE-002 wrong-spans root={{ start:d }}..{{ end:d }} kids={{ kids.len:d }}")
| parse-error { line, col, expected, found } |> std/io:print.ln("RED SPAN-TREE-002 parse-error {{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")
