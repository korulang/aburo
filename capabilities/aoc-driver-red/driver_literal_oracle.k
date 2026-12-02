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


tor deliveryzero16-t { } -> [16]i64
deliveryzero16-t -> [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor armeffectsnone-t { } -> [32]i64
armeffectsnone-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor capnamestarts-t { } -> [8]i64
capnamestarts-t -> [8]i64{ 0, 7, 0, 0, 0, 0, 0, 0 }

tor capnameends-t { } -> [8]i64
capnameends-t -> [8]i64{ 7, 14, 0, 0, 0, 0, 0, 0 }

tor capfieldbase-t { } -> [8]i64
capfieldbase-t -> [8]i64{ 0, 1, 0, 0, 0, 0, 0, 0 }

tor capfieldcounts-t { } -> [8]i64
capfieldcounts-t -> [8]i64{ 1, 2, 0, 0, 0, 0, 0, 0 }

tor fieldnamestarts-t { } -> [8]i64
fieldnamestarts-t -> [8]i64{ 0, 5, 6, 0, 0, 0, 0, 0 }

tor fieldnameends-t { } -> [8]i64
fieldnameends-t -> [8]i64{ 5, 6, 7, 0, 0, 0, 0, 0 }

tor armoutcomes-none-t { } -> [32]i64
armoutcomes-none-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> armoutcomes-none-t(): ao |> deliveryzero16-t(): dz |> armeffectsnone-t(): ae |> aburo/driver:run(source: "consume(value: 777)", scope: "driver-literal-probe", captext: "consumecombine", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "valueab", fieldnamestarts: v4, fieldnameends: v5, armoutcomes: ao, deliverycount: 0, deliverynodes: dz, deliveryeffects: dz, deliveryordinals: dz, deliverydenotations: dz, deliverytags: dz, armeffects: ae): r
|> if(r.complete == 1 and r.invocationcount == 1 and r.receiptplainints[0] == 778)
    | then |> std/io:print.ln("PASS driver literal single 778")
    | else |> std/io:print.ln("RED driver literal single")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> armoutcomes-none-t(): ao |> deliveryzero16-t(): dz |> armeffectsnone-t(): ae |> aburo/driver:run(source: "combine(a: 1, b: 2)", scope: "driver-literal-probe", captext: "consumecombine", capcount: 2, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "valueab", fieldnamestarts: v4, fieldnameends: v5, armoutcomes: ao, deliverycount: 0, deliverynodes: dz, deliveryeffects: dz, deliveryordinals: dz, deliverydenotations: dz, deliverytags: dz, armeffects: ae): r
|> if(r.complete == 1 and r.invocationcount == 1 and r.receiptplainints[0] == 12)
    | then |> std/io:print.ln("PASS driver literal multi 12")
    | else |> std/io:print.ln("RED driver literal multi")
