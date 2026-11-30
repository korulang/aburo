// SPAN-TREE-CONTROL — strict whole-input semantics control. This uses only the
// currently documented parse-error line/col surface and must remain green while
// span evidence is added upstream; spans are not permission to accept partials.
//~ run
//~ expect: PASS SPAN-TREE-CONTROL strict-refusal line=1 col=12
//~ expect: found=end of input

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
| chain _ |> std/io:print.ln("RED SPAN-TREE-CONTROL accepted-incomplete")
| parse-error { line, col, expected, found } |> if(line == 1 and col == 12 and found == "end of input")
    | then |> std/io:print.ln("PASS SPAN-TREE-CONTROL strict-refusal line={{ line:d }} col={{ col:d }} expected={{ expected:s }} found={{ found:s }}")
    | else |> std/io:print.ln("RED SPAN-TREE-CONTROL wrong-refusal line={{ line:d }} col={{ col:d }} expected={{ expected:s }} found={{ found:s }}")
