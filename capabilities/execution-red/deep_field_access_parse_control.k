// DEEP-FA-PARSE-CONTROL — seam-attribution control for the depth-2+
// structural-carriage oracles. Green at pinning: it proves the parse seam
// already supplies the normalized owner+ordinal+span+overflow evidence the
// lowering and evaluator reds consume. It also proves the rekey probes are
// discriminating at their input seam: a dropped first item's access rows are
// owned by parse argument row 0 while the surviving second item's rows are
// owned by parse argument row 1, so a downstream copy that fails to rekey is
// measurably wrong rather than merely incomplete.
//
// Structural evidence only. This control pins no selection, value semantics,
// contract typing, custody, or bridge behavior.
//~ run
//~ expect: PASS DEEP-FA-PARSE-CONTROL-001 depth2-input-present owner=arg0 ordinals=0,1 floor@33..38 x@39..40 overflow=0
//~ expect: PASS DEEP-FA-PARSE-CONTROL-002 rekey-input-discriminates dropped-owner0 surviving-owner1 scan-ordered
//~ expect: PASS DEEP-FA-PARSE-CONTROL-003 evaluator-rekey-input-discriminates surviving-owner1 floor@71..76 x@77..78
//~ expect: PASS DEEP-FA-PARSE-CONTROL-004 overflow-input-explicit count=65 overflow=1 row63-ordinal63@159..160
//~ expect: PASS DEEP-FA-PARSE-CONTROL-005 plain-reference-input-boundary segmentcount=0 overflow=0

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/parse_api
import std/io

// DEEP-FA-PARSE-CONTROL-001 — the depth-2 tracer input is complete before
// lowering: two scan-ordered rows, exact ordinals/spans, owner argument row 0.
aburo/parse_api:parse(source: "produce(): p |> consume(value: p.floor.x)", mode: 0): p
|> if(p.argumentcount == 1 and p.argumentfieldsegmentcount == 2 and p.argumentfieldsegmentoverflow == 0 and p.argumentfieldsegmentarguments[0] == 0 and p.argumentfieldsegmentordinals[0] == 0 and p.argumentfieldsegmentstarts[0] == 33 and p.argumentfieldsegmentends[0] == 38 and p.argumentfieldsegmentarguments[1] == 0 and p.argumentfieldsegmentordinals[1] == 1 and p.argumentfieldsegmentstarts[1] == 39 and p.argumentfieldsegmentends[1] == 40)
    | then |> std/io:print.ln("PASS DEEP-FA-PARSE-CONTROL-001 depth2-input-present owner=arg0 ordinals=0,1 floor@33..38 x@39..40 overflow=0")
    | else |> std/io:print.ln("RED DEEP-FA-PARSE-CONTROL-001 depth2-parse-input-missing-or-wrong")

// DEEP-FA-PARSE-CONTROL-002 — the lowering rekey probe is discriminating at
// parse input: the first item (later lowering-refused as an unbound chain)
// owns rows through parse argument row 0 at x@30..31/y@32..33, while the
// surviving second item owns rows through parse argument row 1 at
// floor@68..73/x@74..75. Lowering must compact and rekey that second owner to
// lowering argument row 0; copying parse owner row 1 is exactly wrong.
aburo/parse_api:parse(source: "produce() |> consume(value: p.x.y)\nproduce(): p |> consume(value: p.floor.x)", mode: 0): p
|> if(p.argumentcount == 2 and p.argumentfieldsegmentcount == 4 and p.argumentfieldsegmentoverflow == 0 and p.argumentfieldsegmentarguments[0] == 0 and p.argumentfieldsegmentordinals[0] == 0 and p.argumentfieldsegmentstarts[0] == 30 and p.argumentfieldsegmentends[0] == 31 and p.argumentfieldsegmentarguments[1] == 0 and p.argumentfieldsegmentordinals[1] == 1 and p.argumentfieldsegmentstarts[1] == 32 and p.argumentfieldsegmentends[1] == 33 and p.argumentfieldsegmentarguments[2] == 1 and p.argumentfieldsegmentordinals[2] == 0 and p.argumentfieldsegmentstarts[2] == 68 and p.argumentfieldsegmentends[2] == 73 and p.argumentfieldsegmentarguments[3] == 1 and p.argumentfieldsegmentordinals[3] == 1 and p.argumentfieldsegmentstarts[3] == 74 and p.argumentfieldsegmentends[3] == 75)
    | then |> std/io:print.ln("PASS DEEP-FA-PARSE-CONTROL-002 rekey-input-discriminates dropped-owner0 surviving-owner1 scan-ordered")
    | else |> std/io:print.ln("RED DEEP-FA-PARSE-CONTROL-002 rekey-input-not-discriminating")

