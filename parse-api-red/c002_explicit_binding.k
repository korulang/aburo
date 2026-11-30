// PARSE-API-C002 — `produce(): p` must expose exact verb and direct-binding
// evidence independently. The binding span 11..12 names `p` in the constant
// source; no copied string is required by the oracle.
//~ run
//~ expect: PASS PARSE-API-C002 verb=produce@0..7 binding=p@11..12

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

aburo/parse_api:parse(source: "produce(): p", mode: 0): p
|> if(p.itemcount == 1 and p.itemstarts[0] == 0 and p.itemends[0] == 12 and p.invocationcount == 1 and p.invocationitems[0] == 0 and p.invocationsteps[0] == 0 and p.verbstarts[0] == 0 and p.verbends[0] == 7 and p.argstarts[0] == -1 and p.argends[0] == -1 and p.bindstarts[0] == 11 and p.bindends[0] == 12 and p.chainstates[0] == 0 and p.itemunboundchain[0] == 0 and p.verdict == 0)
    | then |> std/io:print.ln("PASS PARSE-API-C002 verb=produce@0..7 binding=p@11..12")
    | else |> std/io:print.ln("RED PARSE-API-C002 wrong-binding-evidence")
