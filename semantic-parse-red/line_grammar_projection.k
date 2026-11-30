// SEMANTIC-001..004 — semantic projection oracle over the current Aburo line
// grammar. The grammar below is copied verbatim from src/itemizer.k so the
// probe measures the shipped structure-preserving grammar plus span-bearing
// std/parser trees. The oracle asks only for machine evidence already implied
// by the source: exact text and byte spans for the verb, direct binding name,
// ordered chain invocation nodes, and leading arm kind/name/payload/body.
// Whitespace, binding separators, and pipes are explicit evidence nodes in
// this grammar; the expectations therefore locate semantic nodes relative to
// those nodes instead of assuming whitespace is kidless.
//~ run
//~ expect: PASS SEMANTIC-001 verb=produce span=0..7
//~ expect: PASS SEMANTIC-002 binding=payload span=11..18
//~ expect: PASS SEMANTIC-003 chain=produce()@0..9,consume(value: payload)@22..45,emit(value: payload)@49..69
//~ expect: PASS SEMANTIC-004 outcome kind=|@0..1 name=found@2..7 payload=user@8..12 body=12..29 handler=inspect(user)@16..29
//~ expect: PASS SEMANTIC-004 effect kind=!@0..1 name=each@2..6 payload=row@7..10 body=10..22 handler=use(row)@14..22

import std/parser
import std/io

std/parser:grammar(aburo-line)
! value v |> std/parser:match(v)
    | invocation i -> i
    | arm a -> a
! invocation v |> std/parser:match(v)
    | call c |> std/parser:sub(bindsep): s |> std/parser:sub(binding): b |> std/parser:sub(tail): t
    | call c |> std/parser:sub(bindsep): s |> std/parser:sub(binding): b
    | call c |> std/parser:sub(tail): t
    | call c
! call c |> std/parser:match(c)
    | `[a-z][a-z-]*` x |> std/parser:lit("(") |> std/parser:sub(callargs): a |> std/parser:lit(")")
    | `[a-z][a-z-]*` x |> std/parser:lit("()")
! callargs a |> std/parser:match(a)
    | arglabel l |> std/parser:sub(argsep): s |> std/parser:sub(argnest): n
    | arglabel l |> std/parser:sub(argsep): s |> std/parser:sub(argaccess): f
    | arglabel l |> std/parser:sub(argsep): s |> std/parser:sub(argref): r
    | `[^()\n]+` x -> x
! arglabel l |> std/parser:match(l)
    | `[a-z][a-z-]*` x -> x
! argsep s |> std/parser:match(s)
    | `[ \t]*:[ \t]*` x -> x
! argref r |> std/parser:match(r)
    | `[a-z_][a-z0-9_]*` x -> x
! argaccess f |> std/parser:match(f)
    | argref r |> std/parser:sub(argdot): d |> std/parser:sub(argfield): n |> std/parser:sub(argaccesstail): t
    | argref r |> std/parser:sub(argdot): d |> std/parser:sub(argfield): n
! argaccesstail t |> std/parser:match(t)
    | argdot d |> std/parser:sub(argfield): n |> std/parser:sub(argaccesstail): r
    | argdot d |> std/parser:sub(argfield): n
! argdot d |> std/parser:match(d)
    | `\.` x -> x
! argfield n |> std/parser:match(n)
    | `[a-z_][a-z0-9_]*` x -> x
! argnest n |> std/parser:match(n)
    | `[a-z][a-z-]*` x |> std/parser:lit("(") |> std/parser:sub(callargs): a |> std/parser:lit(")")
    | `[a-z][a-z-]*` x |> std/parser:lit("()")
! bindsep s |> std/parser:match(s)
    | `[ \t]*:[ \t]*` x -> x
! binding b |> std/parser:match(b)
    | `[a-z_][a-z0-9_]*` x -> x
! pipe p |> std/parser:match(p)
    | `[ \t]*\|>[ \t]*` x -> x
! ws w |> std/parser:match(w)
    | `[ \t]+` x -> x
! tail t |> std/parser:match(t)
    | pipe p |> std/parser:sub(call): c |> std/parser:sub(tail): r
    | pipe p |> std/parser:sub(call): c
    | ws w -> w
! arm a |> std/parser:match(a)
    | armhead h |> std/parser:sub(ws): w |> std/parser:sub(armbind): b |> std/parser:sub(armbody): x
    | armhead h |> std/parser:sub(armbody): x
! armhead h |> std/parser:match(h)
    | `[|!]` k |> std/parser:sub(ws): w |> std/parser:sub(armname): n
    | `[|!]` k |> std/parser:sub(armname): n
! armname n |> std/parser:match(n)
    | `[a-z][a-z-]*` x -> x
! armbind b |> std/parser:match(b)
    | `[a-z_][a-z0-9_]*` x -> x
