// AOC0-DRIVER-OUTCOME — terminal outcome closure through the real driver.
// A registered two-outcome capability declares payloadless `small` first and
// payload-carrying `large` second, so their capability-local declaration
// ordinals are 0 and 1. The Aburo source lists the arms in the opposite
// order; evaluator `armoutcomes` rows therefore carry 1 then 0. Routing must
// use those identities, never arm position, and the driver must copy each
// membrane receipt outcome into evaluator feedback for the next schedule
// step. No repeated effects, text, bridge references, custody, activation,
// coverage validation, or outcome-spelling resolution is pinned here.
//~ run
//~ expect: PASS driver outcome small payloadless ordinal0 selects reversed small arm
//~ expect: PASS driver outcome large payload ordinal1 selects reversed large arm

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/driver
import std/runtime
import std/io

pub tor measure { input: i64 }
| small
| large i64

measure = if(input < 10)
| then => small
| else => large input

pub tor small-hit { } -> i64
small-hit -> 111

pub tor large-hit { value: i64 } -> i64
large-hit -> value + 100

std/runtime:register(scope: "driver-outcome-probe") {
    measure
    small-hit
    large-hit
}


tor deliveryzero16-t { } -> [16]i64
deliveryzero16-t -> [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor armeffectsnone-t { } -> [32]i64
armeffectsnone-t -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor capnamestarts-t { } -> [8]i64
capnamestarts-t -> [8]i64{ 0, 7, 16, 0, 0, 0, 0, 0 }

tor capnameends-t { } -> [8]i64
capnameends-t -> [8]i64{ 7, 16, 25, 0, 0, 0, 0, 0 }

tor capfieldbase-t { } -> [8]i64
capfieldbase-t -> [8]i64{ 0, 0, 1, 0, 0, 0, 0, 0 }

tor capfieldcounts-t { } -> [8]i64
capfieldcounts-t -> [8]i64{ 1, 0, 1, 0, 0, 0, 0, 0 }

tor fieldnamestarts-t { } -> [8]i64
fieldnamestarts-t -> [8]i64{ 0, 5, 0, 0, 0, 0, 0, 0 }

tor fieldnameends-t { } -> [8]i64
fieldnameends-t -> [8]i64{ 5, 10, 0, 0, 0, 0, 0, 0 }

// lowering arm row 0 is the source's large arm (declaration ordinal 1);
// lowering arm row 1 is the source's small arm (declaration ordinal 0).
tor armoutcomes-reversed-t { } -> [32]i64
armoutcomes-reversed-t -> [32]i64{ 1, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> armoutcomes-reversed-t(): ao |> deliveryzero16-t(): dz |> armeffectsnone-t(): ae |> aburo/driver:run(source: "measure(input: 1)\n| large x |> large-hit(value: x)\n| small hole |> small-hit()", scope: "driver-outcome-probe", captext: "measuresmall-hitlarge-hit", capcount: 3, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "inputvalue", fieldnamestarts: v4, fieldnameends: v5, armoutcomes: ao, deliverycount: 0, deliverynodes: dz, deliveryeffects: dz, deliveryordinals: dz, deliverydenotations: dz, deliverytags: dz, armeffects: ae): r
|> if(r.parseverdict == 0 and r.loweringnodecount == 3 and r.complete == 1 and r.invocationcount == 2 and r.invocationnodes[0] == 0 and r.invocationcaps[0] == 0 and r.invocationnodes[1] == 2 and r.invocationcaps[1] == 1 and r.receiptnodes[0] == 0 and r.receiptkinds[0] == 0 and r.receiptnodes[1] == 2 and r.receiptkinds[1] == 1 and r.receiptplainints[1] == 111 and r.evalfailurecount == 0)
    | then |> std/io:print.ln("PASS driver outcome small payloadless ordinal0 selects reversed small arm")
    | else |> std/io:print.ln("RED driver outcome small payloadless ordinal0")

capnamestarts-t(): v0 |> capnameends-t(): v1 |> capfieldbase-t(): v2 |> capfieldcounts-t(): v3 |> fieldnamestarts-t(): v4 |> fieldnameends-t(): v5 |> armoutcomes-reversed-t(): ao |> deliveryzero16-t(): dz |> armeffectsnone-t(): ae |> aburo/driver:run(source: "measure(input: 10)\n| large x |> large-hit(value: x)\n| small hole |> small-hit()", scope: "driver-outcome-probe", captext: "measuresmall-hitlarge-hit", capcount: 3, capnamestarts: v0, capnameends: v1, capfieldbase: v2, capfieldcounts: v3, capfieldtext: "inputvalue", fieldnamestarts: v4, fieldnameends: v5, armoutcomes: ao, deliverycount: 0, deliverynodes: dz, deliveryeffects: dz, deliveryordinals: dz, deliverydenotations: dz, deliverytags: dz, armeffects: ae): r
|> if(r.parseverdict == 0 and r.loweringnodecount == 3 and r.complete == 1 and r.invocationcount == 2 and r.invocationnodes[0] == 0 and r.invocationcaps[0] == 0 and r.invocationnodes[1] == 1 and r.invocationcaps[1] == 2 and r.receiptnodes[0] == 0 and r.receiptkinds[0] == 1 and r.receiptplainints[0] == 10 and r.receiptnodes[1] == 1 and r.receiptkinds[1] == 1 and r.receiptplainints[1] == 110 and r.evalfailurecount == 0)
    | then |> std/io:print.ln("PASS driver outcome large payload ordinal1 selects reversed large arm")
    | else |> std/io:print.ln("RED driver outcome large payload ordinal1")
