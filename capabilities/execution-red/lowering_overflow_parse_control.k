// LOWERING-OVERFLOW-PARSE-CONTROL — seam-attribution control for the
// lowering overflow oracle. It proves the parse seam already exposes the
// overflow facts the lowering execution-input schema must carry. If this
// control goes red, reclassify the overflow oracle upstream before touching
// lowering. If this control is green while the oracle cannot compile because
// `nodeoverflow`/`argoverflow` are absent, the red is missing lowering schema.
//
// The typed-overflow rows use the same resolution-clean probe shape as the
// oracle: one bare producer introduces `x`, then one-argument consumers
// reference it downstream. Multi-argument consumer evidence is not available
// in the current strict grammar; parse-api-red/multi_argument_surface_control.k
// pins that boundary. Consequently the argument-overflow probe has 66
// invocation rows and invocationoverflow=2, not a false claim of isolated
// argument overflow.
//~ run
//~ expect: PASS LOWERING-OVERFLOW-PARSE-CONTROL-001 invocation-overflow parse-invocationcount=65 invocationoverflow=1 argumentoverflow=0
//~ expect: PASS LOWERING-OVERFLOW-PARSE-CONTROL-002 argument-overflow parse-invocationcount=66 invocationoverflow=2 argumentcount=65 argumentoverflow=1 resolution-clean
//~ expect: PASS LOWERING-OVERFLOW-PARSE-CONTROL-003 node-capacity parse-count=64 argumentcount=63 invocationoverflow=0 argumentoverflow=0

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/parse_api
import std/io

// Sixty-five legal bare invocations in one explicitly bound chain: one
// invocation row exceeds the fixed 64-row parse table, with no argument rows.
aburo/parse_api:parse(source: "v(): x |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v()", mode: 0): p
|> if(p.invocationcount == 65 and p.invocationoverflow == 1 and p.argumentcount == 0 and p.argumentoverflow == 0 and p.itemcount == 1 and p.itemoverflow == 0 and p.itemunboundchain[0] == 0)
    | then |> std/io:print.ln("PASS LOWERING-OVERFLOW-PARSE-CONTROL-001 invocation-overflow parse-invocationcount=65 invocationoverflow=1 argumentoverflow=0")
    | else |> std/io:print.ln("RED LOWERING-OVERFLOW-PARSE-CONTROL-001 invocation-overflow-evidence-missing")

// One bare producer plus sixty-five downstream one-argument consumers. Every
// reference is resolution-clean, while the fixed invocation table overflows
// twice and the fixed typed argument table overflows once.
aburo/parse_api:parse(source: "v(): x |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x)", mode: 0): p
|> if(p.invocationcount == 66 and p.invocationoverflow == 2 and p.argumentcount == 65 and p.argumentoverflow == 1 and p.itemcount == 1 and p.itemoverflow == 0 and p.itemunboundchain[0] == 0)
    | then |> std/io:print.ln("PASS LOWERING-OVERFLOW-PARSE-CONTROL-002 argument-overflow parse-invocationcount=66 invocationoverflow=2 argumentcount=65 argumentoverflow=1 resolution-clean")
    | else |> std/io:print.ln("RED LOWERING-OVERFLOW-PARSE-CONTROL-002 argument-overflow-evidence-missing")

// One producer plus sixty-three consumers exactly fills the invocation table
// and carries sixty-three typed argument rows: no overflow evidence at the
// representable node boundary. Exact argument capacity is not cleanly
// reachable without either multi-argument typed evidence or resolution
// contamination, as pinned in the oracle header.
aburo/parse_api:parse(source: "v(): x |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x)", mode: 0): p
|> if(p.invocationcount == 64 and p.invocationoverflow == 0 and p.argumentcount == 63 and p.argumentoverflow == 0 and p.itemcount == 1 and p.itemoverflow == 0 and p.itemunboundchain[0] == 0)
    | then |> std/io:print.ln("PASS LOWERING-OVERFLOW-PARSE-CONTROL-003 node-capacity parse-count=64 argumentcount=63 invocationoverflow=0 argumentoverflow=0")
    | else |> std/io:print.ln("RED LOWERING-OVERFLOW-PARSE-CONTROL-003 capacity-boundary-evidence-wrong")
