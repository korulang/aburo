// PARSE-API-MALFORMED — a malformed item must remain machine-visible while
// its surviving sibling is still parsed. `bad??` contributes item refusal
// evidence but no invented invocation row; `recovery()` is the sole invocation
// row and belongs to item 1.
//~ run
//~ expect: PASS PARSE-API-MALFORMED bad-item=0..5 malformed sibling=recovery@6..14 item1 sole-invocation

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

aburo/parse_api:parse(source: "bad??\nrecovery()", mode: 0): p
|> if(p.itemcount == 2 and p.itemstarts[0] == 0 and p.itemends[0] == 5 and p.itemmalformed[0] == 1 and p.itemstarts[1] == 6 and p.itemends[1] == 16 and p.itemmalformed[1] == 0 and p.invocationcount == 1 and p.invocationitems[0] == 1 and p.invocationsteps[0] == 0 and p.invocationarms[0] == -1 and p.verbstarts[0] == 6 and p.verbends[0] == 14 and p.argstarts[0] == -1 and p.argends[0] == -1 and p.callstarts[0] == 6 and p.callends[0] == 16)
    | then |> std/io:print.ln("PASS PARSE-API-MALFORMED bad-item=0..5 malformed sibling=recovery@6..14 item1 sole-invocation")
    | else |> std/io:print.ln("RED PARSE-API-MALFORMED wrong-isolation-evidence")
