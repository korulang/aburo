// EXEC-ARG — execution-red oracle slice for tracer vertical 003,
// `produce(): p |> consume(value: p)`, strict-parse seam.
//
// Question pressured: does parse evidence expose the RULED typed argument
// protocol nodes (SPEC §10.1) — named field label, binding reference,
// separator/trivia citations — with exact source-global provenance, so that
// lowering can build typed execution input without reparsing?
//
// The grammar below is copied verbatim from src/itemizer.k so the probe
// measures the shipped grammar, not a hoped one. Byte layout of the tracer:
//   produce=0..7  ()=7..9  bindsep=9..11  introduction p=11..12
//   pipe=12..16   consume=16..23  (=23..24  value=24..29  sep=29..31
//   reference p=31..32  )=32..33
//
// The CONTROL expect is green today and pins probe validity only: navigation,
// the outer flat argument span, and the binding-introduction node. Every
// TYPED-ARG expect is red until the strict grammar types the argument
// interior. Orderedness of kids is a documented tree property (pinned by
// semantic-parse-red SEMANTIC-003), so the field label — if typed — must be
// the first interior child of the argument and the reference must be the
// last: no interior node ordering is invented here. Contiguity between
// adjacent interior nodes is not verified; when the argument-grammar ruling
// lands this oracle tightens rather than invents.
//~ run
//~ expect: PASS EXEC-ARG-CONTROL arg=value: p@24..32 verb=consume@16..23 introduction=p@11..12 pipe=12..16
//~ expect: PASS EXEC-ARG-001 field-label=value@24..29
//~ expect: PASS EXEC-ARG-002 binding-reference=p@31..32 distinct-from-introduction=11..12
//~ expect: PASS EXEC-ARG-003 provenance-join reference-inside-argument@24..32-inside-consumer-call@16..33
//~ expect: PASS EXEC-ARG-004 separator-trivia-cited@29..31 lossless-interior-tiling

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

// CONTROL — navigation validity. The consumer call's argument node exists as
// one flat evidence unit at exactly 24..32 spelling `value: p`, the verb is
// consume@16..23, the pipe trivia is already explicit at 12..16, and the
// binding introduction is a distinct node at 11..12. This expect must stay
// green under any honest implementation: the outer argument span and the
// introduction are stable truths of this source.
std/parser:parse("produce(): p |> consume(value: p)", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].tag == "invocation" and kids[0].kids.len == 4 and kids[0].kids[2].tag == "binding" and kids[0].kids[2].text == "p" and kids[0].kids[2].start == 11 and kids[0].kids[2].end == 12 and kids[0].kids[3].tag == "tail" and kids[0].kids[3].kids.len == 2 and kids[0].kids[3].kids[0].tag == "pipe" and kids[0].kids[3].kids[0].start == 12 and kids[0].kids[3].kids[0].end == 16 and kids[0].kids[3].kids[1].tag == "call" and kids[0].kids[3].kids[1].start == 16 and kids[0].kids[3].kids[1].end == 33 and kids[0].kids[3].kids[1].kids.len == 2 and kids[0].kids[3].kids[1].kids[0].text == "consume" and kids[0].kids[3].kids[1].kids[0].start == 16 and kids[0].kids[3].kids[1].kids[0].end == 23 and kids[0].kids[3].kids[1].kids[1].start == 24 and kids[0].kids[3].kids[1].kids[1].end == 32 and kids[0].kids[3].kids[1].kids[1].text == "value: p")
    | then |> std/io:print.ln("PASS EXEC-ARG-CONTROL arg=value: p@24..32 verb=consume@16..23 introduction=p@11..12 pipe=12..16")
    | else |> std/io:print.ln("RED EXEC-ARG-CONTROL navigation-or-outer-evidence-broken render={{ render:s }}")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED EXEC-ARG-CONTROL parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")

// EXEC-ARG-001 — field label. The named field's label bytes `value` at
// exactly 24..29 must be a typed interior node. Orderedness puts it first.
// Measured today: the argument interior is one flat leaf covering 24..32, so
// kids[0] spans the whole argument and this is red.
std/parser:parse("produce(): p |> consume(value: p)", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].kids.len == 4 and kids[0].kids[3].kids.len == 2 and kids[0].kids[3].kids[1].kids.len == 2 and kids[0].kids[3].kids[1].kids[1].kids.len >= 2 and kids[0].kids[3].kids[1].kids[1].kids[0].start == 24 and kids[0].kids[3].kids[1].kids[1].kids[0].end == 29 and kids[0].kids[3].kids[1].kids[1].kids[0].text == "value")
    | then |> std/io:print.ln("PASS EXEC-ARG-001 field-label=value@24..29")
    | else |> std/io:print.ln("RED EXEC-ARG-001 no-typed-field-label interior-is-flat-leaf@24..32 expected=value@24..29")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED EXEC-ARG-001 parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")

