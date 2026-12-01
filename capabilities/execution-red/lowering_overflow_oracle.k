// LOWERING-OVERFLOW — execution-input oracle for fixed-table clipping.
//
// Parse evidence already counts rows lost beyond the fixed 64-row invocation
// and typed-argument tables. Execution input may not silently drop that fact:
// the lowered record must carry machine-readable completeness evidence as
// `nodeoverflow` and `argoverflow` counts. These are representation-integrity
// facts, not user-level language semantics. This oracle deliberately does not
// pin whether clipping also empties the schedule, preserves represented rows
// for a downstream typed gate, or gains a separate lowering refusal class;
// that row/refusal disposition is unresolved user-visible semantics. What is
// pinned is the minimum ruled by SPEC §12/§13 and tracer 001: overflow is
// explicit, machine-inspectable, and never silently absent.
//
// Oracle-design correction 2026-12-01: the typed-overflow probe must not use
// `v(n: x): x`; that shape makes the first `x` reference occur on the same
// invocation that introduces `x`, contaminating overflow measurement with
// introduction/resolution semantics. Strict-parse evidence measured in
// parse-api-red/multi_argument_surface_control.k then measured the strict
// slice refusing the valid-label multi-argument shape `consume(aa: x, ab: x)`
// at the comma, so one consumer could not carry 65 typed arguments in that
// grammatical slice. The
// corrected probe is one producer `v(): x` followed by 65 one-argument
// consumers. Every `x` reference is textually downstream of the producer's
// introduction. The mechanical cost is 66 invocations total: invocation
// overflow is 2 while typed argument overflow is 1. This isolates overflow
// from resolution contamination; it does not isolate argoverflow from
// nodeoverflow. That cleaner isolation is now pinned at the parse seam by
// parse-api-red/multi_argument_rows.k; lowering/evaluator carriage of
// multi-row ownership remains a separate behavioral lane.
//
// The schema red is separable by construction: lowering_exact_shape_control.k
// proves pure Koru can express the enlarged record, and
// lowering_overflow_parse_control.k proves the parse evidence exists. If this
// file cannot compile because lower's record has no overflow fields, the red
// is missing lowering schema rather than missing parse evidence or a Koru
// substrate gap. Once the fields exist, these assertions measure behavior;
// in particular, the current overflow path must not panic while indexing the
// clipped tables.
//~ run
//~ expect: PASS LOWER-OVF-001 invocation-overflow-explicit nodeoverflow=1 argoverflow=0
//~ expect: PASS LOWER-OVF-002 argument-overflow-explicit nodeoverflow=2 argoverflow=1 resolution-clean
//~ expect: PASS LOWER-OVF-003 node-capacity-boundary nodeoverflow=0 argoverflow=0 nodecount=64 argcount=63

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

// One legal explicitly bound chain of sixty-five bare invocations. The parse
// seam counts one clipped invocation row and no clipped argument row; lowering
// must carry the same completeness facts instead of treating the first 64 rows
// as a complete schedule.
aburo/lowering:lower(source: "v(): x |> v(): x1 |> v(): x2 |> v(): x3 |> v(): x4 |> v(): x5 |> v(): x6 |> v(): x7 |> v(): x8 |> v(): x9 |> v(): x10 |> v(): x11 |> v(): x12 |> v(): x13 |> v(): x14 |> v(): x15 |> v(): x16 |> v(): x17 |> v(): x18 |> v(): x19 |> v(): x20 |> v(): x21 |> v(): x22 |> v(): x23 |> v(): x24 |> v(): x25 |> v(): x26 |> v(): x27 |> v(): x28 |> v(): x29 |> v(): x30 |> v(): x31 |> v(): x32 |> v(): x33 |> v(): x34 |> v(): x35 |> v(): x36 |> v(): x37 |> v(): x38 |> v(): x39 |> v(): x40 |> v(): x41 |> v(): x42 |> v(): x43 |> v(): x44 |> v(): x45 |> v(): x46 |> v(): x47 |> v(): x48 |> v(): x49 |> v(): x50 |> v(): x51 |> v(): x52 |> v(): x53 |> v(): x54 |> v(): x55 |> v(): x56 |> v(): x57 |> v(): x58 |> v(): x59 |> v(): x60 |> v(): x61 |> v(): x62 |> v(): x63 |> v()", mode: 0): l
|> if(l.nodeoverflow == 1 and l.argoverflow == 0)
    | then |> std/io:print.ln("PASS LOWER-OVF-001 invocation-overflow-explicit nodeoverflow=1 argoverflow=0")
    | else |> std/io:print.ln("RED LOWER-OVF-001 invocation-overflow-wrong")

