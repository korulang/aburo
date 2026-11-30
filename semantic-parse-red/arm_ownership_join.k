// SEMANTIC-005 — red-first probe: itemizer-owned arm attachment must be
// consumable as machine evidence, not only printed as a count. The pressure
// field names armstarts/armends are the minimum ownership spans the itemizer
// must expose for the two leading arms it already attaches to item zero.
//~ run
//~ expect: PASS SEMANTIC-005 arm-ownership item=0 arms=13..42,43..74 kinds=outcome,outcome

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/itemizer
import std/io

aburo/itemizer:itemize(source: "fetch-user()\n| found user |> inspect(user)\n| missing _ |> report-missing()", mode: 0): items
|> if(items.count == 1 and items.armstarts[0] == 13 and items.armends[0] == 42 and items.armstarts[1] == 43 and items.armends[1] == 74)
    | then |> std/io:print.ln("PASS SEMANTIC-005 arm-ownership item=0 arms=13..42,43..74 kinds=outcome,outcome")
    | else |> std/io:print.ln("RED SEMANTIC-005 wrong-arm-ownership")
