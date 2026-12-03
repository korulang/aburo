// Payload-binding arithmetic oracle — red-first seam pin for streamed capture
// writes. The host fixture owns only transport: one plain-int line delivery
// 13, then done 900. Every arithmetic step below is Aburo source text over
// the activation payload binding `l`; print-int owns only host-visible
// decimal output. This is the bit-extraction gate shape: delivered values
// must be legible inside capture-write RHS expressions without rerouting the
// program through insertion rows or constants.
//
// Expected host-visible stdout contains the five arithmetic results in
// terminal print order: 3, 17, 9, 52, 1.
//~ run
//~ expect: 3
//~ expect: 17
//~ expect: 9
//~ expect: 52
//~ expect: 1
//~ expect: PASS PAYLOAD-ARITH-001 streamed-payload-binding-arithmetic all-five-operators complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    effectfixture: {{ ENTRY }}/../effect-fixtures
    hostcap: {{ ENTRY }}
}

import aburo/driver
import effectfixture/input_lines_13
import hostcap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "payload-binding-arithmetic") {
    effectfixture.input_lines_13:input-lines -> input-lines
    hostcap.print_int:print-int -> print-int
}

aburo/driver:run(source: "capture(acc) {\n    divv: 0\n    addv: 0\n    subv: 0\n    mulv: 0\n    remv: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.divv: l / 4\n    acc.addv: l + 4\n    acc.subv: l - 4\n    acc.mulv: l * 4\n    acc.remv: l % 4\n}\n| done n |> print-int(value: acc.divv): x1 |> print-int(value: acc.addv): x2 |> print-int(value: acc.subv): x3 |> print-int(value: acc.mulv): x4 |> print-int(value: acc.remv)\n", scope: "payload-binding-arithmetic"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0 and r.invocationcount == 6 and r.receiptplainints[0] == 900 and r.receiptplainints[1] == 3 and r.receiptplainints[2] == 17 and r.receiptplainints[3] == 9 and r.receiptplainints[4] == 52 and r.receiptplainints[5] == 1)
    | then |> std/io:print.ln("PASS PAYLOAD-ARITH-001 streamed-payload-binding-arithmetic all-five-operators complete-no-failure")
    | else |> std/io:print.ln("RED PAYLOAD-ARITH-001 streamed-payload-binding-arithmetic evidence-wrong complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} inv={{ r.invocationcount:d }} r0={{ r.receiptplainints[0]:d }} r1={{ r.receiptplainints[1]:d }} r2={{ r.receiptplainints[2]:d }} r3={{ r.receiptplainints[3]:d }} r4={{ r.receiptplainints[4]:d }} r5={{ r.receiptplainints[5]:d }}")