// One bare producer introduces `x`; sixty-five downstream consumers each carry
// one typed reference to that already-introduced binding. No reference occurs
// before or at its introduction. Sixty-six invocation rows overflow the node
// table twice; sixty-five typed argument rows overflow the argument table
// once. The distinct counts must cross without collapsing one evidence class
// into the other.
aburo/lowering:lower(source: "v(): x |> v(n: x): x1 |> v(n: x): x2 |> v(n: x): x3 |> v(n: x): x4 |> v(n: x): x5 |> v(n: x): x6 |> v(n: x): x7 |> v(n: x): x8 |> v(n: x): x9 |> v(n: x): x10 |> v(n: x): x11 |> v(n: x): x12 |> v(n: x): x13 |> v(n: x): x14 |> v(n: x): x15 |> v(n: x): x16 |> v(n: x): x17 |> v(n: x): x18 |> v(n: x): x19 |> v(n: x): x20 |> v(n: x): x21 |> v(n: x): x22 |> v(n: x): x23 |> v(n: x): x24 |> v(n: x): x25 |> v(n: x): x26 |> v(n: x): x27 |> v(n: x): x28 |> v(n: x): x29 |> v(n: x): x30 |> v(n: x): x31 |> v(n: x): x32 |> v(n: x): x33 |> v(n: x): x34 |> v(n: x): x35 |> v(n: x): x36 |> v(n: x): x37 |> v(n: x): x38 |> v(n: x): x39 |> v(n: x): x40 |> v(n: x): x41 |> v(n: x): x42 |> v(n: x): x43 |> v(n: x): x44 |> v(n: x): x45 |> v(n: x): x46 |> v(n: x): x47 |> v(n: x): x48 |> v(n: x): x49 |> v(n: x): x50 |> v(n: x): x51 |> v(n: x): x52 |> v(n: x): x53 |> v(n: x): x54 |> v(n: x): x55 |> v(n: x): x56 |> v(n: x): x57 |> v(n: x): x58 |> v(n: x): x59 |> v(n: x): x60 |> v(n: x): x61 |> v(n: x): x62 |> v(n: x): x63 |> v(n: x): x64 |> v(n: x)", mode: 0): l
|> if(l.nodeoverflow == 2 and l.argoverflow == 1)
    | then |> std/io:print.ln("PASS LOWER-OVF-002 argument-overflow-explicit nodeoverflow=2 argoverflow=1 resolution-clean")
    | else |> std/io:print.ln("RED LOWER-OVF-002 argument-overflow-wrong")

// One producer plus sixty-three consumers exactly fills the invocation table
// and carries sixty-three typed argument rows. This no-overflow boundary must
// not itself become overflow or refusal evidence. Exact argument-table
// capacity cannot be reached cleanly in the current one-argument grammar:
// a resolution-clean producer necessarily consumes one of the 64 invocation
// rows, so 64 valid consumer arguments already force invocation overflow.
aburo/lowering:lower(source: "v(): x |> v(n: x): x1 |> v(n: x): x2 |> v(n: x): x3 |> v(n: x): x4 |> v(n: x): x5 |> v(n: x): x6 |> v(n: x): x7 |> v(n: x): x8 |> v(n: x): x9 |> v(n: x): x10 |> v(n: x): x11 |> v(n: x): x12 |> v(n: x): x13 |> v(n: x): x14 |> v(n: x): x15 |> v(n: x): x16 |> v(n: x): x17 |> v(n: x): x18 |> v(n: x): x19 |> v(n: x): x20 |> v(n: x): x21 |> v(n: x): x22 |> v(n: x): x23 |> v(n: x): x24 |> v(n: x): x25 |> v(n: x): x26 |> v(n: x): x27 |> v(n: x): x28 |> v(n: x): x29 |> v(n: x): x30 |> v(n: x): x31 |> v(n: x): x32 |> v(n: x): x33 |> v(n: x): x34 |> v(n: x): x35 |> v(n: x): x36 |> v(n: x): x37 |> v(n: x): x38 |> v(n: x): x39 |> v(n: x): x40 |> v(n: x): x41 |> v(n: x): x42 |> v(n: x): x43 |> v(n: x): x44 |> v(n: x): x45 |> v(n: x): x46 |> v(n: x): x47 |> v(n: x): x48 |> v(n: x): x49 |> v(n: x): x50 |> v(n: x): x51 |> v(n: x): x52 |> v(n: x): x53 |> v(n: x): x54 |> v(n: x): x55 |> v(n: x): x56 |> v(n: x): x57 |> v(n: x): x58 |> v(n: x): x59 |> v(n: x): x60 |> v(n: x): x61 |> v(n: x): x62 |> v(n: x)", mode: 0): l
|> if(l.nodeoverflow == 0 and l.argoverflow == 0 and l.nodecount == 64 and l.argcount == 63)
    | then |> std/io:print.ln("PASS LOWER-OVF-003 node-capacity-boundary nodeoverflow=0 argoverflow=0 nodecount=64 argcount=63")
    | else |> std/io:print.ln("RED LOWER-OVF-003 capacity-boundary-wrong")
