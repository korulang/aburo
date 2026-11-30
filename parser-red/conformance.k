// Red-first Aburo parser conformance harness.
// Pure Koru. Structural recognition only: no dispatch, no evaluation, no vocabulary validation.
// The grammar is deliberately limited to ruled pressure shapes. OPEN layout questions are not guessed.
//~ run
//~ expect: PASS-NARROW C-001 actual=accept expected=accept
//~ expect: PASS-NARROW C-002 actual=accept expected=accept
//~ expect: PASS-NARROW C-003 actual=accept expected=accept
//~ expect: PASS-NARROW C-004 actual=refuse expected=refuse
//~ expect: PASS-NARROW C-006 actual=accept expected=accept-sibling-items
//~ expect: PASS-NARROW C-007 actual=accept expected=accept-leading-arm-same-item
//~ expect: PASS-NARROW C-012 actual=accept-partial-plus-sibling expected=accept-partial-plus-sibling
//~ expect: PASS-NARROW C-020 actual=refuse expected=refuse-incomplete
//~ expect: PASS-NARROW C-021 actual=accept expected=accept-partial-boundary
//~ expect: PASS-NARROW C-034 actual=accept expected=accept-whole-payload-field-access
//~ expect: PASS-NARROW C-035 actual=refuse expected=refuse-destructuring-punning
//~ expect: OPEN C-041 actual=undecided expected=spec-open/undecided
//~ expect: PASS-NARROW C-042 actual=accept expected=accept-canonical-mixed-protocol
//~ expect: X-001 mode=partial
//~ expect: item 0 span=0..15 arms=0 refusal=0 partial=1
//~ expect: item 1 span=16..25 arms=0 refusal=0 partial=0
//~ expect: summary items=2 verdict=0 open_layout=0 overflow=0

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import std/parser
import std/io
import aburo/itemizer

[with]std/parser:grammar(aburo)
! program p |> match(p)
    | item i |> sub(newline): n |> sub(program): rest
    | item i -> i
! session s |> match(s)
    | sessionItem i |> sub(newline): n |> sub(session): rest
    | sessionItem i -> i
! item it |> match(it)
    | invocation inv |> sub(effectArmLine): e |> sub(outcomeArmLines): arms
    | invocation inv |> sub(outcomeArmLines): arms
    | chain c -> c
! sessionItem it |> match(it)
    | sessionChain c -> c
! chain c |> match(c)
    | invocation inv |> sub(binding): b |> sub(pipe): s |> sub(chain): rest
    | invocation inv |> sub(binding): b -> b
    | invocation inv -> inv
! sessionChain c |> match(c)
    | invocation inv |> sub(binding): b |> sub(pipe): s |> sub(sessionChain): rest
    | invocation inv |> sub(binding): b |> sub(pipe): s -> s
    | invocation inv |> sub(binding): b -> b
    | invocation inv -> inv
! outcomeArmLines lines |> match(lines)
    | outcomeArmLine a |> sub(outcomeArmLines): rest
    | outcomeArmLine a -> a
! outcomeArmLine a |> match(a)
    | `\n\|[ \t]*[A-Za-z][A-Za-z0-9-]*[ \t]+[A-Za-z_][A-Za-z0-9_]*[ \t]*` h |> sub(pipe): p |> sub(chain): c
    | `\n\|[ \t]*[A-Za-z][A-Za-z0-9-]*[ \t]*` h |> sub(pipe): p |> sub(chain): c
! effectArmLine a |> match(a)
    | `\n![ \t]*[A-Za-z][A-Za-z0-9-]*[ \t]+[A-Za-z_][A-Za-z0-9_]*[ \t]*` h |> sub(pipe): p |> sub(chain): c
! newline n |> match(n)
    | `\n` x -> x
! binding b |> match(b)
    | `:[ \t]*[A-Za-z_][A-Za-z0-9_]*[ \t]*` x -> x
! pipe s |> match(s)
    | `\|>[ \t]*` x -> x
! invocation v |> match(v)
    | `[A-Za-z][A-Za-z0-9-]*\(([A-Za-z_][A-Za-z0-9_.]*[ \t]*:[ \t]*[A-Za-z0-9_.]+|[A-Za-z_][A-Za-z0-9_.]*|[0-9]+\.\.[A-Za-z0-9_]+)?\)` x -> x

