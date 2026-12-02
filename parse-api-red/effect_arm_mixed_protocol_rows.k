// PARSE-EFFECT-ARMS — canonical generic multi-line mixed effect/outcome
// protocol from SPEC §8.2:
//
//   input-lines()
//   ! line l |> consume-line(value: l)
//   | done n |> finish-lines(value: n)
//
// This probe is deliberately generic rather than AoC-shaped. It pins parse
// evidence only: exact effect/outcome arm kinds, name/payload spans, item and
// invocation ownership, ordered arm-body schedule input rows, and exact typed
// argument evidence. It does not pin activation semantics, effect transport,
// values, text, or puzzle logic.
//~ run
//~ expect: PASS PARSE-EFFECT-001 item=0..83 effect-kind=1 outcome-kind=0 arm-rows=2
//~ expect: PASS PARSE-EFFECT-002 effect-spans !=14..15 line@16..20 payload-l@21..22 body=22..48 outcome-spans |=49..50 done@51..55 payload-n@56..57 body=57..83
//~ expect: PASS PARSE-EFFECT-003 ownership-and-chain-input root-arm=-1 consume-arm=0 finish-arm=1 steps=0,0,0 scan-order-connectivity-input
//~ expect: PASS PARSE-EFFECT-004 typed-arguments l@46..47-on-consume n@81..82-on-finish exact-provenance
//~ expect: PASS PARSE-EFFECT-005 effect-body-chain-input consume-step0 count-step1 both-arm0 alias-c@50..51 outcome-step0-arm1

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

// EFFECT-001 — one item and two leading arm rows in source order. Kind rows
// make the fundamental SPEC §8.2 distinction machine-visible: effect `!` is
// kind 1 and terminal outcome `|` is kind 0, never interchangeable branch
// spellings.
aburo/parse_api:parse(source: "input-lines()\n! line l |> consume-line(value: l)\n| done n |> finish-lines(value: n)", mode: 0): p
|> if(p.itemcount == 1 and p.itemstarts[0] == 0 and p.itemends[0] == 83 and p.armcount == 2 and p.armitems[0] == 0 and p.armitems[1] == 0 and p.armkinds[0] == 1 and p.armkinds[1] == 0)
    | then |> std/io:print.ln("PASS PARSE-EFFECT-001 item=0..83 effect-kind=1 outcome-kind=0 arm-rows=2")
    | else |> std/io:print.ln("RED PARSE-EFFECT-001 wrong-item-or-arm-kind-rows")

// EFFECT-002 — exact source-global arm evidence. The effect row is not merely
// classified as an arm: its marker, effect name, payload introduction, and
// body span are independently citable. The terminal row is likewise exact, so
// downstream seams never recover kind or payload identity by reparsing text.
aburo/parse_api:parse(source: "input-lines()\n! line l |> consume-line(value: l)\n| done n |> finish-lines(value: n)", mode: 0): p
|> if(p.armstarts[0] == 14 and p.armends[0] == 48 and p.kindstarts[0] == 14 and p.kindends[0] == 15 and p.namestarts[0] == 16 and p.nameends[0] == 20 and p.payloadstarts[0] == 21 and p.payloadends[0] == 22 and p.bodystarts[0] == 22 and p.bodyends[0] == 48 and p.armstarts[1] == 49 and p.armends[1] == 83 and p.kindstarts[1] == 49 and p.kindends[1] == 50 and p.namestarts[1] == 51 and p.nameends[1] == 55 and p.payloadstarts[1] == 56 and p.payloadends[1] == 57 and p.bodystarts[1] == 57 and p.bodyends[1] == 83)
    | then |> std/io:print.ln("PASS PARSE-EFFECT-002 effect-spans !=14..15 line@16..20 payload-l@21..22 body=22..48 outcome-spans |=49..50 done@51..55 payload-n@56..57 body=57..83")
    | else |> std/io:print.ln("RED PARSE-EFFECT-002 wrong-arm-name-payload-or-body-spans")

