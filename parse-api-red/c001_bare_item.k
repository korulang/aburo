// PARSE-API-C001 — bare `produce()` must surface as one complete item with
// one invocation. Verb evidence is the exact source span 0..7; absent binding
// evidence is the explicit sentinel -1, not a zero span that could be confused
// with a real byte range. All parse-API spans are source-global byte spans.
//~ run
//~ expect: PASS PARSE-API-C001 item=0..9 complete invocation=produce@0..9 verb=produce@0..7 binding=absent

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

aburo/parse_api:parse(source: "produce()", mode: 0): p
|> if(p.itemcount == 1 and p.itemstarts[0] == 0 and p.itemends[0] == 9 and p.itempartials[0] == 0 and p.itemmalformed[0] == 0 and p.itemunboundchain[0] == 0 and p.verdict == 0 and p.invocationcount == 1 and p.invocationitems[0] == 0 and p.invocationsteps[0] == 0 and p.invocationarms[0] == -1 and p.callstarts[0] == 0 and p.callends[0] == 9 and p.verbstarts[0] == 0 and p.verbends[0] == 7 and p.argstarts[0] == -1 and p.argends[0] == -1 and p.bindstarts[0] == -1 and p.bindends[0] == -1 and p.chainstates[0] == 0)
    | then |> std/io:print.ln("PASS PARSE-API-C001 item=0..9 complete invocation=produce@0..9 verb=produce@0..7 binding=absent")
    | else |> std/io:print.ln("RED PARSE-API-C001 wrong-bare-item-evidence")
