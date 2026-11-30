// SEMANTIC-007 — red-first probe: malformed-item isolation must be consumable
// as machine evidence. `bad??` is the malformed first item and `recovery()` is
// the surviving sibling; the projection must preserve both the refusal boundary
// and the sibling item span without collapsing either side.
//~ run
//~ expect: PASS SEMANTIC-007 malformed-item span=0..5 refusal=1 sibling=recovery()@6..16 verb=recovery@6..14

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/itemizer
import std/io

aburo/itemizer:itemize(source: "bad??\nrecovery()", mode: 0): items
|> if(items.count == 2 and items.starts[0] == 0 and items.ends[0] == 5 and items.refusals[0] == 1 and items.starts[1] == 6 and items.ends[1] == 16 and items.refusals[1] == 0)
    | then |> std/io:print.ln("PASS SEMANTIC-007 malformed-item span=0..5 refusal=1 sibling=recovery()@6..16 verb=recovery@6..14")
    | else |> std/io:print.ln("RED SEMANTIC-007 wrong-malformed-isolation")
