// L11 host-side spike oracle: a target-native `.kz` producer reads a real
// cwd-relative text file and emits three plain-int line deliveries through
// the registered dynamic-dispatch membrane surface. This pins generic line
// transport only; there is no frequency counting or puzzle logic here.
//~ run
//~ expect: PASS L11H-001 file-backed-three-line-ordered-generations keys-1,0,0,1,1,2,2,-1
//~ expect: PASS L11H-002 exact-file-payload-flow-101-202-303 done-count-3
//~ expect: PASS L11H-003 terminal-after-activations complete no-eval-or-driver-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../../src
    linefixture: {{ ENTRY }}
}

import aburo/driver
import linefixture/file_lines
import std/runtime
import std/io

pub tor consume-line { value: i64 } -> i64
consume-line -> value

pub tor count-line { value: i64 } -> i64
count-line -> value

pub tor finish-lines { value: i64 } -> i64
finish-lines -> value

pub tor fail-lines { value: i64 } -> i64
fail-lines -> value

std/runtime:register(scope: "l11-file-lines-spike") {
    linefixture.file_lines:file-lines -> file-lines
    consume-line
    count-line
    finish-lines
    fail-lines
}

tor run-probe { } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
run-probe = aburo/driver:run(source: "file-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)\n| failed f |> fail-lines(value: f)", scope: "l11-file-lines-spike"): r -> r

run-probe(): r
|> if(r.invocationcount == 8 and r.invocationnodes[0] == 0 and r.invocationnodes[1] == 1 and r.invocationnodes[2] == 2 and r.invocationnodes[3] == 1 and r.invocationnodes[4] == 2 and r.invocationnodes[5] == 1 and r.invocationnodes[6] == 2 and r.invocationnodes[7] == 3 and r.invocationactivations[0] == -1 and r.invocationactivations[1] == 0 and r.invocationactivations[2] == 0 and r.invocationactivations[3] == 1 and r.invocationactivations[4] == 1 and r.invocationactivations[5] == 2 and r.invocationactivations[6] == 2 and r.invocationactivations[7] == -1)
    | then |> std/io:print.ln("PASS L11H-001 file-backed-three-line-ordered-generations keys-1,0,0,1,1,2,2,-1")
    | else |> std/io:print.ln("RED L11H-001 file-backed-generation-order-wrong")

run-probe(): r
|> if(r.receiptplainints[0] == 3 and r.receiptplainints[1] == 101 and r.receiptplainints[2] == 101 and r.receiptplainints[3] == 202 and r.receiptplainints[4] == 202 and r.receiptplainints[5] == 303 and r.receiptplainints[6] == 303 and r.receiptplainints[7] == 3)
    | then |> std/io:print.ln("PASS L11H-002 exact-file-payload-flow-101-202-303 done-count-3")
    | else |> std/io:print.ln("RED L11H-002 file-payload-flow-or-done-count-wrong")

run-probe(): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.loweringnodecount == 5 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L11H-003 terminal-after-activations complete no-eval-or-driver-failure")
    | else |> std/io:print.ln("RED L11H-003 terminal-completion-or-failure-evidence-wrong")
