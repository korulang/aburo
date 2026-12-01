// DEEP-LOWER — execution-red oracle for separable lowering carriage of
// complete depth-2+ field-access segmentation, now that parse_api projects
// argumentfieldsegment* rows.
//
// Question pressured: does lowering carry the normalized segment table as
// execution input while rekeying each owner from the PARSE argument row to
// the LOWERING argument row produced by refusal compaction? Rows owned by
// arguments lowering refuses do not cross; rows owned by surviving arguments
// retain scan order, ordinals, exact source-global spans, logical count, and
// explicit overflow. The compatibility first-field/depth columns remain beside
// the normalized rows. This oracle pins structural carriage only — never
// field selection, value semantics, contract typing, custody, or bridge
// behavior.
//
// Red classification measured before pinning (2026-12-02): none of
// argfieldsegmentcount, argfieldsegmentarguments, argfieldsegmentordinals,
// argfieldsegmentstarts, argfieldsegmentends, or argfieldsegmentoverflow
// exists in src/lowering.k. The first red is therefore compile-time absence
// of the extended lowering record schema, classified LOWERING API-DESIGN GAP /
// normalized segment-carriage schema gap. It is not parse absence:
// deep_field_access_parse_control.k is green at pinning. It is not Koru
// substrate absence: deep_field_access_lowering_shape_control.k is green.
// Semantic wrongness under the schema is scoreable only after the surface
// exists. These expects must not be weakened to green the board.
//
// Harness validation 2026-12-02: a temporary canned source-length-
// discriminating stub in /tmp (not a lowering implementation) drove all six
// assertions to PASS on golden records through retargeted oracle copies.
// Mutating depth-2 first-segment start 33→34 flipped exactly DEEP-LOWER-001
// RED with the other five unaffected. The first validation run exposed a
// canned-stub plain-row kind mistake (3 instead of 1), not an oracle mistake;
// after correcting the stub all six passed. Stub, copies, and outputs are
// uncommitted scratch.
//
// Overflow ruling: count is the logical number of segment rows owned by
// surviving lowering arguments before fixed-capacity clipping; overflow is
// the number of those logical rows not representable in the 64-row table.
// Silent clamping to count=64/overflow=0 is wrong even when row 63 is exact.
// The interaction of upstream segment overflow with owner rows dropped by
// lowering refusals is deliberately not pinned here; no oracle input combines
// those two capacities. Owner rekeying under refusal compaction is pinned
// without overflow, and overflow completeness is pinned without refusal.
//
// Byte layout of the depth-2 tracer:
//   produce=0..7 ()=7..9 bindsep=9..11 introduction p=11..12 pipe=12..16
//   consume=16..23 (=23..24 value=24..29 sep=29..31 reference p=31..32
//   dot=32..33 floor=33..38 dot=38..39 x=39..40 )=40..41
//~ run
//~ expect: PASS DEEP-LOWER-001 depth2-segments-carried owner=lowerarg0 ordinals=0,1 floor@33..38 x@39..40 overflow=0
//~ expect: PASS DEEP-LOWER-002 depth3-recursive-order floor@33..38 x@39..40 y@41..42 count=3
//~ expect: PASS DEEP-LOWER-003 refusal-compaction-rekeys-owner parse-owner1-to-lowering-owner0 exact
//~ expect: PASS DEEP-LOWER-004 two-lowering-owners-scan-ordered owner0-depth2-then-owner1-depth2
//~ expect: PASS DEEP-LOWER-005 plain-reference-boundary segmentcount=0 overflow=0
//~ expect: PASS DEEP-LOWER-006 segment-overflow-explicit count=65 overflow=1 row63-ordinal63@159..160

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

// DEEP-LOWER-001 — depth-2 rows cross exactly once, in path order, owned by
// lowering argument row 0. Existing first-field/count compatibility evidence
// is reasserted so normalized rows cannot drift from the access they segment.
aburo/lowering:lower(source: "produce(): p |> consume(value: p.floor.x)", mode: 0): l
|> if(l.argcount == 1 and l.argnodes[0] == 1 and l.argvaluekinds[0] == 3 and l.argfieldcounts[0] == 2 and l.argfieldsegmentcount == 2 and l.argfieldsegmentoverflow == 0 and l.argfieldsegmentarguments[0] == 0 and l.argfieldsegmentordinals[0] == 0 and l.argfieldsegmentstarts[0] == 33 and l.argfieldsegmentends[0] == 38 and l.argfieldsegmentarguments[1] == 0 and l.argfieldsegmentordinals[1] == 1 and l.argfieldsegmentstarts[1] == 39 and l.argfieldsegmentends[1] == 40)
    | then |> std/io:print.ln("PASS DEEP-LOWER-001 depth2-segments-carried owner=lowerarg0 ordinals=0,1 floor@33..38 x@39..40 overflow=0")
    | else |> std/io:print.ln("RED DEEP-LOWER-001 depth2-segment-carriage-absent-or-wrong")