! armbody b |> std/parser:match(b)
    | pipe p |> std/parser:sub(call): c |> std/parser:sub(tail): t
    | pipe p |> std/parser:sub(call): c
    | `[ \t]*` x -> x

// SEMANTIC-001: in `produce()`, the verb identifier is `produce` at bytes 0..7.
// The call node covers the whole invocation spelling `produce()` at 0..9, while
// its headed regex child is the exact verb evidence.
std/parser:parse("produce()", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].tag == "invocation" and kids[0].kids.len == 1 and kids[0].kids[0].tag == "call" and kids[0].kids[0].text == "produce()" and kids[0].kids[0].start == 0 and kids[0].kids[0].end == 9 and kids[0].kids[0].kids.len == 1 and kids[0].kids[0].kids[0].text == "produce" and kids[0].kids[0].kids[0].start == 0 and kids[0].kids[0].kids[0].end == 7)
    | then |> std/io:print.ln("PASS SEMANTIC-001 verb=produce span=0..7")
    | else |> std/io:print.ln("RED SEMANTIC-001 verb-evidence-missing expected=produce@0..7 render={{ render:s }}")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED SEMANTIC-001 parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")

// SEMANTIC-002: in `produce(): payload`, the direct-result binding name is
// `payload` at bytes 11..18, distinct from the preceding colon and whitespace.
// The colon and surrounding whitespace are explicit bindsep evidence at 9..11,
// so the binding is invocation child 2 rather than child 1.
std/parser:parse("produce(): payload", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].tag == "invocation" and kids[0].kids.len == 3 and kids[0].kids[0].tag == "call" and kids[0].kids[1].tag == "bindsep" and kids[0].kids[1].text == ": " and kids[0].kids[1].start == 9 and kids[0].kids[1].end == 11 and kids[0].kids[2].tag == "binding" and kids[0].kids[2].text == "payload" and kids[0].kids[2].start == 11 and kids[0].kids[2].end == 18)
    | then |> std/io:print.ln("PASS SEMANTIC-002 binding=payload span=11..18")
    | else |> std/io:print.ln("RED SEMANTIC-002 binding-evidence-missing expected=payload@11..18 render={{ render:s }}")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED SEMANTIC-002 parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")

// SEMANTIC-003: a three-step chain must preserve the second and third invocation
// nodes in source order. Explicit bindsep/pipe evidence occupies tree positions
// between the semantic nodes; the pinned order is therefore call, bindsep,
// binding, then recursive tail(pipe, call, tail(pipe, call)). Every pipe's exact
// whitespace-bearing span is pinned along with the three exact call spans.
std/parser:parse("produce(): payload |> consume(value: payload) |> emit(value: payload)", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].tag == "invocation" and kids[0].kids.len == 4 and kids[0].kids[0].tag == "call" and kids[0].kids[0].text == "produce()" and kids[0].kids[0].start == 0 and kids[0].kids[0].end == 9 and kids[0].kids[1].tag == "bindsep" and kids[0].kids[1].text == ": " and kids[0].kids[1].start == 9 and kids[0].kids[1].end == 11 and kids[0].kids[2].tag == "binding" and kids[0].kids[2].text == "payload" and kids[0].kids[2].start == 11 and kids[0].kids[2].end == 18 and kids[0].kids[3].tag == "tail" and kids[0].kids[3].start == 18 and kids[0].kids[3].end == 69 and kids[0].kids[3].kids.len == 3 and kids[0].kids[3].kids[0].tag == "pipe" and kids[0].kids[3].kids[0].text == " |> " and kids[0].kids[3].kids[0].start == 18 and kids[0].kids[3].kids[0].end == 22 and kids[0].kids[3].kids[1].tag == "call" and kids[0].kids[3].kids[1].text == "consume(value: payload)" and kids[0].kids[3].kids[1].start == 22 and kids[0].kids[3].kids[1].end == 45 and kids[0].kids[3].kids[2].tag == "tail" and kids[0].kids[3].kids[2].start == 45 and kids[0].kids[3].kids[2].end == 69 and kids[0].kids[3].kids[2].kids.len == 2 and kids[0].kids[3].kids[2].kids[0].tag == "pipe" and kids[0].kids[3].kids[2].kids[0].text == " |> " and kids[0].kids[3].kids[2].kids[0].start == 45 and kids[0].kids[3].kids[2].kids[0].end == 49 and kids[0].kids[3].kids[2].kids[1].tag == "call" and kids[0].kids[3].kids[2].kids[1].text == "emit(value: payload)" and kids[0].kids[3].kids[2].kids[1].start == 49 and kids[0].kids[3].kids[2].kids[1].end == 69)
    | then |> std/io:print.ln("PASS SEMANTIC-003 chain=produce()@0..9,consume(value: payload)@22..45,emit(value: payload)@49..69")
    | else |> std/io:print.ln("RED SEMANTIC-003 chain-evidence-missing expected=produce()@0..9-then-consume@22..45-then-emit@49..69 render={{ render:s }}")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED SEMANTIC-003 parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")

