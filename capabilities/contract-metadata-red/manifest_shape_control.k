// CONTROL: the current scope-manifest JSON shape is parseable as a flat
// branch vocabulary. This control deliberately asks only for fields measured
// in the served contract today: branch name plus payload field name/type.
// It does not supply outcome ordinals, branch kind, resume shape, or effect
// identity; those absences are what the sibling red oracles pin.
//~ run
//~ expect: PASS CMCTRL-001 current flat branch vocabulary parses

std/compiler:paths {
    terminal_probe: ./terminal_probe
}

import terminal_probe
import std/runtime
import std/json
import std/io

std/runtime:scope-manifest(name: "contract-terminal-probe")
| ok manifest |> std/json:parse(input: manifest)
    | malformed _ |> std/io:print.ln("RED CMCTRL-001 current flat branch vocabulary malformed")
    | ok { events: []{ name: string, branches: []{ name: string, fields: []{ name: string, type: string } } } } |> std/io:print.ln("PASS CMCTRL-001 current flat branch vocabulary parses")
| not-found |> std/io:print.ln("RED CMCTRL-001 scope missing")
