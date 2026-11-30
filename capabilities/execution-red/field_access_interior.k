// EXEC-ACCESS — execution-red oracle slice for typed field access in the
// argument protocol, tracer shape `produce(): p |> consume(value: p.floor)`.
//
// Question pressured: is field access through a binding (SPEC §4.3, §10.1 —
// `payload.floor` is an initial typed protocol node) accepted and typed as
// first-class parse evidence with exact source-global provenance — the
// binding reference distinct from the access path, the dot cited as
// punctuation, each field segment its own node — rather than surviving only
// as unparseable flat text?
//
// The grammar below is copied verbatim from src/itemizer.k so the probe
// measures the shipped grammar, not a hoped one. Byte layout of the tracer:
//   produce=0..7  ()=7..9  bindsep=9..11  introduction p=11..12
//   pipe=12..16   consume=16..23  (=23..24  value=24..29  sep=29..31
//   reference p=31..32  dot=32..33  field floor=33..38  )=38..39
//
// CONTROL pins acceptance and outer structure only; it must stay green under
// any honest implementation. The ACCESS expects pin the typed interior:
// orderedness puts the reference first inside the access node and the field
// segment last, with the dot cited between them — the same separator/trivia
// philosophy already pinned for bindsep/pipe/argsep, invented here only for
// the access interior because no prior oracle covered it.
//~ run
//~ expect: PASS EXEC-ACCESS-CONTROL accept consume-call@16..39 arg@24..38 introduction=p@11..12
//~ expect: PASS EXEC-ACCESS-001 typed-access-node@31..38-inside-argument@24..38
//~ expect: PASS EXEC-ACCESS-002 binding-reference=p@31..32-first-inside-access distinct-from-introduction=11..12
//~ expect: PASS EXEC-ACCESS-003 dot-cited@32..33 field-segment=floor@33..38 lossless-access-tiling
//~ expect: PASS EXEC-ACCESS-004 plain-reference-still-distinct no-access-node-for value=p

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

// CONTROL — acceptance and outer structure. The consumer call spans 16..39,
// the argument node covers exactly 24..38 spelling `value: p.floor`, the
// binding introduction is p@11..12. Stable truths of this source.
std/parser:parse("produce(): p |> consume(value: p.floor)", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].tag == "invocation" and kids[0].kids.len == 4 and kids[0].kids[2].tag == "binding" and kids[0].kids[2].text == "p" and kids[0].kids[2].start == 11 and kids[0].kids[2].end == 12 and kids[0].kids[3].kids.len == 2 and kids[0].kids[3].kids[1].tag == "call" and kids[0].kids[3].kids[1].start == 16 and kids[0].kids[3].kids[1].end == 39 and kids[0].kids[3].kids[1].kids.len == 2 and kids[0].kids[3].kids[1].kids[1].start == 24 and kids[0].kids[3].kids[1].kids[1].end == 38 and kids[0].kids[3].kids[1].kids[1].text == "value: p.floor")
    | then |> std/io:print.ln("PASS EXEC-ACCESS-CONTROL accept consume-call@16..39 arg@24..38 introduction=p@11..12")
    | else |> std/io:print.ln("RED EXEC-ACCESS-CONTROL field-access-refused-or-outer-evidence-broken render={{ render:s }}")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED EXEC-ACCESS-CONTROL parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")

// EXEC-ACCESS-001 — typed access node. The bytes 31..38 (`p.floor`) must be
// one typed interior node inside the argument, positioned after label and
// separator — not flat text and not a bare reference swallowing the path.
std/parser:parse("produce(): p |> consume(value: p.floor)", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].kids.len == 4 and kids[0].kids[3].kids.len == 2 and kids[0].kids[3].kids[1].kids.len == 2 and kids[0].kids[3].kids[1].kids[1].kids.len == 3 and kids[0].kids[3].kids[1].kids[1].kids[0].start == 24 and kids[0].kids[3].kids[1].kids[1].kids[0].end == 29 and kids[0].kids[3].kids[1].kids[1].kids[1].start == 29 and kids[0].kids[3].kids[1].kids[1].kids[1].end == 31 and kids[0].kids[3].kids[1].kids[1].kids[2].start == 31 and kids[0].kids[3].kids[1].kids[1].kids[2].end == 38 and kids[0].kids[3].kids[1].kids[1].kids[2].text == "p.floor")
    | then |> std/io:print.ln("PASS EXEC-ACCESS-001 typed-access-node@31..38-inside-argument@24..38")
    | else |> std/io:print.ln("RED EXEC-ACCESS-001 no-typed-access-node expected=p.floor@31..38-as-third-interior-child")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED EXEC-ACCESS-001 parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")