// DEEP-FA-PARSE-CONTROL-003 — the evaluator rekey probe is discriminating at
// parse input. The first item's unresolved q access owns parse argument row 0;
// the surviving second item's access owns parse argument row 1 at
// floor@71..76/x@77..78. Evaluation must rekey that survivor to sole
// dispatch-argument row 0 after failure compaction.
aburo/parse_api:parse(source: "produce(): p |> consume(value: q.x.y)\nproduce(): p |> consume(value: p.floor.x)", mode: 0): p
|> if(p.argumentcount == 2 and p.argumentfieldsegmentcount == 4 and p.argumentfieldsegmentoverflow == 0 and p.argumentfieldsegmentarguments[0] == 0 and p.argumentfieldsegmentordinals[0] == 0 and p.argumentfieldsegmentstarts[0] == 33 and p.argumentfieldsegmentends[0] == 34 and p.argumentfieldsegmentarguments[1] == 0 and p.argumentfieldsegmentordinals[1] == 1 and p.argumentfieldsegmentstarts[1] == 35 and p.argumentfieldsegmentends[1] == 36 and p.argumentfieldsegmentarguments[2] == 1 and p.argumentfieldsegmentordinals[2] == 0 and p.argumentfieldsegmentstarts[2] == 71 and p.argumentfieldsegmentends[2] == 76 and p.argumentfieldsegmentarguments[3] == 1 and p.argumentfieldsegmentordinals[3] == 1 and p.argumentfieldsegmentstarts[3] == 77 and p.argumentfieldsegmentends[3] == 78)
    | then |> std/io:print.ln("PASS DEEP-FA-PARSE-CONTROL-003 evaluator-rekey-input-discriminates surviving-owner1 floor@71..76 x@77..78")
    | else |> std/io:print.ln("RED DEEP-FA-PARSE-CONTROL-003 evaluator-rekey-input-not-discriminating")

// DEEP-FA-PARSE-CONTROL-004 — overflow is explicit structural evidence at the
// input seam: logical count 65, one clipped row, and exact last representable
// row 63. No downstream seam may clamp this into a complete-looking 64/0.
aburo/parse_api:parse(source: "produce(): p |> consume(value: p.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x)", mode: 0): p
|> if(p.argumentfieldcounts[0] == 65 and p.argumentfieldsegmentcount == 65 and p.argumentfieldsegmentoverflow == 1 and p.argumentfieldsegmentarguments[63] == 0 and p.argumentfieldsegmentordinals[63] == 63 and p.argumentfieldsegmentstarts[63] == 159 and p.argumentfieldsegmentends[63] == 160)
    | then |> std/io:print.ln("PASS DEEP-FA-PARSE-CONTROL-004 overflow-input-explicit count=65 overflow=1 row63-ordinal63@159..160")
    | else |> std/io:print.ln("RED DEEP-FA-PARSE-CONTROL-004 overflow-input-not-explicit")

// DEEP-FA-PARSE-CONTROL-005 — plain references contribute no segment rows and
// no overflow, preserving the recognition boundary downstream.
aburo/parse_api:parse(source: "produce(): p |> consume(value: p)", mode: 0): p
|> if(p.argumentcount == 1 and p.argumentvaluekinds[0] == 1 and p.argumentfieldsegmentcount == 0 and p.argumentfieldsegmentoverflow == 0)
    | then |> std/io:print.ln("PASS DEEP-FA-PARSE-CONTROL-005 plain-reference-input-boundary segmentcount=0 overflow=0")
    | else |> std/io:print.ln("RED DEEP-FA-PARSE-CONTROL-005 plain-reference-input-boundary-broken")