// SEMANTIC-004: leading outcome and effect arms must expose the marker kind,
// branch name, payload binding, and arm body as separate exact-span evidence.
// Whitespace is explicit: armhead is kind/ws/name, the payload separator is a
// ws node, and armbody preserves its pipe plus handler call.
std/parser:parse("| found user |> inspect(user)", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].tag == "arm" and kids[0].kids.len == 4 and kids[0].kids[0].tag == "armhead" and kids[0].kids[0].kids.len == 3 and kids[0].kids[0].kids[0].text == "|" and kids[0].kids[0].kids[0].start == 0 and kids[0].kids[0].kids[0].end == 1 and kids[0].kids[0].kids[1].tag == "ws" and kids[0].kids[0].kids[1].text == " " and kids[0].kids[0].kids[1].start == 1 and kids[0].kids[0].kids[1].end == 2 and kids[0].kids[0].kids[2].tag == "armname" and kids[0].kids[0].kids[2].text == "found" and kids[0].kids[0].kids[2].start == 2 and kids[0].kids[0].kids[2].end == 7 and kids[0].kids[1].tag == "ws" and kids[0].kids[1].text == " " and kids[0].kids[1].start == 7 and kids[0].kids[1].end == 8 and kids[0].kids[2].tag == "armbind" and kids[0].kids[2].text == "user" and kids[0].kids[2].start == 8 and kids[0].kids[2].end == 12 and kids[0].kids[3].tag == "armbody" and kids[0].kids[3].text == " |> inspect(user)" and kids[0].kids[3].start == 12 and kids[0].kids[3].end == 29 and kids[0].kids[3].kids.len == 2 and kids[0].kids[3].kids[0].tag == "pipe" and kids[0].kids[3].kids[0].text == " |> " and kids[0].kids[3].kids[0].start == 12 and kids[0].kids[3].kids[0].end == 16 and kids[0].kids[3].kids[1].tag == "call" and kids[0].kids[3].kids[1].text == "inspect(user)" and kids[0].kids[3].kids[1].start == 16 and kids[0].kids[3].kids[1].end == 29)
    | then |> std/io:print.ln("PASS SEMANTIC-004 outcome kind=|@0..1 name=found@2..7 payload=user@8..12 body=12..29 handler=inspect(user)@16..29")
    | else |> std/io:print.ln("RED SEMANTIC-004 outcome-evidence-missing expected=kind|@0..1-name-found@2..7-payload-user@8..12-body@12..29 render={{ render:s }}")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED SEMANTIC-004 outcome-parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")

std/parser:parse("! each row |> use(row)", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].tag == "arm" and kids[0].kids.len == 4 and kids[0].kids[0].tag == "armhead" and kids[0].kids[0].kids.len == 3 and kids[0].kids[0].kids[0].text == "!" and kids[0].kids[0].kids[0].start == 0 and kids[0].kids[0].kids[0].end == 1 and kids[0].kids[0].kids[1].tag == "ws" and kids[0].kids[0].kids[1].text == " " and kids[0].kids[0].kids[1].start == 1 and kids[0].kids[0].kids[1].end == 2 and kids[0].kids[0].kids[2].tag == "armname" and kids[0].kids[0].kids[2].text == "each" and kids[0].kids[0].kids[2].start == 2 and kids[0].kids[0].kids[2].end == 6 and kids[0].kids[1].tag == "ws" and kids[0].kids[1].text == " " and kids[0].kids[1].start == 6 and kids[0].kids[1].end == 7 and kids[0].kids[2].tag == "armbind" and kids[0].kids[2].text == "row" and kids[0].kids[2].start == 7 and kids[0].kids[2].end == 10 and kids[0].kids[3].tag == "armbody" and kids[0].kids[3].text == " |> use(row)" and kids[0].kids[3].start == 10 and kids[0].kids[3].end == 22 and kids[0].kids[3].kids.len == 2 and kids[0].kids[3].kids[0].tag == "pipe" and kids[0].kids[3].kids[0].text == " |> " and kids[0].kids[3].kids[0].start == 10 and kids[0].kids[3].kids[0].end == 14 and kids[0].kids[3].kids[1].tag == "call" and kids[0].kids[3].kids[1].text == "use(row)" and kids[0].kids[3].kids[1].start == 14 and kids[0].kids[3].kids[1].end == 22)
    | then |> std/io:print.ln("PASS SEMANTIC-004 effect kind=!@0..1 name=each@2..6 payload=row@7..10 body=10..22 handler=use(row)@14..22")
    | else |> std/io:print.ln("RED SEMANTIC-004 effect-evidence-missing expected=kind!@0..1-name-each@2..6-payload-row@7..10-body@10..22 render={{ render:s }}")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED SEMANTIC-004 effect-parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")
