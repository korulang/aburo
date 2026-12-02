// PRINT-INT-OUTPUT — lane L01: generic host output capability through the
// real driver. The oracle drives the Aburo source `print-int(value: 42)`
// through the complete-mode driver loop exactly once; the registered host
// capability is a `.kz` world fixture whose zig proc writes exactly the
// decimal digits and a newline to fd 1, unbuffered, once per invocation,
// and echoes the value as its plain-int receipt. This is generic output
// plumbing, not puzzle logic: no file input, no text transport, no
// capture/store, no AoC frequency or selection logic.
//
// Evidence shape (first outward-effect oracle; no prior membrane oracle
// observes host-visible effects):
//
//   1. Host visibility is pinned by the regression harness itself: it
//      captures the produced program's stdout+stderr and substring-scores
//      `//~ expect:` pins. `expect: 42` below is host-output evidence — the
//      decimal line exists in the externally observable output stream, not
//      in any in-band record. No PASS/RED line of this oracle contains the
//      substring "42", so the pin cannot be satisfied by oracle noise.
//   2. Exactly-once is pinned structurally and in-band: the program runs
//      the driver exactly once (a second run would emit a second decimal
//      line, which is why this oracle does not repeat the probe chain the
//      way receipt-only oracles may), the driver reports invocationcount
//      exactly 1, and the fixture performs exactly one unbuffered write
//      per invocation — so exactly one decimal line is host-visible.
//   3. Roundtrip is pinned in-band: the echo receipt carries the same value
//      back through membrane transport (receiptplainints[0]).
//   4. Ordering is observable by construction: both the fixture write and
//      the oracle PASS line are unbuffered writes to fd 1 from one
//      single-threaded program; the fixture write happens inside
//      driver:run, the PASS line after it returns, so the decimal line
//      physically precedes the PASS line in the stream. The harness scores
//      presence, not order; the ordering claim is the structural one stated
//      here and is directly inspectable in the raw output.
//
// Red-first: the oracle is authored before the `print-int` host capability
// exists; the measured red is the missing module/capability itself.
//~ run
//~ expect: 42
//~ expect: PASS PINT-001 host-decimal-output completion-single-invocation-echo-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    hostcap: {{ ENTRY }}
}

import aburo/driver
import hostcap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "print-int-probe") {
    hostcap.print_int:print-int -> print-int
}

tor capnamestarts-t { } -> [8]i64
capnamestarts-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor capnameends-t { } -> [8]i64
capnameends-t -> [8]i64{ 9, 0, 0, 0, 0, 0, 0, 0 }

tor capfieldbase-t { } -> [8]i64
capfieldbase-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor capfieldcounts-t { } -> [8]i64
capfieldcounts-t -> [8]i64{ 1, 0, 0, 0, 0, 0, 0, 0 }

tor fieldnamestarts-t { } -> [8]i64
fieldnamestarts-t -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor fieldnameends-t { } -> [8]i64
fieldnameends-t -> [8]i64{ 5, 0, 0, 0, 0, 0, 0, 0 }

// One driver run only: print-int writes one host-visible decimal line per
// invocation, so repeating the probe would itself multiply the effect under
// measurement. Every in-band pin rides this single composite.
capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> aburo/driver:run(source: "print-int(value: 42)", scope: "print-int-probe", captext: "print-int", capcount: 1, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "value", fieldnamestarts: v4, fieldnameends: v5): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.invocationcount == 1 and r.receiptplainints[0] == 42 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS PINT-001 host-decimal-output completion-single-invocation-echo-no-failure")
    | else |> std/io:print.ln("RED PINT-001 driver-completion-invocation-echo-or-failure-evidence-wrong")
