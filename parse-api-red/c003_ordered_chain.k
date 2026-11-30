// PARSE-API-C003 — a two-step chain must preserve source order and explicit
// direct binding evidence. Stable rows plus invocationsteps are the evaluator
// input: row 0 is the producing step, row 1 is the consuming step, both owned
// by item 0. The oracle does not rely on recursive AST coordinates.
//~ run
//~ expect: PASS PARSE-API-C003 binding=p@11..12 chain=produce@0..7-step0,consume@16..23-step1

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

aburo/parse_api:parse(source: "produce(): p |> consume(value: p)", mode: 0): p
|> if(p.itemcount == 1 and p.invocationcount == 2 and p.invocationitems[0] == 0 and p.invocationitems[1] == 0 and p.invocationsteps[0] == 0 and p.invocationsteps[1] == 1 and p.invocationarms[0] == -1 and p.invocationarms[1] == -1 and p.verbstarts[0] == 0 and p.verbends[0] == 7 and p.verbstarts[1] == 16 and p.verbends[1] == 23 and p.argstarts[0] == -1 and p.argends[0] == -1 and p.argstarts[1] == 24 and p.argends[1] == 32 and p.callstarts[0] == 0 and p.callends[0] == 9 and p.callstarts[1] == 16 and p.callends[1] == 33 and p.bindstarts[0] == 11 and p.bindends[0] == 12 and p.bindstarts[1] == -1 and p.chainstates[0] == 0 and p.chainstates[1] == 0 and p.itemunboundchain[0] == 0)
    | then |> std/io:print.ln("PASS PARSE-API-C003 binding=p@11..12 chain=produce@0..7-step0,consume@16..23-step1")
    | else |> std/io:print.ln("RED PARSE-API-C003 wrong-ordered-chain-evidence")
