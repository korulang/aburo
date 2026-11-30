// SEMANTIC-CONTROL — control for the upstream substrate, copied in shape from
// Koru regressions 641_032 and 641_033. A rule that keeps multiple parts must
// preserve child order and exact byte spans. This control does not use the
// Aburo line grammar; it separates upstream tree capability from Aburo grammar
// collapse in the semantic projection probes.
//~ run
//~ expect: PASS SEMANTIC-CONTROL child-order first=3@0..1 second=num@2..3

import std/parser
import std/io

std/parser:grammar(pairs)
! pair p |> std/parser:match(p)
    | `[0-9]+` a |> std/parser:lit(":") |> std/parser:sub(num): b
! num n |> std/parser:match(n)
    | `[0-9]+` d -> d

std/parser:parse("3:4", grammar: pairs)
| pair { render, kids } |> if(kids.len == 2 and kids[0].text == "3" and kids[0].start == 0 and kids[0].end == 1 and kids[1].tag == "num" and kids[1].text == "4" and kids[1].start == 2 and kids[1].end == 3)
    | then |> std/io:print.ln("PASS SEMANTIC-CONTROL child-order first=3@0..1 second=num@2..3")
    | else |> std/io:print.ln("RED SEMANTIC-CONTROL wrong-tree render={{ render:s }} kids={{ kids.len:d }}")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED SEMANTIC-CONTROL parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")
