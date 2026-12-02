// ORACLE: terminal outcome routing metadata must be contract-derived, not a
// hand-written parallel table. Every branch row must say whether it is
// terminal/effect and carry the capability-local terminal outcome ordinal used
// by invoke-ordinal receipts. `kind` and `outcome_ordinal` are the served
// manifest spellings. Do not weaken this to ordinal-by-array-position: effect
// branches are served in the same flattened array, so position is not terminal
// identity.
//~ run
//~ expect: PASS CMTERM-001 terminal outcome metadata contract-derived

std/compiler:paths {
    terminal_probe: ./terminal_probe
}

import terminal_probe
import std/runtime
import std/json
import std/io

std/runtime:scope-manifest(name: "contract-terminal-probe")
| ok manifest |> std/json:parse(input: manifest)
    | malformed _ |> std/io:print.ln("RED CMTERM-001 terminal outcome metadata absent")
    | ok { events: []{ name: string, branches: []{ name: string, kind: string, outcome_ordinal: i64 } } } |> std/io:print.ln("PASS CMTERM-001 terminal outcome metadata contract-derived")
| not-found |> std/io:print.ln("RED CMTERM-001 scope missing")
