// CHAIN-TERMINAL-ORACLE — minimal vertical for chained terminal composition
// inside an arm body. One driver run whose terminal outcome arm body chains
// two print-int invocations on one line:
//
//   trivial-produce()
//   | done n |> print-int(value: n): x |> print-int(value: 99)
//
// Measured in this lane 2026-12-04: the unbound shape (no `: x`) is refused
// before invocation and surfaces as driver class 23 — but not because of
// chain-step ownership. Parse evidence already owns both chain steps to the
// arm (invocationarms rows arm=0 for both), lowering edges the in-arm
// continuation correctly, and the evaluator schedules it. The refusal is the
// pinned unbound-chain composition doctrine: the first print-int's non-void
// result crosses the pipe, and a value crossing a pipe must have its
// disposition named explicitly (SPEC §3; LOWER-006). The class-23 surface is
// downstream noise: the composition-refused item yields an empty schedule,
// so contract derivation finds no armless producer row for the terminal arm.
// With the disposition named (`: x`), the identical composition runs green
// end-to-end unweakened — both lines appear in order.
//~ run
//~ expect: 7
//~ expect: 99
//~ expect: PASS CHAIN-TERMINAL chained-two-step-terminal-print complete no-eval-or-driver-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    hostcap: {{ ENTRY }}
}

import aburo/driver
import hostcap/print_int
import std/runtime
import std/io

pub tor trivial-produce { }
| done i64
| failed i64

trivial-produce => done 7

std/runtime:register(scope: "chain-terminal-oracle") {
    trivial-produce
    hostcap.print_int:print-int -> print-int
}

aburo/driver:run(source: "trivial-produce()\n| done n |> print-int(value: n): x |> print-int(value: 99)", scope: "chain-terminal-oracle"): r1
|> if(r1.complete == 1 and r1.parseverdict == 0 and r1.evalfailurecount == 0 and r1.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS CHAIN-TERMINAL chained-two-step-terminal-print complete no-eval-or-driver-failure")
    | else |> std/io:print.ln("RED CHAIN-TERMINAL driver-evidence complete={{ r1.complete:d }} parse={{ r1.parseverdict:d }} evalf={{ r1.evalfailurecount:d }} evalc0={{ r1.evalfailureclasses[0]:d }} evaln0={{ r1.evalfailurenodes[0]:d }} driverf={{ r1.driverfailurecount:d }} driverc0={{ r1.driverfailureclasses[0]:d }} inv={{ r1.invocationcount:d }}")
