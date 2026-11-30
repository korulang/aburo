// Upstream std/parser red probe: lit("...") is documented as plain text.
// A Koru string escape decodes in the source language, so lit("\n") should
// consume one newline byte. Measured behavior instead expects the two bytes
// backslash+n; the conformance grammar uses a regex terminal for newline.
//~ run
//~ expect: PASS LIT-NEWLINE actual=accept expected=accept

import std/parser
import std/io

[with]std/parser:grammar(lines)
! program p |> match(p)
    | `a` a |> lit("\n") |> sub(tail): t
! tail t |> match(t)
    | `b` b -> b

std/parser:parse("a\nb", grammar: lines)
| program _ |> std/io:print.ln("PASS LIT-NEWLINE actual=accept expected=accept")
| parse-error { line, col, expected, found } |> std/io:print.ln("RED LIT-NEWLINE actual=refuse expected=accept at={{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")
