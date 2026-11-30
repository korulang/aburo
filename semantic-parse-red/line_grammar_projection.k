// SEMANTIC-001..004 — red-first semantic projection oracle over the current
// Aburo line grammar. The grammar below is copied verbatim from src/itemizer.k
// so the probe measures that grammar plus span-bearing std/parser trees, not a
// repaired grammar. The oracle asks only for machine evidence already implied
// by the source: exact text and byte spans for the verb, direct binding name,
// ordered chain invocation nodes, and leading arm kind/name/payload.
//~ run
//~ expect: PASS SEMANTIC-001 verb=produce span=0..7
//~ expect: PASS SEMANTIC-002 binding=payload span=11..18
//~ expect: PASS SEMANTIC-003 chain=produce()@0..9,consume(value: payload)@22..45,emit(value: payload)@49..69
//~ expect: PASS SEMANTIC-004 outcome kind=|@0..1 name=found@2..7 payload=user@8..12
//~ expect: PASS SEMANTIC-004 effect kind=!@0..1 name=each@2..6 payload=row@7..10

import std/parser
import std/io

std/parser:grammar(aburo-line)
! value v |> std/parser:match(v)
    | invocation i -> i
    | arm a -> a
! invocation v |> std/parser:match(v)
    | call c |> std/parser:sub(binding): b |> std/parser:sub(tail): t -> c
    | call c |> std/parser:sub(tail): t -> c
! call c |> std/parser:match(c)
    | `[a-z][a-z-]*\([^()\n]*\)` x -> x
! binding b |> std/parser:match(b)
    | `[ \t]*:[ \t]*[a-z_][a-z0-9_]*` x -> x
! pipe p |> std/parser:match(p)
    | `[ \t]*\|>[ \t]*` x -> x
! tail t |> std/parser:match(t)
    | pipe p |> std/parser:sub(call): c |> std/parser:sub(tail): r -> c
    | `[ \t]*` x -> x
! arm a |> std/parser:match(a)
    | armhead h |> std/parser:sub(armtail): t -> h
! armhead h |> std/parser:match(h)
    | `[|!][ \t]*[a-z][a-z-]*` x -> x
! armtail t |> std/parser:match(t)
    | `[ \t]+[a-z_][a-z0-9_]*` b |> std/parser:sub(armbody): x -> b
    | `[ \t]*` e |> std/parser:sub(armbody): x -> e
! armbody b |> std/parser:match(b)
    | pipe p |> std/parser:sub(call): c |> std/parser:sub(tail): t -> c
    | `[ \t]*` x -> x

// SEMANTIC-001: in `produce()`, the verb identifier is `produce` at bytes 0..7.
// The current call terminal is the whole invocation spelling `produce()` at 0..9.
std/parser:parse("produce()", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].kids.len == 1 and kids[0].kids[0].kids.len == 1 and kids[0].kids[0].kids[0].text == "produce" and kids[0].kids[0].kids[0].start == 0 and kids[0].kids[0].kids[0].end == 7)
    | then |> std/io:print.ln("PASS SEMANTIC-001 verb=produce span=0..7")
    | else |> std/io:print.ln("RED SEMANTIC-001 verb-evidence-missing expected=produce@0..7 render={{ render:s }}")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED SEMANTIC-001 parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")

// SEMANTIC-002: in `produce(): payload`, the direct-result binding name is
// `payload` at bytes 11..18, distinct from the preceding colon and whitespace.
std/parser:parse("produce(): payload", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].kids.len >= 2 and kids[0].kids[1].text == "payload" and kids[0].kids[1].start == 11 and kids[0].kids[1].end == 18)
    | then |> std/io:print.ln("PASS SEMANTIC-002 binding=payload span=11..18")
    | else |> std/io:print.ln("RED SEMANTIC-002 binding-evidence-missing expected=payload@11..18 render={{ render:s }}")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED SEMANTIC-002 parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")

// SEMANTIC-003: a three-step chain must preserve the second and third invocation
// nodes in source order. The natural structure of the current grammar would put
// the first recursive tail at invocation child 2 and each piped call at tail
// child 1; the `-> c` productions currently collapse those parts instead.
std/parser:parse("produce(): payload |> consume(value: payload) |> emit(value: payload)", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].kids.len == 3 and kids[0].kids[0].text == "produce()" and kids[0].kids[0].start == 0 and kids[0].kids[0].end == 9 and kids[0].kids[2].kids.len >= 3 and kids[0].kids[2].kids[1].text == "consume(value: payload)" and kids[0].kids[2].kids[1].start == 22 and kids[0].kids[2].kids[1].end == 45 and kids[0].kids[2].kids[2].kids.len >= 2 and kids[0].kids[2].kids[2].kids[1].text == "emit(value: payload)" and kids[0].kids[2].kids[2].kids[1].start == 49 and kids[0].kids[2].kids[2].kids[1].end == 69)
    | then |> std/io:print.ln("PASS SEMANTIC-003 chain=produce()@0..9,consume(value: payload)@22..45,emit(value: payload)@49..69")
    | else |> std/io:print.ln("RED SEMANTIC-003 chain-evidence-missing expected=consume@22..45-then-emit@49..69 render={{ render:s }}")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED SEMANTIC-003 parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")

// SEMANTIC-004: leading outcome and effect arms must expose the marker kind,
// branch name, and payload binding as separate exact-span evidence. The current
// armhead terminal conflates marker/whitespace/name, and `arm -> h` discards
// armtail/armbody before payload or handler evidence can survive.
std/parser:parse("| found user |> inspect(user)", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].kids.len >= 2 and kids[0].kids[0].kids.len >= 2 and kids[0].kids[0].kids[0].text == "|" and kids[0].kids[0].kids[0].start == 0 and kids[0].kids[0].kids[0].end == 1 and kids[0].kids[0].kids[1].text == "found" and kids[0].kids[0].kids[1].start == 2 and kids[0].kids[0].kids[1].end == 7 and kids[0].kids[1].text == "user" and kids[0].kids[1].start == 8 and kids[0].kids[1].end == 12)
    | then |> std/io:print.ln("PASS SEMANTIC-004 outcome kind=|@0..1 name=found@2..7 payload=user@8..12")
    | else |> std/io:print.ln("RED SEMANTIC-004 outcome-evidence-missing expected=kind|@0..1-name-found@2..7-payload-user@8..12 render={{ render:s }}")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED SEMANTIC-004 outcome-parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")

std/parser:parse("! each row |> use(row)", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].kids.len >= 2 and kids[0].kids[0].kids.len >= 2 and kids[0].kids[0].kids[0].text == "!" and kids[0].kids[0].kids[0].start == 0 and kids[0].kids[0].kids[0].end == 1 and kids[0].kids[0].kids[1].text == "each" and kids[0].kids[0].kids[1].start == 2 and kids[0].kids[0].kids[1].end == 6 and kids[0].kids[1].text == "row" and kids[0].kids[1].start == 7 and kids[0].kids[1].end == 10)
    | then |> std/io:print.ln("PASS SEMANTIC-004 effect kind=!@0..1 name=each@2..6 payload=row@7..10")
    | else |> std/io:print.ln("RED SEMANTIC-004 effect-evidence-missing expected=kind!@0..1-name-each@2..6-payload-row@7..10 render={{ render:s }}")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED SEMANTIC-004 effect-parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")
