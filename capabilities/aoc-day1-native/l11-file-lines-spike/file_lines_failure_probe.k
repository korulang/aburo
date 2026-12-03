// L11 failure-shape probe. One compiled binary classifies the four runtime
// input shapes exercised by the spike harness: missing file, malformed first
// line, malformed line after one valid delivery, and empty file. The input
// file is intentionally runtime data; rewriting it does not recompile the
// producer. This probe pins loud protocol outcomes, not puzzle behavior.
//~ run
//~ expect: PASS L11F-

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

std/runtime:register(scope: "l11-file-lines-failure-probe") {
    linefixture.file_lines:file-lines -> file-lines
    consume-line
    count-line
    finish-lines
    fail-lines
}

tor run-probe { } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
run-probe = aburo/driver:run(source: "file-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)\n| failed f |> fail-lines(value: f)", scope: "l11-file-lines-failure-probe"): r -> r

run-probe(): r
|> if(r.complete == 1 and r.invocationcount == 2 and r.receiptnodes[1] == 4 and r.receiptplainints[1] == 1 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L11F-001 missing-file failed-open-class1 no-deliveries")
    | else |> if(r.complete == 1 and r.invocationcount == 2 and r.receiptnodes[1] == 4 and r.receiptplainints[1] == 3 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
        | then |> std/io:print.ln("PASS L11F-002 malformed-first-line failed-malformed-class3 no-deliveries")
        | else |> if(r.complete == 1 and r.invocationcount == 4 and r.receiptnodes[3] == 4 and r.receiptplainints[1] == 101 and r.receiptplainints[2] == 101 and r.receiptplainints[3] == 3 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
            | then |> std/io:print.ln("PASS L11F-003 malformed-after-valid failed-malformed-class3 partial-first-line-delivered")
            | else |> if(r.complete == 1 and r.invocationcount == 2 and r.receiptnodes[1] == 3 and r.receiptplainints[1] == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
                | then |> std/io:print.ln("PASS L11F-004 empty-file done-count0 no-deliveries")
                | else |> std/io:print.ln("RED L11F-000 input-shape-not-classified")
