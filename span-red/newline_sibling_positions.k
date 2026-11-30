// SPAN-TREE-004 — red-first probe: newline-separated sibling items retain
// per-item byte spans in the parse tree. Those spans are the minimum evidence
// needed for per-item diagnostics without re-scanning the source.
//~ run
//~ expect: PASS SPAN-TREE-004 sibling-spans root=0..11 first=0..5 newline=5..6 second=6..11

import std/parser
import std/io

std/parser:grammar(siblings)
! items s |> std/parser:match(s)
    | invocation first |> std/parser:sub(newline): n |> std/parser:sub(invocation): second
! invocation v |> std/parser:match(v)
    | `[A-Za-z]+\(\)` x -> x
! newline n |> std/parser:match(n)
    | `\n` x -> x

std/parser:parse("one()\ntwo()", grammar: siblings)
| items { start, end, kids } |> if(start == 0 and end == 11 and kids.len == 3 and kids[0].start == 0 and kids[0].end == 5 and kids[1].start == 5 and kids[1].end == 6 and kids[2].start == 6 and kids[2].end == 11)
    | then |> std/io:print.ln("PASS SPAN-TREE-004 sibling-spans root={{ start:d }}..{{ end:d }} first={{ kids[0].start:d }}..{{ kids[0].end:d }} newline={{ kids[1].start:d }}..{{ kids[1].end:d }} second={{ kids[2].start:d }}..{{ kids[2].end:d }}")
    | else |> std/io:print.ln("RED SPAN-TREE-004 wrong-sibling-spans root={{ start:d }}..{{ end:d }} kids={{ kids.len:d }}")
| parse-error { line, col, expected, found } |> std/io:print.ln("RED SPAN-TREE-004 parse-error {{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")
