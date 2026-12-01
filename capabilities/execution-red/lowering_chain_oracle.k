// LOWERING-CHAIN — execution-red oracle for the lowering/execution-input seam
// of tracer vertical 003, `produce(): p |> consume(value: p)`.
//
// Question pressured: does lowering normalize parse evidence into executable
// schedule evidence — ordered invocation nodes, result dispositions, typed
// argument edges, structural reference resolution, exact provenance — without
// evaluating, without dispatching, and without reparsing?
//
// This oracle is written against the PROPOSED surface `src/lowering.k`
// documented in lowering-surface-proposal.md. No such module exists today:
// the red measured by this file is compile-time absence (KORU002 module not
// found), classified as MISSING IMPLEMENTATION. The expects below are the
// semantic contract an implementation will be scored against; they must not
// be weakened to make the board green. Compile-time absence and semantic
// wrongness are separate red classes by construction: while the module is
// absent the file cannot compile at all, so no semantic claim is scored.
//
// Byte layout of the tracer:
//   produce=0..7  ()=7..9  bindsep=9..11  introduction p=11..12
//   pipe=12..16   consume=16..23  (=23..24  value=24..29  sep=29..31
//   reference p=31..32  )=32..33
//
// The golden record these expects pin is carried executable in
// lowering_exact_shape_control.k. Key rulings encoded:
//   * introduction 11..12 is NOT a reference; reference 31..32 is NOT an
//     introduction — resolution must join them, never confuse them;
//   * explicit `: p` is the sole runtime binding for the producer; the
//     bridge-owned result record/reference is downstream evidence, not lowering's;
//   * the unbound terminal consumer introduces no runtime binding in
//     complete-program mode; bridge result memory and opaque references are
//     downstream evidence (SPEC §3.1). Whether an unbound non-void terminal
//     result is admitted or refused is contract/validation pressure lowering
//     never owns — the binding kind is structural fact, refined at dispatch;
//   * resolution is the STRUCTURAL edge to the introducing invocation row
//     and its introduction span — never a value, a bridge reference, or a
//     minted name, none of which exist at this seam;
//   * separator/trivia spans (29..31) survive lowering as provenance per
//     SPEC §15.0 — execution input is not a shredder;
//   * no reparsing: lowering consumes parse-seam evidence and never
//     byte-scans source interiors nor invokes the grammar itself. Output
//     rows cannot machine-prove the means; the input discipline is pinned
//     architecturally in lowering-surface-proposal.md and enforced by review.
//~ run
//~ expect: PASS LOWER-001 schedule-nodes=2 ordered produce@0..7-step0 consume@16..23-step1 edge=row0-to-row1
//~ expect: PASS LOWER-002 producer-alias=p@11..12 binding-kind=explicit-alias
//~ expect: PASS LOWER-003 consumer-terminal-binding=absent-no-runtime-mint pipe=terminal alias=absent
//~ expect: PASS LOWER-004 argument-field=value@24..29 reference=p@31..32 resolved-to-introduction@11..12-invocation0
//~ expect: PASS LOWER-005 provenance-exact call-spans=0..9,16..33 separator@29..31 refusalcount=0
//~ expect: PASS LOWER-006 unbound-chain-refusal refusalcount=1 nodecount=0 argcount=0

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

// LOWER-001 — two ordered invocation schedule nodes: row 0 producer step 0,
// row 1 consumer step 1, both owned by item 0, with the chain edge from row 0
// into row 1 and exact verb provenance.
aburo/lowering:lower(source: "produce(): p |> consume(value: p)", mode: 0): l
|> if(l.nodecount == 2 and l.nodeitems[0] == 0 and l.nodeitems[1] == 0 and l.nodesteps[0] == 0 and l.nodesteps[1] == 1 and l.nodeverbstarts[0] == 0 and l.nodeverbends[0] == 7 and l.nodeverbstarts[1] == 16 and l.nodeverbends[1] == 23 and l.nodeedgefrom[0] == -1 and l.nodeedgefrom[1] == 0)
    | then |> std/io:print.ln("PASS LOWER-001 schedule-nodes=2 ordered produce@0..7-step0 consume@16..23-step1 edge=row0-to-row1")
    | else |> std/io:print.ln("RED LOWER-001 wrong-ordered-schedule-evidence")

