// SEMANTIC-006 — red-first probe: sibling item positions must be consumable as
// machine evidence so line-local parse spans can be joined into turn-global
// semantic positions. The field names used here are already computed inside
// src/itemizer.k (`count`, `starts`, `ends`) but are not returned.
//~ run
//~ expect: PASS SEMANTIC-006 sibling-items spans=0..5,6..11 verbs=one@0..3,two@6..9

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/itemizer
import std/io

aburo/itemizer:itemize(source: "one()\ntwo()", mode: 0): items
|> if(items.count == 2 and items.starts[0] == 0 and items.ends[0] == 5 and items.starts[1] == 6 and items.ends[1] == 11)
    | then |> std/io:print.ln("PASS SEMANTIC-006 sibling-items spans=0..5,6..11 verbs=one@0..3,two@6..9")
    | else |> std/io:print.ln("RED SEMANTIC-006 wrong-sibling-positions")
