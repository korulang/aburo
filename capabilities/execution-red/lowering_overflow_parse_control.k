// LOWERING-OVERFLOW-PARSE-CONTROL — seam-attribution control for the
// lowering overflow oracle. It proves the parse seam already exposes the
// overflow facts the lowering execution-input schema must carry. If this
// control goes red, reclassify the overflow oracle upstream before touching
// lowering. If this control is green while the oracle cannot compile because
// `nodeoverflow`/`argoverflow` are absent, the red is missing lowering schema.
//
// The typed-overflow rows use the same resolution-clean probe shape as the
// oracle: one bare producer introduces `x`, then one-argument consumers
// reference it downstream. This probe is historical resolution-clean evidence
// from before the multi-argument surface landed: at that time one consumer
// could carry only one typed argument, so the argument-overflow probe has 66
// invocation rows and invocationoverflow=2, not a false claim of isolated
// argument overflow. parse-api-red/multi_argument_surface_control.k records
// that transition; the newer single-invocation isolation is parse evidence,
// while this control's lowering seam expectations remain unchanged.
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
aburo/parse_api:parse(source: "v(): x |> v(): x1 |> v(): x2 |> v(): x3 |> v(): x4 |> v(): x5 |> v(): x6 |> v(): x7 |> v(): x8 |> v(): x9 |> v(): x10 |> v(): x11 |> v(): x12 |> v(): x13 |> v(): x14 |> v(): x15 |> v(): x16 |> v(): x17 |> v(): x18 |> v(): x19 |> v(): x20 |> v(): x21 |> v(): x22 |> v(): x23 |> v(): x24 |> v(): x25 |> v(): x26 |> v(): x27 |> v(): x28 |> v(): x29 |> v(): x30 |> v(): x31 |> v(): x32 |> v(): x33 |> v(): x34 |> v(): x35 |> v(): x36 |> v(): x37 |> v(): x38 |> v(): x39 |> v(): x40 |> v(): x41 |> v(): x42 |> v(): x43 |> v(): x44 |> v(): x45 |> v(): x46 |> v(): x47 |> v(): x48 |> v(): x49 |> v(): x50 |> v(): x51 |> v(): x52 |> v(): x53 |> v(): x54 |> v(): x55 |> v(): x56 |> v(): x57 |> v(): x58 |> v(): x59 |> v(): x60 |> v(): x61 |> v(): x62 |> v(): x63 |> v()", mode: 0): p
|> if(p.invocationcount == 65 and p.invocationoverflow == 1 and p.argumentcount == 0 and p.argumentoverflow == 0 and p.itemcount == 1 and p.itemoverflow == 0 and p.itemunboundchain[0] == 0)
    | then |> std/io:print.ln("PASS LOWERING-OVERFLOW-PARSE-CONTROL-001 invocation-overflow parse-invocationcount=65 invocationoverflow=1 argumentoverflow=0")
    | else |> std/io:print.ln("RED LOWERING-OVERFLOW-PARSE-CONTROL-001 invocation-overflow-evidence-missing")

