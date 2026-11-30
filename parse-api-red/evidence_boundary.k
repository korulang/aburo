// PARSE-API-BOUNDARY — itemization spans and line-local parse-tree spans must
// meet at one explicit boundary. The public evaluator surface is source-global:
// the item owns bytes 0..42 across the newline, while the handler parse evidence
// from the second physical line is rebased to inspect@29..36, not left at its
// line-local 16..23. This probe is what catches a leaked per-line coordinate.
//~ run
//~ expect: PASS PARSE-API-BOUNDARY item=0..42 arm=13..42 handler=inspect@29..36 source-global

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

aburo/parse_api:parse(source: "fetch-user()\n| found user |> inspect(user)", mode: 0): p
|> if(p.itemcount == 1 and p.itemstarts[0] == 0 and p.itemends[0] == 42 and p.armcount == 1 and p.armitems[0] == 0 and p.armstarts[0] == 13 and p.armends[0] == 42 and p.bodystarts[0] == 25 and p.bodyends[0] == 42 and p.invocationcount == 2 and p.invocationarms[1] == 0 and p.verbstarts[1] == 29 and p.verbends[1] == 36 and p.argstarts[1] == 37 and p.argends[1] == 41 and p.callstarts[1] == 29 and p.callends[1] == 42)
    | then |> std/io:print.ln("PASS PARSE-API-BOUNDARY item=0..42 arm=13..42 handler=inspect@29..36 source-global")
    | else |> std/io:print.ln("RED PARSE-API-BOUNDARY line-local-or-item-coordinate-leak")