// EXEC-ARG-002 — binding reference. The bytes `p` at exactly 31..32 inside
// the argument are the first binding REFERENCE of this vertical; they must be
// a typed interior node distinct from the binding introduction at 11..12.
// Orderedness puts the reference last. len >= 2 additionally guarantees the
// reference is not the same node as the label. Measured today: no node
// carries 31..32 anywhere in the tree; the byte is inseparable from flat
// text, so lowering cannot resolve it without forbidden reparsing.
std/parser:parse("produce(): p |> consume(value: p)", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].kids.len == 4 and kids[0].kids[3].kids.len == 2 and kids[0].kids[3].kids[1].kids.len == 2 and kids[0].kids[3].kids[1].kids[1].kids.len >= 2 and kids[0].kids[3].kids[1].kids[1].kids[kids[0].kids[3].kids[1].kids[1].kids.len - 1].start == 31 and kids[0].kids[3].kids[1].kids[1].kids[kids[0].kids[3].kids[1].kids[1].kids.len - 1].end == 32 and kids[0].kids[3].kids[1].kids[1].kids[kids[0].kids[3].kids[1].kids[1].kids.len - 1].text == "p" and kids[0].kids[2].start == 11 and kids[0].kids[2].end == 12)
    | then |> std/io:print.ln("PASS EXEC-ARG-002 binding-reference=p@31..32 distinct-from-introduction=11..12")
    | else |> std/io:print.ln("RED EXEC-ARG-002 no-typed-binding-reference reference-bytes-inseparable-from-flat-argument expected=p@31..32 distinct-from-introduction@11..12")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED EXEC-ARG-002 parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")

// EXEC-ARG-003 — outer argument provenance join. The typed reference node
// must sit INSIDE the argument node at 24..32, itself interior to the
// consumer call at 16..33, so lowering can join reference -> argument ->
// invocation row without reparsing. This is the provenance chain §15.0
// requires surgical transformation to cite. Red today because the chain's
// first link — the typed reference — does not exist.
std/parser:parse("produce(): p |> consume(value: p)", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].kids.len == 4 and kids[0].kids[3].kids.len == 2 and kids[0].kids[3].kids[1].kids.len == 2 and kids[0].kids[3].kids[1].start == 16 and kids[0].kids[3].kids[1].end == 33 and kids[0].kids[3].kids[1].kids[1].start == 24 and kids[0].kids[3].kids[1].kids[1].end == 32 and kids[0].kids[3].kids[1].kids[1].kids.len >= 2 and kids[0].kids[3].kids[1].kids[1].kids[kids[0].kids[3].kids[1].kids[1].kids.len - 1].start == 31 and kids[0].kids[3].kids[1].kids[1].kids[kids[0].kids[3].kids[1].kids[1].kids.len - 1].end == 32)
    | then |> std/io:print.ln("PASS EXEC-ARG-003 provenance-join reference-inside-argument@24..32-inside-consumer-call@16..33")
    | else |> std/io:print.ln("RED EXEC-ARG-003 no-provenance-join flat-argument@24..32-has-no-typed-interior reference-uncitable")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED EXEC-ARG-003 parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")

// EXEC-ARG-004 — separator/trivia citation and losslessness. The bytes
// 29..31 (`: ` separating label from value) must be cited by interior
// evidence, and the interior children must tile the whole argument span:
// first child starts at 24, last child ends at 32, middle evidence covers
// 29..31. Adjacency contiguity is not fully verified (oracle tightens when
// the representation ruling lands). Red today: nothing cites 29..31; the
// bytes survive only inside immutable source, uncited — exactly the §15.0
// pressure this vertical exists to apply.
std/parser:parse("produce(): p |> consume(value: p)", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].kids.len == 4 and kids[0].kids[3].kids.len == 2 and kids[0].kids[3].kids[1].kids.len == 2 and kids[0].kids[3].kids[1].kids[1].kids.len >= 3 and kids[0].kids[3].kids[1].kids[1].kids[0].start == 24 and kids[0].kids[3].kids[1].kids[1].kids[kids[0].kids[3].kids[1].kids[1].kids.len - 1].end == 32 and kids[0].kids[3].kids[1].kids[1].kids[1].start == 29 and kids[0].kids[3].kids[1].kids[1].kids[kids[0].kids[3].kids[1].kids[1].kids.len - 2].end == 31)
    | then |> std/io:print.ln("PASS EXEC-ARG-004 separator-trivia-cited@29..31 lossless-interior-tiling")
    | else |> std/io:print.ln("RED EXEC-ARG-004 separator-trivia-uncited bytes-29..31-survive-only-in-immutable-source-no-evidence-citation")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED EXEC-ARG-004 parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")
