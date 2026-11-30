// PARSE-API-C020 — complete-program mode must refuse an unfinished trailing
// composition boundary. verdict 2 is the existing itemizer code for
// refused-incomplete; the parse API must preserve that verdict rather than
// reducing it to prose.
//~ run
//~ expect: PASS PARSE-API-C020 complete-mode trailing-pipe verdict=refused-incomplete item-partial=1

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

aburo/parse_api:parse(source: "produce() |>", mode: 1): p
|> if(p.itemcount == 1 and p.itemstarts[0] == 0 and p.itemends[0] == 12 and p.itempartials[0] == 1 and p.verdict == 2 and p.invocationcount == 1 and p.verbstarts[0] == 0 and p.verbends[0] == 7 and p.argstarts[0] == -1 and p.argends[0] == -1)
    | then |> std/io:print.ln("PASS PARSE-API-C020 complete-mode trailing-pipe verdict=refused-incomplete item-partial=1")
    | else |> std/io:print.ln("RED PARSE-API-C020 wrong-complete-verdict")
