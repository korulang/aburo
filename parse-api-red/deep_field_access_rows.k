// PARSE-API-DEEP-ACCESS — red-first oracle for complete flat projection of
// depth-2+ field access, tracer shape
// `produce(): p |> consume(value: p.floor.x)` (SPEC §10.1).
//
// Question pressured: does the parse API project the COMPLETE structural
// segmentation of a field-access path, not merely the first field plus a depth
// count? The strict grammar already types every recursive argaccesstail segment
// as argdot/argfield structure; the current flat projection intentionally keeps
// only first-field provenance and uses argumentfieldcounts as the honesty gate.
// That is accurate partial evidence, but it is not complete parse evidence for
// surgical transformation or downstream structural carriage.
//
// Minimal schema pressured here, and no more:
//   argumentfieldsegmentcount: i64
//   argumentfieldsegmentarguments: [64]i64  owning flat argument row
//   argumentfieldsegmentordinals: [64]i64   zero-based ordinal within one access
//   argumentfieldsegmentstarts/ends: [64]i64 exact source-global field spans
//   argumentfieldsegmentoverflow: i64       rows clipped by fixed capacity
//
// Why this shape is minimal: fixed per-depth columns cannot represent the
// grammar's unbounded recursive access tail without inventing a language depth
// limit, and heterogeneous nested arrays are not part of the measured parse-API
// substrate. A normalized scan-ordered segment table is the smallest exact flat
// projection. The owner row plus ordinal makes ordering and ownership explicit;
// starts/ends are the per-segment provenance. Dot spans are deliberately not
// added: access grammar admits no whitespace, so every dot is exactly the byte
// immediately before its field segment and remains recoverable through the
// immutable source plus these spans. Existing first-field and count columns may
// remain as compatibility/checksum evidence, but ordinal 0 carries the same
// first segment; this oracle does not require removing them.
//
// This schema invents no value semantics. It says nothing about selection,
// denotation shape, contract typing, custody, or bridge behavior. It is parse
// evidence only. Capacity remains finite like every parse-API table; overflow
// is explicit rather than silent. Once overflow is zero and the per-argument
// field count equals the number of owned segment rows, depth is complete rather
// than merely gated.
//
// Red classification measured first (2026-12-01 baseline): none of the six
// fields above exists in src/parse_api.k. The first red is therefore
// compile-time absence of the extended flat record schema, classified PARSE
// API-DESIGN GAP / flat segment-projection schema gap — not upstream Koru,
// because api_record_shape_control.k already proves scalar plus homogeneous
// fixed [64]i64 parallel tables expressible, and not strict-grammar absence,
// because PARSE-API-ARGS-003 measures recursive depth counting from the typed
// access tree. Semantic wrongness under the schema is scoreable only after the
// surface exists. These expects must not be weakened to green the board.
//
// Harness validation 2026-12-01: a temporary canned source-length-discriminating
// in-repo stub (not a parse implementation) drove all five assertions to PASS on
// golden records; mutating depth-2 first-field start 33→34 flipped exactly
// DEEP-ACCESS-001 RED with the other four unaffected. The overflow input was
// corrected to exactly 65 segments after that harness exposed a 67-segment
// authoring mistake. Stub and retargeted copies were removed and are not
// committed.
//
// Byte layout of the depth-2 tracer:
//   produce=0..7 ()=7..9 bindsep=9..11 introduction p=11..12 pipe=12..16
//   consume=16..23 (=23..24 value=24..29 sep=29..31 reference p=31..32
//   dot=32..33 floor=33..38 dot=38..39 x=39..40 )=40..41
//~ run
//~ expect: PASS PARSE-API-DEEP-ACCESS-001 depth2-complete-segments floor@33..38 x@39..40 ordinals=0,1 owner=arg0
//~ expect: PASS PARSE-API-DEEP-ACCESS-002 depth3-recursive-order floor@33..38 x@39..40 y@41..42 count=3
//~ expect: PASS PARSE-API-DEEP-ACCESS-003 normalized-ownership two-argument-rows scan-ordered exact
//~ expect: PASS PARSE-API-DEEP-ACCESS-004 plain-reference-boundary segmentcount=0 overflow=0
//~ expect: PASS PARSE-API-DEEP-ACCESS-005 segment-overflow count=65 overflow=1 row63-ordinal63-exact

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

// DEEP-ACCESS-001 — depth 2 is no longer partial evidence: both segment rows
// exist, in path order, owned by argument row 0, with exact provenance. The
// existing whole path/base/count columns are reasserted so the normalized rows
// cannot drift away from the typed node they segment.
aburo/parse_api:parse(source: "produce(): p |> consume(value: p.floor.x)", mode: 0): p
|> if(p.argumentcount == 1 and p.argumentvaluekinds[0] == 3 and p.argumentvaluestarts[0] == 31 and p.argumentvalueends[0] == 40 and p.argumentreferencestarts[0] == 31 and p.argumentreferenceends[0] == 32 and p.argumentfieldcounts[0] == 2 and p.argumentfieldsegmentcount == 2 and p.argumentfieldsegmentoverflow == 0 and p.argumentfieldsegmentarguments[0] == 0 and p.argumentfieldsegmentordinals[0] == 0 and p.argumentfieldsegmentstarts[0] == 33 and p.argumentfieldsegmentends[0] == 38 and p.argumentfieldsegmentarguments[1] == 0 and p.argumentfieldsegmentordinals[1] == 1 and p.argumentfieldsegmentstarts[1] == 39 and p.argumentfieldsegmentends[1] == 40)
    | then |> std/io:print.ln("PASS PARSE-API-DEEP-ACCESS-001 depth2-complete-segments floor@33..38 x@39..40 ordinals=0,1 owner=arg0")
    | else |> std/io:print.ln("RED PARSE-API-DEEP-ACCESS-001 depth2-segment-projection-absent-or-wrong")