// EFFECT-003 — invocation ownership and ordered body-chain input evidence.
// Parse does not own executable connectivity edges; lowering does. What parse
// must supply here is exact ownership and scan-ordered step evidence: root
// input-lines outside any arm, consume-line owned by effect arm row 0 at step
// 0, finish-lines owned by terminal arm row 1 at step 0. Those rows are the
// complete structural input from which lowering may connect each arm-body
// chain head without guessing arm ownership.
aburo/parse_api:parse(source: "input-lines()\n! line l |> consume-line(value: l)\n| done n |> finish-lines(value: n)", mode: 0): p
|> if(p.invocationcount == 3 and p.invocationitems[0] == 0 and p.invocationitems[1] == 0 and p.invocationitems[2] == 0 and p.invocationarms[0] == -1 and p.invocationarms[1] == 0 and p.invocationarms[2] == 1 and p.invocationsteps[0] == 0 and p.invocationsteps[1] == 0 and p.invocationsteps[2] == 0 and p.verbstarts[0] == 0 and p.verbends[0] == 11 and p.verbstarts[1] == 26 and p.verbends[1] == 38 and p.verbstarts[2] == 61 and p.verbends[2] == 73)
    | then |> std/io:print.ln("PASS PARSE-EFFECT-003 ownership-and-chain-input root-arm=-1 consume-arm=0 finish-arm=1 steps=0,0,0 scan-order-connectivity-input")
    | else |> std/io:print.ln("RED PARSE-EFFECT-003 wrong-invocation-ownership-or-chain-input")

// EFFECT-004 — typed argument evidence stays attached to the arm-body
// invocation rows. Payload references are source structure here, never values
// or activations: l@46..47 belongs to consume-line row 1 and n@81..82 belongs
// to finish-lines row 2.
aburo/parse_api:parse(source: "input-lines()\n! line l |> consume-line(value: l)\n| done n |> finish-lines(value: n)", mode: 0): p
|> if(p.argumentcount == 2 and p.argumentinvocations[0] == 1 and p.argumentordinals[0] == 0 and p.argumentlabelstarts[0] == 39 and p.argumentlabelends[0] == 44 and p.argumentseparatorstarts[0] == 44 and p.argumentseparatorends[0] == 46 and p.argumentvaluekinds[0] == 1 and p.argumentvaluestarts[0] == 46 and p.argumentvalueends[0] == 47 and p.argumentreferencestarts[0] == 46 and p.argumentreferenceends[0] == 47 and p.argumentinvocations[1] == 2 and p.argumentordinals[1] == 0 and p.argumentlabelstarts[1] == 74 and p.argumentlabelends[1] == 79 and p.argumentseparatorstarts[1] == 79 and p.argumentseparatorends[1] == 81 and p.argumentvaluekinds[1] == 1 and p.argumentvaluestarts[1] == 81 and p.argumentvalueends[1] == 82 and p.argumentreferencestarts[1] == 81 and p.argumentreferenceends[1] == 82)
    | then |> std/io:print.ln("PASS PARSE-EFFECT-004 typed-arguments l@46..47-on-consume n@81..82-on-finish exact-provenance")
    | else |> std/io:print.ln("RED PARSE-EFFECT-004 wrong-typed-argument-evidence")

// EFFECT-005 — multi-step effect-body chain input evidence. This extends the
// canonical probe inside the effect handler only, using existing explicit
// binding/chain syntax: consume-line introduces c and count-line consumes it.
// Parse evidence must keep both handler invocations inside effect arm row 0
// while ordering them steps 0 and 1; the terminal outcome body remains arm
// row 1 step 0. This is structural connectivity input only, never evaluator
// activation semantics.
aburo/parse_api:parse(source: "input-lines()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", mode: 0): p
|> if(p.itemcount == 1 and p.itemends[0] == 110 and p.armcount == 2 and p.armkinds[0] == 1 and p.armkinds[1] == 0 and p.invocationcount == 4 and p.invocationarms[0] == -1 and p.invocationarms[1] == 0 and p.invocationarms[2] == 0 and p.invocationarms[3] == 1 and p.invocationsteps[0] == 0 and p.invocationsteps[1] == 0 and p.invocationsteps[2] == 1 and p.invocationsteps[3] == 0 and p.verbstarts[1] == 26 and p.verbends[1] == 38 and p.verbstarts[2] == 55 and p.verbends[2] == 65 and p.verbstarts[3] == 88 and p.verbends[3] == 100 and p.bindstarts[1] == 50 and p.bindends[1] == 51)
    | then |> std/io:print.ln("PASS PARSE-EFFECT-005 effect-body-chain-input consume-step0 count-step1 both-arm0 alias-c@50..51 outcome-step0-arm1")
    | else |> std/io:print.ln("RED PARSE-EFFECT-005 wrong-effect-body-chain-input")
