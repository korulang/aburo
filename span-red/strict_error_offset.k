// SPAN-TREE-005 — red-first probe: strict whole-input refusal keeps its byte
// offset as machine evidence. `pos` is the upstream parser's own internal name
// for the furthest failure offset currently dropped when line/col are derived.
// Acceptance of the trailing pipe, or a missing/wrong pos, is red.
//~ run
//~ expect: PASS SPAN-TREE-005 strict-error-offset pos=11 line=1 col=12

import std/parser
import std/io

std/parser:grammar(strictchain)
! chain c |> std/parser:match(c)
    | invocation inv |> std/parser:sub(pipe): p |> std/parser:sub(chain): rest
    | invocation inv -> inv
! invocation v |> std/parser:match(v)
    | `[A-Za-z]+\(\)` x -> x
! pipe p |> std/parser:match(p)
    | `\|>` x -> x

std/parser:parse("produce()|>", grammar: strictchain)
| chain _ |> std/io:print.ln("RED SPAN-TREE-005 accepted-incomplete strict whole-input semantics weakened")
| parse-error { line, col, pos, expected, found } |> if(pos == 11 and line == 1 and col == 12 and found == "end of input")
    | then |> std/io:print.ln("PASS SPAN-TREE-005 strict-error-offset pos={{ pos:d }} line={{ line:d }} col={{ col:d }} expected={{ expected:s }} found={{ found:s }}")
    | else |> std/io:print.ln("RED SPAN-TREE-005 wrong-error-offset pos={{ pos:d }} line={{ line:d }} col={{ col:d }} expected={{ expected:s }} found={{ found:s }}")
