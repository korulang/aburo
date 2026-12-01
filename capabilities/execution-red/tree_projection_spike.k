// TREE-PROJ — smallest executable proof that pure Koru can consume the
// std/parser parse tree structurally for tracer vertical 003's typed argument
// protocol. No byte-level argument reparsing: every assertion below reads
// node tag/text/start/end through kids topology.
//~ run
//~ expect: PASS TREE-PROJ-001 arglabel=value@24..29 argsep=:@29..31 argref=p@31..32 tree-tags
//~ expect: PASS TREE-PROJ-002 argnest=other-verb(p)@15..28 tree-tag

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/itemizer
import std/parser
import std/io

// The tracer's consumer call is invocation -> tail -> call -> callargs.
// Ordered child structure types the interior as exactly
// arglabel/argsep/argref, with spans distinct from the producer binding at
// 11..12.
std/parser:parse("produce(): p |> consume(value: p)", grammar: aburo-line)
| value v |> if(v.kids.len == 1 and v.kids[0].tag == "invocation" and v.kids[0].kids.len == 4 and v.kids[0].kids[3].tag == "tail" and v.kids[0].kids[3].kids.len == 2 and v.kids[0].kids[3].kids[1].tag == "call" and v.kids[0].kids[3].kids[1].kids.len == 2 and v.kids[0].kids[3].kids[1].kids[1].tag == "callargs" and v.kids[0].kids[3].kids[1].kids[1].kids.len == 3 and v.kids[0].kids[3].kids[1].kids[1].kids[0].tag == "arglabel" and v.kids[0].kids[3].kids[1].kids[1].kids[0].start == 24 and v.kids[0].kids[3].kids[1].kids[1].kids[0].end == 29 and v.kids[0].kids[3].kids[1].kids[1].kids[1].tag == "argsep" and v.kids[0].kids[3].kids[1].kids[1].kids[1].start == 29 and v.kids[0].kids[3].kids[1].kids[1].kids[1].end == 31 and v.kids[0].kids[3].kids[1].kids[1].kids[2].tag == "argref" and v.kids[0].kids[3].kids[1].kids[1].kids[2].start == 31 and v.kids[0].kids[3].kids[1].kids[1].kids[2].end == 32 and v.kids[0].kids[3].kids[1].kids[1].kids[2].text == "p")
    | then |> std/io:print.ln("PASS TREE-PROJ-001 arglabel=value@24..29 argsep=:@29..31 argref=p@31..32 tree-tags")
    | else |> std/io:print.ln("RED TREE-PROJ-001 typed-argument-tags-or-spans-absent")
| parse-error { pos } |> std/io:print.ln("RED TREE-PROJ-001 parse-error pos={{ pos:d }}")

// The ruled-illegal nested invocation is grammatical evidence, not noise:
// the third typed interior child is tagged argnest through tree structure.
std/parser:parse("consume(value: other-verb(p))", grammar: aburo-line)
| value v |> if(v.kids.len == 1 and v.kids[0].tag == "invocation" and v.kids[0].kids.len == 1 and v.kids[0].kids[0].tag == "call" and v.kids[0].kids[0].kids.len == 2 and v.kids[0].kids[0].kids[1].tag == "callargs" and v.kids[0].kids[0].kids[1].kids.len == 3 and v.kids[0].kids[0].kids[1].kids[0].tag == "arglabel" and v.kids[0].kids[0].kids[1].kids[1].tag == "argsep" and v.kids[0].kids[0].kids[1].kids[2].tag == "argnest" and v.kids[0].kids[0].kids[1].kids[2].start == 15 and v.kids[0].kids[0].kids[1].kids[2].end == 28)
    | then |> std/io:print.ln("PASS TREE-PROJ-002 argnest=other-verb(p)@15..28 tree-tag")
    | else |> std/io:print.ln("RED TREE-PROJ-002 argnest-tag-or-span-absent")
| parse-error { pos } |> std/io:print.ln("RED TREE-PROJ-002 parse-error pos={{ pos:d }}")