// DEEP-ACCESS-002 — recursion is not special-cased at depth 2. Depth 3 carries
// three ordered rows with exact ordinals and spans; any implementation that
// handles only one tail segment reds here.
aburo/parse_api:parse(source: "produce(): p |> consume(value: p.floor.x.y)", mode: 0): p
|> if(p.argumentcount == 1 and p.argumentfieldcounts[0] == 3 and p.argumentfieldsegmentcount == 3 and p.argumentfieldsegmentoverflow == 0 and p.argumentfieldsegmentarguments[0] == 0 and p.argumentfieldsegmentordinals[0] == 0 and p.argumentfieldsegmentstarts[0] == 33 and p.argumentfieldsegmentends[0] == 38 and p.argumentfieldsegmentarguments[1] == 0 and p.argumentfieldsegmentordinals[1] == 1 and p.argumentfieldsegmentstarts[1] == 39 and p.argumentfieldsegmentends[1] == 40 and p.argumentfieldsegmentarguments[2] == 0 and p.argumentfieldsegmentordinals[2] == 2 and p.argumentfieldsegmentstarts[2] == 41 and p.argumentfieldsegmentends[2] == 42)
    | then |> std/io:print.ln("PASS PARSE-API-DEEP-ACCESS-002 depth3-recursive-order floor@33..38 x@39..40 y@41..42 count=3")
    | else |> std/io:print.ln("RED PARSE-API-DEEP-ACCESS-002 depth3-recursive-projection-absent-or-wrong")

// DEEP-ACCESS-003 — normalized rows are owned by their argument row, not by
// position in the access text. Across two separate access arguments the table
// stays scan-ordered: both depth-2 rows for argument 0 precede the depth-1 row
// for argument 1, and ordinals restart per owner.
aburo/parse_api:parse(source: "produce(): p |> consume(value: p.floor.x)\nconsume(value: p.x)", mode: 0): p
|> if(p.argumentcount == 2 and p.argumentinvocations[0] == 1 and p.argumentinvocations[1] == 2 and p.argumentfieldcounts[0] == 2 and p.argumentfieldcounts[1] == 1 and p.argumentfieldsegmentcount == 3 and p.argumentfieldsegmentoverflow == 0 and p.argumentfieldsegmentarguments[0] == 0 and p.argumentfieldsegmentordinals[0] == 0 and p.argumentfieldsegmentstarts[0] == 33 and p.argumentfieldsegmentends[0] == 38 and p.argumentfieldsegmentarguments[1] == 0 and p.argumentfieldsegmentordinals[1] == 1 and p.argumentfieldsegmentstarts[1] == 39 and p.argumentfieldsegmentends[1] == 40 and p.argumentfieldsegmentarguments[2] == 1 and p.argumentfieldsegmentordinals[2] == 0 and p.argumentfieldsegmentstarts[2] == 59 and p.argumentfieldsegmentends[2] == 60)
    | then |> std/io:print.ln("PASS PARSE-API-DEEP-ACCESS-003 normalized-ownership two-argument-rows scan-ordered exact")
    | else |> std/io:print.ln("RED PARSE-API-DEEP-ACCESS-003 normalized-ownership-wrong")

// DEEP-ACCESS-004 — plain references have no access segmentation. Count zero
// and overflow zero are the complete absence witness; rows beyond count are
// capacity noise and carry no meaning.
aburo/parse_api:parse(source: "produce(): p |> consume(value: p)", mode: 0): p
|> if(p.argumentcount == 1 and p.argumentvaluekinds[0] == 1 and p.argumentfieldcounts[0] == 0 and p.argumentfieldsegmentcount == 0 and p.argumentfieldsegmentoverflow == 0)
    | then |> std/io:print.ln("PASS PARSE-API-DEEP-ACCESS-004 plain-reference-boundary segmentcount=0 overflow=0")
    | else |> std/io:print.ln("RED PARSE-API-DEEP-ACCESS-004 plain-reference-boundary-broken")

// DEEP-ACCESS-005 — fixed-capacity clipping remains explicit at the segment
// table. Sixty-five one-byte segments produce logical count 65, exactly one
// overflowed row, and row 63 is the last representable row with ordinal 63 at
// exact span 159..160. The overflow count is the completeness gate after full
// projection exists; it must never silently clamp to a complete-looking 64.
aburo/parse_api:parse(source: "produce(): p |> consume(value: p.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x)", mode: 0): p
|> if(p.argumentcount == 1 and p.argumentfieldcounts[0] == 65 and p.argumentfieldsegmentcount == 65 and p.argumentfieldsegmentoverflow == 1 and p.argumentfieldsegmentarguments[63] == 0 and p.argumentfieldsegmentordinals[63] == 63 and p.argumentfieldsegmentstarts[63] == 159 and p.argumentfieldsegmentends[63] == 160)
    | then |> std/io:print.ln("PASS PARSE-API-DEEP-ACCESS-005 segment-overflow count=65 overflow=1 row63-ordinal63-exact")
    | else |> std/io:print.ln("RED PARSE-API-DEEP-ACCESS-005 segment-overflow-evidence-absent-or-wrong")