// DEEP-LOWER-002 — recursion is not truncated at depth 2. Three ordered rows
// carry ordinals 0,1,2 and exact spans for floor/x/y.
aburo/lowering:lower(source: "produce(): p |> consume(value: p.floor.x.y)", mode: 0): l
|> if(l.argfieldcounts[0] == 3 and l.argfieldsegmentcount == 3 and l.argfieldsegmentoverflow == 0 and l.argfieldsegmentarguments[0] == 0 and l.argfieldsegmentordinals[0] == 0 and l.argfieldsegmentstarts[0] == 33 and l.argfieldsegmentends[0] == 38 and l.argfieldsegmentarguments[1] == 0 and l.argfieldsegmentordinals[1] == 1 and l.argfieldsegmentstarts[1] == 39 and l.argfieldsegmentends[1] == 40 and l.argfieldsegmentarguments[2] == 0 and l.argfieldsegmentordinals[2] == 2 and l.argfieldsegmentstarts[2] == 41 and l.argfieldsegmentends[2] == 42)
    | then |> std/io:print.ln("PASS DEEP-LOWER-002 depth3-recursive-order floor@33..38 x@39..40 y@41..42 count=3")
    | else |> std/io:print.ln("RED DEEP-LOWER-002 depth3-recursive-carriage-wrong")

// DEEP-LOWER-003 — owner rekeying is faithful under refusal compaction. The
// first item is an unbound-chain refusal and its parse argument row 0 does
// not cross. The surviving second item's access was parse argument row 1
// (control-proven) but is lowering argument row 0 after compaction; both
// segment rows must therefore carry owner 0, not the stale parse owner 1.
aburo/lowering:lower(source: "produce() |> consume(value: p.x.y)\nproduce(): p |> consume(value: p.floor.x)", mode: 0): l
|> if(l.refusalcount == 1 and l.nodecount == 2 and l.argcount == 1 and l.argnodes[0] == 1 and l.argresolveinvocations[0] == 0 and l.argresolvestarts[0] == 46 and l.argresolveends[0] == 47 and l.argfieldsegmentcount == 2 and l.argfieldsegmentoverflow == 0 and l.argfieldsegmentarguments[0] == 0 and l.argfieldsegmentordinals[0] == 0 and l.argfieldsegmentstarts[0] == 68 and l.argfieldsegmentends[0] == 73 and l.argfieldsegmentarguments[1] == 0 and l.argfieldsegmentordinals[1] == 1 and l.argfieldsegmentstarts[1] == 74 and l.argfieldsegmentends[1] == 75)
    | then |> std/io:print.ln("PASS DEEP-LOWER-003 refusal-compaction-rekeys-owner parse-owner1-to-lowering-owner0 exact")
    | else |> std/io:print.ln("RED DEEP-LOWER-003 owner-not-rekeyed-under-refusal-compaction")

// DEEP-LOWER-004 — scan order and ordinals survive across two surviving
// lowering argument rows: argument 0's depth-2 rows precede argument 1's
// depth-2 rows, and ordinals restart per owner.
aburo/lowering:lower(source: "produce(): p |> consume(value: p.floor.x)\nproduce(): q |> consume(value: q.x.y)", mode: 0): l
|> if(l.argcount == 2 and l.argfieldsegmentcount == 4 and l.argfieldsegmentoverflow == 0 and l.argfieldsegmentarguments[0] == 0 and l.argfieldsegmentordinals[0] == 0 and l.argfieldsegmentstarts[0] == 33 and l.argfieldsegmentends[0] == 38 and l.argfieldsegmentarguments[1] == 0 and l.argfieldsegmentordinals[1] == 1 and l.argfieldsegmentstarts[1] == 39 and l.argfieldsegmentends[1] == 40 and l.argfieldsegmentarguments[2] == 1 and l.argfieldsegmentordinals[2] == 0 and l.argfieldsegmentstarts[2] == 75 and l.argfieldsegmentends[2] == 76 and l.argfieldsegmentarguments[3] == 1 and l.argfieldsegmentordinals[3] == 1 and l.argfieldsegmentstarts[3] == 77 and l.argfieldsegmentends[3] == 78)
    | then |> std/io:print.ln("PASS DEEP-LOWER-004 two-lowering-owners-scan-ordered owner0-depth2-then-owner1-depth2")
    | else |> std/io:print.ln("RED DEEP-LOWER-004 scan-order-or-owner-carriage-wrong")

// DEEP-LOWER-005 — plain references have no access segmentation. Zero count
// and zero overflow are explicit absence evidence, not missing schema.
aburo/lowering:lower(source: "produce(): p |> consume(value: p)", mode: 0): l
|> if(l.argcount == 1 and l.argvaluekinds[0] == 1 and l.argfieldcounts[0] == 0 and l.argfieldsegmentcount == 0 and l.argfieldsegmentoverflow == 0)
    | then |> std/io:print.ln("PASS DEEP-LOWER-005 plain-reference-boundary segmentcount=0 overflow=0")
    | else |> std/io:print.ln("RED DEEP-LOWER-005 plain-reference-boundary-broken")

// DEEP-LOWER-006 — fixed-capacity clipping stays explicit. Sixty-five logical
// rows produce count 65 and overflow 1; row 63 remains exact rather than the
// table silently clamping to a complete-looking 64 rows.
aburo/lowering:lower(source: "produce(): p |> consume(value: p.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x.x)", mode: 0): l
|> if(l.argfieldcounts[0] == 65 and l.argfieldsegmentcount == 65 and l.argfieldsegmentoverflow == 1 and l.argfieldsegmentarguments[63] == 0 and l.argfieldsegmentordinals[63] == 63 and l.argfieldsegmentstarts[63] == 159 and l.argfieldsegmentends[63] == 160)
    | then |> std/io:print.ln("PASS DEEP-LOWER-006 segment-overflow-explicit count=65 overflow=1 row63-ordinal63@159..160")
    | else |> std/io:print.ln("RED DEEP-LOWER-006 segment-overflow-clamped-or-wrong")
