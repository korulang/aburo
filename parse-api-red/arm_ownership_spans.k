// PARSE-API-ARMS — the canonical multi-line mixed protocol must expose arm
// ownership, kind, name, payload, and body spans. invocationarms is -1 for
// the root invocation and the stable arm row for handler invocations;
// invocationsteps are local to that owner. Numeric armkinds are 0 = outcome
// `|`, 1 = effect `!`; spans remain the exact source evidence. Flat argument
// spans are exposed without assuming an expression AST.
//~ run
//~ expect: PASS PARSE-API-ARMS item=0..57 effect=!@7..8-each@9..13-payload=row@14..17-body=17..29 outcome=|@30..31-done@32..36-payload=done@37..41-body=41..57

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

aburo/parse_api:parse(source: "rows()\n! each row |> use(row)\n| done done |> finish(done)", mode: 0): p
|> if(p.itemcount == 1 and p.itemstarts[0] == 0 and p.itemends[0] == 57 and p.armcount == 2 and p.armitems[0] == 0 and p.armitems[1] == 0 and p.armkinds[0] == 1 and p.armkinds[1] == 0 and p.armstarts[0] == 7 and p.armends[0] == 29 and p.kindstarts[0] == 7 and p.kindends[0] == 8 and p.namestarts[0] == 9 and p.nameends[0] == 13 and p.payloadstarts[0] == 14 and p.payloadends[0] == 17 and p.bodystarts[0] == 17 and p.bodyends[0] == 29 and p.armstarts[1] == 30 and p.armends[1] == 57 and p.kindstarts[1] == 30 and p.kindends[1] == 31 and p.namestarts[1] == 32 and p.nameends[1] == 36 and p.payloadstarts[1] == 37 and p.payloadends[1] == 41 and p.bodystarts[1] == 41 and p.bodyends[1] == 57 and p.invocationcount == 3 and p.invocationitems[0] == 0 and p.invocationarms[0] == -1 and p.verbstarts[0] == 0 and p.verbends[0] == 4 and p.argstarts[0] == -1 and p.argends[0] == -1 and p.invocationitems[1] == 0 and p.invocationarms[1] == 0 and p.invocationsteps[1] == 0 and p.verbstarts[1] == 21 and p.verbends[1] == 24 and p.argstarts[1] == 25 and p.argends[1] == 28 and p.invocationitems[2] == 0 and p.invocationarms[2] == 1 and p.invocationsteps[2] == 0 and p.verbstarts[2] == 45 and p.verbends[2] == 51 and p.argstarts[2] == 52 and p.argends[2] == 56)
    | then |> std/io:print.ln("PASS PARSE-API-ARMS item=0..57 effect=!@7..8-each@9..13-payload=row@14..17-body=17..29 outcome=|@30..31-done@32..36-payload=done@37..41-body=41..57")
    | else |> std/io:print.ln("RED PARSE-API-ARMS wrong-arm-ownership-or-spans")
