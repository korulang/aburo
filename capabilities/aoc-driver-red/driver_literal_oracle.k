// AOC0-DRIVER-LITERAL — driver-integrated plain-integer literal evidence.
// The capabilities are reusable arithmetic witnesses, not AoC puzzle logic.
// This pins that evaluator-produced literal denotations survive the real
// driver loop and arrive at the membrane as ordered dense input rows.
//~ run
//~ expect: PASS driver literal single 778
//~ expect: PASS driver literal multi 12

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/driver
import std/runtime
import std/io

pub tor consume { value: i64 } -> i64
consume -> value + 1

pub tor combine { a: i64, b: i64 } -> i64
combine -> a * 10 + b

std/runtime:register(scope: "driver-literal-probe") {
    consume
    combine
}

aburo/driver:run(source: "consume(value: 777)", scope: "driver-literal-probe"): r
|> if(r.complete == 1 and r.invocationcount == 1 and r.receiptplainints[0] == 778)
    | then |> std/io:print.ln("PASS driver literal single 778")
    | else |> std/io:print.ln("RED driver literal single")

aburo/driver:run(source: "combine(a: 1, b: 2)", scope: "driver-literal-probe"): r
|> if(r.complete == 1 and r.invocationcount == 1 and r.receiptplainints[0] == 12)
    | then |> std/io:print.ln("PASS driver literal multi 12")
    | else |> std/io:print.ln("RED driver literal multi")