// LOWER-002 — the explicit alias introduction p@11..12 is carried exactly:
// binding kind 1 (explicit alias), never a minted name at this seam.
aburo/lowering:lower(source: "produce(): p |> consume(value: p)", mode: 0): l
|> if(l.nodealiasstarts[0] == 11 and l.nodealiasends[0] == 12 and l.nodebindingkinds[0] == 1)
    | then |> std/io:print.ln("PASS LOWER-002 producer-alias=p@11..12 binding-kind=explicit-alias")
    | else |> std/io:print.ln("RED LOWER-002 producer-alias-or-binding-kind-wrong")

// LOWER-003 — the unbound terminal consumer carries binding kind 0 (no
// explicit runtime binding; no automatic semantic mint in complete-program
// mode), no alias, and its result crosses no pipe; the producer's does.
aburo/lowering:lower(source: "produce(): p |> consume(value: p)", mode: 0): l
|> if(l.nodealiasstarts[1] == -1 and l.nodealiasends[1] == -1 and l.nodebindingkinds[1] == 0 and l.nodepipes[1] == 0 and l.nodepipes[0] == 1)
    | then |> std/io:print.ln("PASS LOWER-003 consumer-terminal-binding=absent-no-runtime-mint pipe=terminal alias=absent")
    | else |> std/io:print.ln("RED LOWER-003 terminal-binding-kind-wrong")

// LOWER-004 — the named field value types as one argument on consumer row 1:
// label value@24..29, kind binding-reference, reference p@31..32, resolved
// structurally to introducing invocation row 0 whose introduction span is
// 11..12 — the resolution edge joins reference to introduction and never
// confuses the two occurrences.
aburo/lowering:lower(source: "produce(): p |> consume(value: p)", mode: 0): l
|> if(l.argcount == 1 and l.argnodes[0] == 1 and l.arglabelstarts[0] == 24 and l.arglabelends[0] == 29 and l.argvaluekinds[0] == 1 and l.argvaluestarts[0] == 31 and l.argvalueends[0] == 32 and l.argresolveinvocations[0] == 0 and l.argresolvestarts[0] == 11 and l.argresolveends[0] == 12)
    | then |> std/io:print.ln("PASS LOWER-004 argument-field=value@24..29 reference=p@31..32 resolved-to-introduction@11..12-invocation0")
    | else |> std/io:print.ln("RED LOWER-004 argument-edge-or-resolution-wrong")

// LOWER-005 — exact provenance survives lowering: call spans, and the
// argument separator/trivia citation 29..31 required by SPEC §15.0; the legal
// composition originates no refusal.
aburo/lowering:lower(source: "produce(): p |> consume(value: p)", mode: 0): l
|> if(l.nodecallstarts[0] == 0 and l.nodecallends[0] == 9 and l.nodecallstarts[1] == 16 and l.nodecallends[1] == 33 and l.argsepstarts[0] == 29 and l.argsepends[0] == 31 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS LOWER-005 provenance-exact call-spans=0..9,16..33 separator@29..31 refusalcount=0")
    | else |> std/io:print.ln("RED LOWER-005 provenance-dropped-or-wrong")

// LOWER-006 — the ruled illegal unbound chain `produce() |> consume(value: p)`
// is a lowering-originated composition refusal: no executable schedule nodes
// and no typed arguments cross, because hidden dataflow may not run. The
// conservative reading pinned here is that the illegal composition yields an
// empty schedule for the item; whether the producer may still schedule as a
// bare item is spec-open and deliberately not pinned.
aburo/lowering:lower(source: "produce() |> consume(value: p)", mode: 0): l
|> if(l.refusalcount == 1 and l.nodecount == 0 and l.argcount == 0)
    | then |> std/io:print.ln("PASS LOWER-006 unbound-chain-refusal refusalcount=1 nodecount=0 argcount=0")
    | else |> std/io:print.ln("RED LOWER-006 unbound-chain-not-refused")
