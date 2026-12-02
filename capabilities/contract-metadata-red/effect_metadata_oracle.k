// ORACLE: effect-arm routing metadata must be contract-derived, not a
// hand-written parallel table. The host-probe capability below is a real .kz
// host emission fixture: `ticks` emits `tick` and terminates `done`. Every
// branch row must carry its kind plus the contract-owned dense effect identity
// used by delivery rows. `kind` and `effect_ordinal` are the served manifest
// spellings; branch-array position is not effect identity.
//~ run
//~ expect: PASS CMEFF-001 effect identity metadata contract-derived

std/compiler:paths {
    effect_probe: ./effect_probe
}

import effect_probe
import std/runtime
import std/json
import std/io

std/runtime:scope-manifest(name: "contract-effect-probe")
| ok manifest |> std/json:parse(input: manifest)
    | malformed _ |> std/io:print.ln("RED CMEFF-001 effect identity metadata absent")
    | ok { events: []{ name: string, branches: []{ name: string, kind: string, effect_ordinal: i64 } } } |> std/io:print.ln("PASS CMEFF-001 effect identity metadata contract-derived")
| not-found |> std/io:print.ln("RED CMEFF-001 scope missing")