std/parser:parse("produce()", grammar: aburo)
| program _ |> std/io:print.ln("PASS-NARROW C-001 actual=accept expected=accept")
| parse-error { line, col, expected, found } |> std/io:print.ln("RED C-001 actual=refuse expected=accept at={{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")

std/parser:parse("produce(): p", grammar: aburo)
| program _ |> std/io:print.ln("PASS-NARROW C-002 actual=accept expected=accept")
| parse-error { line, col, expected, found } |> std/io:print.ln("RED C-002 actual=refuse expected=accept at={{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")

std/parser:parse("produce(): p |> consume(value: p)", grammar: aburo)
| program _ |> std/io:print.ln("PASS-NARROW C-003 actual=accept expected=accept")
| parse-error { line, col, expected, found } |> std/io:print.ln("RED C-003 actual=refuse expected=accept at={{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")

std/parser:parse("produce() |> consume(value: p)", grammar: aburo)
| program _ |> std/io:print.ln("RED C-004 actual=accept expected=refuse")
| parse-error { line, col, expected, found } |> std/io:print.ln("PASS-NARROW C-004 actual=refuse expected=refuse at={{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")

std/parser:parse("produce()\nconsume()", grammar: aburo)
| program _ |> std/io:print.ln("PASS-NARROW C-006 actual=accept expected=accept-sibling-items")
| parse-error { line, col, expected, found } |> std/io:print.ln("RED C-006 actual=refuse expected=accept-sibling-items at={{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")

std/parser:parse("produce()\n| done _ |> consume()", grammar: aburo)
| program _ |> std/io:print.ln("PASS-NARROW C-007 actual=accept expected=accept-leading-arm-same-item")
| parse-error { line, col, expected, found } |> std/io:print.ln("RED C-007 actual=refuse expected=accept-leading-arm-same-item at={{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")

std/parser:parse("produce(): p |>\nconsume()", grammar: aburo)
| session _ |> std/io:print.ln("PASS-NARROW C-012 actual=accept-partial-plus-sibling expected=accept-partial-plus-sibling")
| parse-error { line, col, expected, found } |> std/io:print.ln("RED C-012 actual=refuse expected=accept-partial-plus-sibling at={{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")

std/parser:parse("produce(): p |>", grammar: aburo)
| program _ |> std/io:print.ln("RED C-020 actual=accept expected=refuse-incomplete")
| parse-error { line, col, expected, found } |> std/io:print.ln("PASS-NARROW C-020 actual=refuse expected=refuse-incomplete at={{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")

std/parser:parse("produce(): p |>", grammar: aburo)
| session _ |> std/io:print.ln("PASS-NARROW C-021 actual=accept expected=accept-partial-boundary")
| parse-error { line, col, expected, found } |> std/io:print.ln("RED C-021 actual=refuse expected=accept-partial-boundary at={{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")

std/parser:parse("produce()\n| branch binding |> use(a: binding.a)", grammar: aburo)
| program _ |> std/io:print.ln("PASS-NARROW C-034 actual=accept expected=accept-whole-payload-field-access")
| parse-error { line, col, expected, found } |> std/io:print.ln("RED C-034 actual=refuse expected=accept-whole-payload-field-access at={{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")

std/parser:parse("produce()\n| branch { a, b } |> use()", grammar: aburo)
| program _ |> std/io:print.ln("RED C-035 actual=accept expected=refuse-destructuring-punning")
| parse-error { line, col, expected, found } |> std/io:print.ln("PASS-NARROW C-035 actual=refuse expected=refuse-destructuring-punning at={{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")

// X-001 is an itemization oracle, not a strict whole-input recognition oracle.
// The independent itemizer must keep the trailing-pipe item partial while still
// itemizing the following sibling invocation.
std/io:print.ln("X-001 mode=partial")
aburo/itemizer:itemize(source: "produce(): p |>\nconsume()", mode: 0)

std/io:print.ln("OPEN C-041 actual=undecided expected=spec-open/undecided probe=flat-single-line-mixed-protocol-not-parsed")

std/parser:parse("for(1..N)\n! each i |> print(i)\n| done |> finish()", grammar: aburo)
| program _ |> std/io:print.ln("PASS-NARROW C-042 actual=accept expected=accept-canonical-mixed-protocol")
| parse-error { line, col, expected, found } |> std/io:print.ln("RED C-042 actual=refuse expected=accept-canonical-mixed-protocol at={{ line:d }}:{{ col:d }} expected={{ expected:s }} found={{ found:s }}")