// One bare producer plus sixty-five downstream one-argument consumers. Every
// reference is resolution-clean, while the fixed invocation table overflows
// twice and the fixed typed argument table overflows once.
aburo/parse_api:parse(source: "v(): x |> v(n: x): x1 |> v(n: x): x2 |> v(n: x): x3 |> v(n: x): x4 |> v(n: x): x5 |> v(n: x): x6 |> v(n: x): x7 |> v(n: x): x8 |> v(n: x): x9 |> v(n: x): x10 |> v(n: x): x11 |> v(n: x): x12 |> v(n: x): x13 |> v(n: x): x14 |> v(n: x): x15 |> v(n: x): x16 |> v(n: x): x17 |> v(n: x): x18 |> v(n: x): x19 |> v(n: x): x20 |> v(n: x): x21 |> v(n: x): x22 |> v(n: x): x23 |> v(n: x): x24 |> v(n: x): x25 |> v(n: x): x26 |> v(n: x): x27 |> v(n: x): x28 |> v(n: x): x29 |> v(n: x): x30 |> v(n: x): x31 |> v(n: x): x32 |> v(n: x): x33 |> v(n: x): x34 |> v(n: x): x35 |> v(n: x): x36 |> v(n: x): x37 |> v(n: x): x38 |> v(n: x): x39 |> v(n: x): x40 |> v(n: x): x41 |> v(n: x): x42 |> v(n: x): x43 |> v(n: x): x44 |> v(n: x): x45 |> v(n: x): x46 |> v(n: x): x47 |> v(n: x): x48 |> v(n: x): x49 |> v(n: x): x50 |> v(n: x): x51 |> v(n: x): x52 |> v(n: x): x53 |> v(n: x): x54 |> v(n: x): x55 |> v(n: x): x56 |> v(n: x): x57 |> v(n: x): x58 |> v(n: x): x59 |> v(n: x): x60 |> v(n: x): x61 |> v(n: x): x62 |> v(n: x): x63 |> v(n: x): x64 |> v(n: x)", mode: 0): p
|> if(p.invocationcount == 66 and p.invocationoverflow == 2 and p.argumentcount == 65 and p.argumentoverflow == 1 and p.itemcount == 1 and p.itemoverflow == 0 and p.itemunboundchain[0] == 0)
    | then |> std/io:print.ln("PASS LOWERING-OVERFLOW-PARSE-CONTROL-002 argument-overflow parse-invocationcount=66 invocationoverflow=2 argumentcount=65 argumentoverflow=1 resolution-clean")
    | else |> std/io:print.ln("RED LOWERING-OVERFLOW-PARSE-CONTROL-002 argument-overflow-evidence-missing")

// One producer plus sixty-three consumers exactly fills the invocation table
// and carries sixty-three typed argument rows: no overflow evidence at the
// representable node boundary. Exact argument capacity is not cleanly
// reachable without either multi-argument typed evidence or resolution
// contamination, as pinned in the oracle header.
aburo/parse_api:parse(source: "v(): x |> v(n: x): x1 |> v(n: x): x2 |> v(n: x): x3 |> v(n: x): x4 |> v(n: x): x5 |> v(n: x): x6 |> v(n: x): x7 |> v(n: x): x8 |> v(n: x): x9 |> v(n: x): x10 |> v(n: x): x11 |> v(n: x): x12 |> v(n: x): x13 |> v(n: x): x14 |> v(n: x): x15 |> v(n: x): x16 |> v(n: x): x17 |> v(n: x): x18 |> v(n: x): x19 |> v(n: x): x20 |> v(n: x): x21 |> v(n: x): x22 |> v(n: x): x23 |> v(n: x): x24 |> v(n: x): x25 |> v(n: x): x26 |> v(n: x): x27 |> v(n: x): x28 |> v(n: x): x29 |> v(n: x): x30 |> v(n: x): x31 |> v(n: x): x32 |> v(n: x): x33 |> v(n: x): x34 |> v(n: x): x35 |> v(n: x): x36 |> v(n: x): x37 |> v(n: x): x38 |> v(n: x): x39 |> v(n: x): x40 |> v(n: x): x41 |> v(n: x): x42 |> v(n: x): x43 |> v(n: x): x44 |> v(n: x): x45 |> v(n: x): x46 |> v(n: x): x47 |> v(n: x): x48 |> v(n: x): x49 |> v(n: x): x50 |> v(n: x): x51 |> v(n: x): x52 |> v(n: x): x53 |> v(n: x): x54 |> v(n: x): x55 |> v(n: x): x56 |> v(n: x): x57 |> v(n: x): x58 |> v(n: x): x59 |> v(n: x): x60 |> v(n: x): x61 |> v(n: x): x62 |> v(n: x)", mode: 0): p
|> if(p.invocationcount == 64 and p.invocationoverflow == 0 and p.argumentcount == 63 and p.argumentoverflow == 0 and p.itemcount == 1 and p.itemoverflow == 0 and p.itemunboundchain[0] == 0)
    | then |> std/io:print.ln("PASS LOWERING-OVERFLOW-PARSE-CONTROL-003 node-capacity parse-count=64 argumentcount=63 invocationoverflow=0 argumentoverflow=0")
    | else |> std/io:print.ln("RED LOWERING-OVERFLOW-PARSE-CONTROL-003 capacity-boundary-evidence-wrong")
