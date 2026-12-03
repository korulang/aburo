// ST03 host-capability sink-ownership probe. This is not the ST03 driver:
// it measures whether a registered .kz capability can construct the streaming
// sink, run input-lines-40 through it, and reenter ordinal dispatch for the
// canonical consume/count handlers before each producer emission returns.
//~ run
//~ expect: PASS ST03T-001 host-sink-forty-deliveries exact-activation-order
//~ expect: PASS ST03T-002 host-sink-payload-flow terminal-after-generation39

std/compiler:paths {
    effectfixture: {{ ENTRY }}/../effect-fixtures
}

import effectfixture/input_lines_40
import effectfixture/stream_trampoline_40
import std/runtime
import std/io

pub tor consume-line { value: i64 } -> i64
consume-line -> value + 1

pub tor count-line { value: i64 } -> i64
count-line -> value + 10

pub tor finish-lines { value: i64 } -> i64
finish-lines -> value + 100

std/runtime:register(scope: "st03-trampoline-probe") {
    effectfixture.input_lines_40:input-lines-40 -> input-lines-40
    consume-line
    count-line
    finish-lines
    effectfixture.stream_trampoline_40:stream-trampoline-40 -> stream-trampoline-40
}

tor run-probe { } -> { producerordinal: i64, consumeordinal: i64, countordinal: i64, finishordinal: i64, deliverycount: i64, activationcount: i64, deliveryordinals: [40]i64, deliverypayloads: [40]i64, activationcapabilities: [81]i64, activationgenerations: [81]i64, activationinputs: [81]i64, activationreceipts: [81]i64 }
run-probe = effectfixture/stream_trampoline_40:stream-trampoline-40(scope: "st03-trampoline-probe", producer: "input-lines-40", consume: "consume-line", count: "count-line", finish: "finish-lines"): r -> r

tor at40 { t: [40]i64, i: i64 } -> i64
at40 -> t[@as(usize, @intCast(i))]

tor at81 { t: [81]i64, i: i64 } -> i64
at81 -> t[@as(usize, @intCast(i))]

tor verify-deliveries { i: i64, ordinals: [40]i64, payloads: [40]i64 } -> i64
verify-deliveries = switch()
| [i >= 40] -> 1
| default |> at40(t: ordinals, i): ordinal
    |> at40(t: payloads, i): payload
    |> if(ordinal == i and payload == 4000 + i)
        | then |> verify-deliveries(i: i + 1, ordinals, payloads): rest -> rest
        | else -> 0

tor verify-activations { i: i64, consumeordinal: i64, countordinal: i64, capabilities: [81]i64, generations: [81]i64, inputs: [81]i64, receipts: [81]i64 } -> i64
verify-activations = switch()
| [i >= 40] -> 1
| default |> at81(t: capabilities, i: i * 2): consumecap
    |> at81(t: generations, i: i * 2): consumegen
    |> at81(t: inputs, i: i * 2): consumeinput
    |> at81(t: receipts, i: i * 2): consumereceipt
    |> at81(t: capabilities, i: i * 2 + 1): countcap
    |> at81(t: generations, i: i * 2 + 1): countgen
    |> at81(t: inputs, i: i * 2 + 1): countinput
    |> at81(t: receipts, i: i * 2 + 1): countreceipt
    |> if(consumecap == consumeordinal and consumegen == i and consumeinput == 4000 + i and consumereceipt == 4001 + i and countcap == countordinal and countgen == i and countinput == 4001 + i and countreceipt == 4011 + i)
        | then |> verify-activations(i: i + 1, consumeordinal, countordinal, capabilities, generations, inputs, receipts): rest -> rest
        | else -> 0

run-probe(): r
|> verify-deliveries(i: 0, ordinals: r.deliveryordinals, payloads: r.deliverypayloads): deliveryok
|> verify-activations(i: 0, r.consumeordinal, r.countordinal, capabilities: r.activationcapabilities, generations: r.activationgenerations, inputs: r.activationinputs, receipts: r.activationreceipts): activationok
|> if(r.deliverycount == 40 and r.activationcount == 81 and deliveryok == 1 and activationok == 1)
    | then |> std/io:print.ln("PASS ST03T-001 host-sink-forty-deliveries exact-activation-order")
    | else |> std/io:print.ln("RED ST03T-001 host-sink-delivery-or-activation-order-wrong")

run-probe(): r
|> at81(t: r.activationcapabilities, i: 80): terminalcap
|> at81(t: r.activationgenerations, i: 80): terminalgeneration
|> at81(t: r.activationinputs, i: 80): terminalinput
|> at81(t: r.activationreceipts, i: 80): terminalreceipt
|> if(terminalcap == r.finishordinal and terminalgeneration == -1 and terminalinput == 900 and terminalreceipt == 1000)
    | then |> std/io:print.ln("PASS ST03T-002 host-sink-payload-flow terminal-after-generation39")
    | else |> std/io:print.ln("RED ST03T-002 host-sink-terminal-or-payload-flow-wrong")