// EXEC-ACCESS-002 — the reference inside the access. The bytes `p` at 31..32
// are a binding REFERENCE, the first interior child of the access node,
// distinct from the introduction at 11..12. Lowering resolves the reference;
// the access path applies to what it denotes — confusing those two node
// kinds is the architectural error this vertical exists to prevent.
std/parser:parse("produce(): p |> consume(value: p.floor)", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].kids.len == 4 and kids[0].kids[3].kids.len == 2 and kids[0].kids[3].kids[1].kids.len == 2 and kids[0].kids[3].kids[1].kids[1].kids.len == 3 and kids[0].kids[3].kids[1].kids[1].kids[2].kids.len >= 3 and kids[0].kids[3].kids[1].kids[1].kids[2].kids[0].start == 31 and kids[0].kids[3].kids[1].kids[1].kids[2].kids[0].end == 32 and kids[0].kids[3].kids[1].kids[1].kids[2].kids[0].text == "p" and kids[0].kids[2].start == 11 and kids[0].kids[2].end == 12)
    | then |> std/io:print.ln("PASS EXEC-ACCESS-002 binding-reference=p@31..32-first-inside-access distinct-from-introduction=11..12")
    | else |> std/io:print.ln("RED EXEC-ACCESS-002 reference-inside-access-untyped expected=p@31..32-as-first-access-child")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED EXEC-ACCESS-002 parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")

// EXEC-ACCESS-003 — dot citation, field segment, lossless tiling. The dot at
// exactly 32..33 must be cited as punctuation evidence, the field segment
// `floor` at exactly 33..38 must be a typed node, and the access interior
// must tile losslessly: reference 31..32, dot 32..33, field 33..38.
std/parser:parse("produce(): p |> consume(value: p.floor)", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].kids.len == 4 and kids[0].kids[3].kids.len == 2 and kids[0].kids[3].kids[1].kids.len == 2 and kids[0].kids[3].kids[1].kids[1].kids.len == 3 and kids[0].kids[3].kids[1].kids[1].kids[2].kids.len == 3 and kids[0].kids[3].kids[1].kids[1].kids[2].kids[0].start == 31 and kids[0].kids[3].kids[1].kids[1].kids[2].kids[0].end == 32 and kids[0].kids[3].kids[1].kids[1].kids[2].kids[1].start == 32 and kids[0].kids[3].kids[1].kids[1].kids[2].kids[1].end == 33 and kids[0].kids[3].kids[1].kids[1].kids[2].kids[1].text == "." and kids[0].kids[3].kids[1].kids[1].kids[2].kids[2].start == 33 and kids[0].kids[3].kids[1].kids[1].kids[2].kids[2].end == 38 and kids[0].kids[3].kids[1].kids[1].kids[2].kids[2].text == "floor")
    | then |> std/io:print.ln("PASS EXEC-ACCESS-003 dot-cited@32..33 field-segment=floor@33..38 lossless-access-tiling")
    | else |> std/io:print.ln("RED EXEC-ACCESS-003 dot-or-field-uncited expected=dot@32..33-and-floor@33..38-tiled-losslessly")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED EXEC-ACCESS-003 parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")

// EXEC-ACCESS-004 — plain reference stays distinct. In `consume(value: p)`
// the reference must NOT grow an access node: the third interior child is
// exactly the reference p@31..32 with no dot. This pins the recognition
// boundary between the two typed node kinds.
std/parser:parse("produce(): p |> consume(value: p)", grammar: aburo-line)
| value { render, kids } |> if(kids.len == 1 and kids[0].kids.len == 4 and kids[0].kids[3].kids.len == 2 and kids[0].kids[3].kids[1].kids.len == 2 and kids[0].kids[3].kids[1].kids[1].kids.len == 3 and kids[0].kids[3].kids[1].kids[1].kids[2].start == 31 and kids[0].kids[3].kids[1].kids[1].kids[2].end == 32 and kids[0].kids[3].kids[1].kids[1].kids[2].text == "p" and kids[0].kids[3].kids[1].kids[1].kids[2].kids.len == 1)
    | then |> std/io:print.ln("PASS EXEC-ACCESS-004 plain-reference-still-distinct no-access-node-for value=p")
    | else |> std/io:print.ln("RED EXEC-ACCESS-004 plain-reference-misshapen expected=bare-reference-node@31..32-no-access-wrapper")
| parse-error { line, col, pos, expected, found } |> std/io:print.ln("RED EXEC-ACCESS-004 parse-error {{ line:d }}:{{ col:d }} pos={{ pos:d }} expected={{ expected:s }} found={{ found:s }}")
