// L02-CAPTURE-REFUSAL — red-first oracle for the two static composition
// refusals pinned in SPELLING-PROPOSALS.md L02: unqualified capture writes
// (CAP-SPELL-004, C-057) and capture root collisions (CAP-SPELL-005, C-061).
// Both are lowering-originated composition refusals per the
// evaluator-state-arithmetic design Q6: they are detectable without
// execution, so they never reach the evaluator as failure rows.
//
// Compile-time absence of the L02/L03 lowering row surface is the red class
// while the implementation is missing; expects must not be weakened.
//~ run
//~ expect: PASS CAPR-001 unqualified-write-refusal refusalcount=1 writecount=0
//~ expect: PASS CAPR-002 qualified-write-not-refused refusalcount=0 writecount=1
//~ expect: PASS CAPR-003 root-collision-refusal refusalcount=1

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

aburo/lowering:lower(source: "capture(acc) {\n    count: 0\n}\n\ncaptured {\n    count: 1\n}\n", mode: 0): l
|> if(l.refusalcount == 1 and l.writecount == 0)
    | then |> std/io:print.ln("PASS CAPR-001 unqualified-write-refusal refusalcount=1 writecount=0")
    | else |> std/io:print.ln("RED CAPR-001 unqualified-write-not-refused")

aburo/lowering:lower(source: "capture(acc) {\n    count: 0\n}\n\ncaptured {\n    acc.count: 1\n}\n", mode: 0): l
|> if(l.refusalcount == 0 and l.writecount == 1)
    | then |> std/io:print.ln("PASS CAPR-002 qualified-write-not-refused refusalcount=0 writecount=1")
    | else |> std/io:print.ln("RED CAPR-002 qualified-write-wrongly-refused")

aburo/lowering:lower(source: "capture(acc) {\n    count: 0\n}\ncapture(acc) {\n    other: 1\n}\n", mode: 0): l
|> if(l.refusalcount == 1)
    | then |> std/io:print.ln("PASS CAPR-003 root-collision-refusal refusalcount=1")
    | else |> std/io:print.ln("RED CAPR-003 root-collision-not-refused")
