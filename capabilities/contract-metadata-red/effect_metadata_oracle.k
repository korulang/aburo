// RED-FIRST ORACLE: effect-arm routing metadata must be contract-derived, not
// a hand-written parallel table. The host-probe capability below is a real
// .kz host emission fixture: `ticks` emits `tick` and terminates `done`. The
// minimum missing manifest facts are branch kind plus a contract-owned effect
// identity. `kind`/`effectIdentity` are oracle evidence names for those facts,
// not a final public spelling. Measured red occurs earlier than JSON parsing:
// registered effectful tors do not compile through the ordinal registry because
// the generated effect-capable handler requires the effect-handler type parameter
// while both registry dispatch planes call it with only the input. That compile
// failure is itself substrate evidence pinned by this case. If registration is
// fixed without manifest metadata, this oracle still stays red in JSON parsing.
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
    | ok { events: []{ name: string, branches: []{ name: string, kind: string, effectIdentity: i64 } } } |> std/io:print.ln("PASS CMEFF-001 effect identity metadata contract-derived")
| not-found |> std/io:print.ln("RED CMEFF-001 scope missing")
