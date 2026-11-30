// PARSE-API-C004 — `produce() |> consume(...)` crosses a chain boundary
// without a direct binding and is refused, but the refusal must not poison the
// surviving sibling `recovery()`. chainstates row 1 is 1 = unbound-chain
// crossing; itemunboundchain makes the item verdict machine-visible without
// conflating it with malformed structural syntax.
//~ run
//~ expect: PASS PARSE-API-C004 unbound-step=consume@13..20 refusal=item0 sibling=recovery@31..39 item1

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

aburo/parse_api:parse(source: "produce() |> consume(value: p)\nrecovery()", mode: 0): p
|> if(p.itemcount == 2 and p.itemstarts[0] == 0 and p.itemends[0] == 30 and p.itemunboundchain[0] == 1 and p.itemmalformed[0] == 0 and p.itemstarts[1] == 31 and p.itemends[1] == 41 and p.itemunboundchain[1] == 0 and p.itemmalformed[1] == 0 and p.invocationcount == 3 and p.invocationitems[0] == 0 and p.invocationsteps[0] == 0 and p.verbstarts[0] == 0 and p.verbends[0] == 7 and p.bindstarts[0] == -1 and p.invocationitems[1] == 0 and p.invocationsteps[1] == 1 and p.verbstarts[1] == 13 and p.verbends[1] == 20 and p.argstarts[1] == 21 and p.argends[1] == 29 and p.chainstates[1] == 1 and p.invocationitems[2] == 1 and p.invocationsteps[2] == 0 and p.verbstarts[2] == 31 and p.verbends[2] == 39 and p.argstarts[2] == -1 and p.argends[2] == -1 and p.chainstates[2] == 0)
    | then |> std/io:print.ln("PASS PARSE-API-C004 unbound-step=consume@13..20 refusal=item0 sibling=recovery@31..39 item1")
    | else |> std/io:print.ln("RED PARSE-API-C004 wrong-unbound-refusal-or-recovery")
