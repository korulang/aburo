// PARSE-API-C021 — partial/session mode must admit the same unfinished
// trailing composition boundary as a partial composition boundary. verdict 1
// is the existing itemizer code for partial-composition-boundary.
//~ run
//~ expect: PASS PARSE-API-C021 partial-mode trailing-pipe verdict=partial item-partial=1

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

aburo/parse_api:parse(source: "produce() |>", mode: 0): p
|> if(p.itemcount == 1 and p.itemstarts[0] == 0 and p.itemends[0] == 12 and p.itempartials[0] == 1 and p.verdict == 1 and p.invocationcount == 1 and p.verbstarts[0] == 0 and p.verbends[0] == 7 and p.argstarts[0] == -1 and p.argends[0] == -1)
    | then |> std/io:print.ln("PASS PARSE-API-C021 partial-mode trailing-pipe verdict=partial item-partial=1")
    | else |> std/io:print.ln("RED PARSE-API-C021 wrong-partial-verdict")
