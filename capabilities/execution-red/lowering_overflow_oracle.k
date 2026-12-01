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
// parse-api-red/multi_argument_surface_control.k refuses the valid-label
// multi-argument shape `consume(aa: x, ab: x)` at the comma, so one consumer
// cannot carry 65 typed arguments in the current grammatical slice. The
// corrected probe is one producer `v(): x` followed by 65 one-argument
// consumers. Every `x` reference is textually downstream of the producer's
// introduction. The mechanical cost is 66 invocations total: invocation
// overflow is 2 while typed argument overflow is 1. This isolates overflow
// from resolution contamination; it does not isolate argoverflow from
// nodeoverflow. That cleaner isolation requires multi-argument typed
// protocol evidence that is not grammatical today.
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
aburo/lowering:lower(source: "v(): x |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v() |> v()", mode: 0): l
|> if(l.nodeoverflow == 1 and l.argoverflow == 0)
    | then |> std/io:print.ln("PASS LOWER-OVF-001 invocation-overflow-explicit nodeoverflow=1 argoverflow=0")
    | else |> std/io:print.ln("RED LOWER-OVF-001 invocation-overflow-wrong")

// One bare producer introduces `x`; sixty-five downstream consumers each carry
// one typed reference to that already-introduced binding. No reference occurs
// before or at its introduction. Sixty-six invocation rows overflow the node
// table twice; sixty-five typed argument rows overflow the argument table
// once. The distinct counts must cross without collapsing one evidence class
// into the other.
aburo/lowering:lower(source: "v(): x |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x)", mode: 0): l
|> if(l.nodeoverflow == 2 and l.argoverflow == 1)
    | then |> std/io:print.ln("PASS LOWER-OVF-002 argument-overflow-explicit nodeoverflow=2 argoverflow=1 resolution-clean")
    | else |> std/io:print.ln("RED LOWER-OVF-002 argument-overflow-wrong")

// One producer plus sixty-three consumers exactly fills the invocation table
// and carries sixty-three typed argument rows. This no-overflow boundary must
// not itself become overflow or refusal evidence. Exact argument-table
// capacity cannot be reached cleanly in the current one-argument grammar:
// a resolution-clean producer necessarily consumes one of the 64 invocation
// rows, so 64 valid consumer arguments already force invocation overflow.
aburo/lowering:lower(source: "v(): x |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x) |> v(n: x)", mode: 0): l
|> if(l.nodeoverflow == 0 and l.argoverflow == 0 and l.nodecount == 64 and l.argcount == 63)
    | then |> std/io:print.ln("PASS LOWER-OVF-003 node-capacity-boundary nodeoverflow=0 argoverflow=0 nodecount=64 argcount=63")
    | else |> std/io:print.ln("RED LOWER-OVF-003 capacity-boundary-wrong")
