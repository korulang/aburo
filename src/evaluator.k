// Aburo evaluator — pure Koru dispatch-decision evidence over lowering
// execution input. The evaluator NEVER invokes a capability: dispatch,
// contracts, custody, and effects are bridge-owned
// (capabilities/tracer-verticals/000-canonical-seam-map.md seam 6), so there
// is no invocation mechanism anywhere in this module. Capability identity is
// a vocabulary row index resolved by spelling join of the exact verb span —
// already lowering evidence — against contract rows that cross in as
// execution-context data. There is no site here where a verb could be
// hard-coded; the absence of any invocation primitive is the no-fallbacks
// pin (concepts/frag-evaluator-resolves-never-invokes).
//
// Denotations are opaque i64 tokens at this seam: the exact token a receipt
// delivered is carried into the consuming envelope unchanged and
// uninspected. The value-model ruling (SPEC §10) is deliberately not pinned;
// whatever it becomes, the evaluator's relation to denotations is opaque
// passage. Receipts and vocabulary rows are execution-context data, not test
// doubles — the seam map says runtime/session and bridge supply them.
//
// Input discipline: every structural fact is reprojected from
// aburo/lowering rows. Source bytes are read only inside exact provenance
// spans that are already parse/lowering evidence: verb/label spans as
// resolution join keys and closed argint spans as literal values. No byte is
// read outside those spans; no structure is discovered here.
//
// Item-local stopping: a failed item stops scheduling; sibling items are
// unaffected. Failure classes: 1 unknown/unavailable verb, 2 unresolved
// binding reference (no introducing invocation in lowering evidence or no
// denotation in this execution context), 3 contract-field mismatch (reserved
// upstream; implemented here as the honest refusal, not pinned by the
// vertical-003 oracle).
//
// Kind-3 field-access arguments are structural composition only: the access
// BASE reference resolves to its introducing binding denotation by exactly
// the plain-reference path, parallel access rows carry that opaque base token
// plus lowering's first-field provenance and depth unchanged, and the
// flattened direct-value denotation stays -1 because no selected field value
// exists at this seam. An unresolved access base is the same class-2 failure
// as an unresolved plain reference. Plain references keep flattened
// denotation flow with access rows absent/count 0. No field selection,
// denotation inspection, contract typing, or bridge behavior occurs here.
//
// Documented projection limitation, inherited from lowering: the parse
// projection carries at most one typed argument row per invocation, so the
// argument join here is a moving cursor in scan order. Multi-argument
// pressure is parse-surface work, not silent correctness. Non-reference non-literal
// argument values carry denotation -1: their value-model representation is
// SPEC-OPEN (§10) and unpinned. Kind-2 argint literals evaluate to inline
// plain-int denotations and membrane tag 1. Prior-turn/session binding visibility is
// runtime/session evidence outside this slice; references without a
// chain-local introducing denotation fail honestly with class 2 rather than
// dispatching.
//
// Activation columns are explicit absence keys in the current static
// scheduler: dispatch, binding, and failure rows write generation -1 because
// every instance this evaluator can represent is activationless. This is key
// shape preparation only; no delivery input, activation minting, or repeated
// activation semantics exists here yet.
//
// mode is threaded into lowering unchanged; evaluation behavior here does
// not yet diverge by mode because the oracle pins only mode-0 evidence.

import aburo/lowering

tor cap8v { n: i64 } -> i64
cap8v = switch()
| [n < 0] -> 0
| [n > 7] -> 7
| default -> n

tor cap16 { n: i64 } -> i64
cap16 = switch()
| [n < 0] -> 0
| [n > 15] -> 15
| default -> n

tor cap64 { n: i64 } -> i64
cap64 = switch()
| [n < 0] -> 0
| [n > 63] -> 63
| default -> n

tor at64 { t: [64]i64, i: i64 } -> i64
at64 -> t[@as(usize, @intCast(i))]

tor at16 { t: [16]i64, i: i64 } -> i64
at16 -> t[@as(usize, @intCast(i))]

tor at32 { t: [32]i64, i: i64 } -> i64
at32 -> t[@as(usize, @intCast(i))]

tor at8 { t: [8]i64, i: i64 } -> i64
at8 -> t[@as(usize, @intCast(i))]

// Spelling equality of two exact evidence spans in DIFFERENT texts: the verb
// or label span lives in source, the capability or field spelling lives in
// the context text. Both spans are already parse/lowering or contract-shape
// evidence; the comparison is the resolution join key, never interior
// scanning.
tor cross-equal { a: string, b: string, astart: i64, aend: i64, bstart: i64, bend: i64 } -> i64
cross-equal = switch()
| [astart < 0 or bstart < 0] -> 0
| [aend - astart != bend - bstart] -> 0
| [astart >= aend] -> 1
| [a[@intCast(astart)] != b[@intCast(bstart)]] -> 0
| default |> cross-equal(a, b, astart: astart + 1, aend, bstart: bstart + 1, bend): r -> r

// Capability resolution: walk the vocabulary rows and join the exact verb
// spelling. Returns the capability row index or -1. No verb spelling appears
// in this module — resolution is the join and nothing else.
tor cap-resolve { source: string, captext: string, vstart: i64, vend: i64, c: i64, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64 } -> i64
cap-resolve = switch()
| [c >= capcount or c >= 8] -> -1
| default |> at8(t: capnamestarts, i: c): ns
    |> at8(t: capnameends, i: c): ne
    |> cross-equal(a: source, b: captext, astart: vstart, aend: vend, bstart: ns, bend: ne): eq
    |> if(eq == 1)
        | then -> c
        | else |> cap-resolve(source, captext, vstart, vend, c: c + 1, capcount, capnamestarts, capnameends): r -> r

// Contract-field resolution: join the argument label spelling against the
// resolved capability's field rows. Returns the global contract field row or
// -1. Shape evidence only — no types, no outcome branches, no custody.
tor field-resolve { source: string, capfieldtext: string, lstart: i64, lend: i64, base: i64, count: i64, f: i64, fieldnamestarts: [8]i64, fieldnameends: [8]i64 } -> i64
field-resolve = switch()
| [f >= count or base + f >= 8] -> -1
| default |> at8(t: fieldnamestarts, i: base + f): fs
    |> at8(t: fieldnameends, i: base + f): fe
    |> cross-equal(a: source, b: capfieldtext, astart: lstart, aend: lend, bstart: fs, bend: fe): eq
    |> if(eq == 1)
        | then -> base + f
        | else |> field-resolve(source, capfieldtext, lstart, lend, base, count, f: f + 1, fieldnamestarts, fieldnameends): r -> r

// Receipt join: the first receipt row answering this schedule node carries
// the opaque denotation the dispatch delivered. -1 means no receipt answered
// in this execution context.
tor receipt-for { node: i64, r: i64, receiptcount: i64, receiptnodes: [8]i64, receiptdenotations: [8]i64 } -> i64
receipt-for = switch()
| [r >= receiptcount or r >= 8] -> -1
| default |> at8(t: receiptnodes, i: r): rn
    |> at8(t: receiptdenotations, i: r): rd
    |> if(rn == node)
        | then -> rd
        | else |> receipt-for(node, r: r + 1, receiptcount, receiptnodes, receiptdenotations): x -> x

// Receipt outcome join parallel to receipt-for: the first receipt row
// answering this schedule node carries the abstract fired-outcome identity.
tor receipt-outcome-for { node: i64, r: i64, receiptcount: i64, receiptnodes: [8]i64, receiptoutcomes: [8]i64 } -> i64
receipt-outcome-for = switch()
| [r >= receiptcount or r >= 8] -> -1
| default |> at8(t: receiptnodes, i: r): rn
    |> at8(t: receiptoutcomes, i: r): ro
    |> if(rn == node)
        | then -> ro
        | else |> receipt-outcome-for(node, r: r + 1, receiptcount, receiptnodes, receiptoutcomes): x -> x

// Structural outcome routing join: armoutcomes is indexed by lowering arm
// row, so the fired identity is looked up by value and never equated with an
// arm ordinal. Duplicate identities and coverage algebra are outside this
// lane; the first structural row carrying the identity is the only join this
// oracle pressures.
tor arm-for-outcome { identity: i64, row: i64, armoutcomes: [32]i64 } -> i64
arm-for-outcome = switch()
| [identity < 0 or row >= 32] -> -1
| default |> at32(t: armoutcomes, i: row): oid
    |> if(oid == identity)
        | then -> row
        | else |> arm-for-outcome(identity, row: row + 1, armoutcomes): x -> x

tor outcome-fit { nodearm: i64, outcome: i64, dispfit: i64 } -> i64
outcome-fit = switch()
| [nodearm == -1 and outcome != -1 and dispfit == 1] -> 1
| default -> 0

// Binding lookup by introducing schedule node over the accumulator rows
// written so far. Because references resolve to preceding introductions only
// (lowering edge discipline), the row exists before any consumer reads it.
tor bind-for { node: i64, b: i64, bindcount: i64, bindnodes: [64]i64, binddenotations: [64]i64 } -> i64
bind-for = switch()
| [b >= bindcount or b >= 64] -> -1
| default |> at64(t: bindnodes, i: b): bn
    |> at64(t: binddenotations, i: b): bd
    |> if(bn == node)
        | then -> bd
        | else |> bind-for(node, b: b + 1, bindcount, bindnodes, binddenotations): r -> r

// Argument rows are scan-ordered by owning schedule node. Ownership-aware
// carriage consumes every contiguous row owned by the current node; the scan
// cursor is only the starting edge of that owned run, never a one-row join.
tor inv-hit { inv: i64, ri: i64 } -> i64
inv-hit = switch()
| [inv == ri] -> 1
| default -> 0

tor pass64 { n: i64 } -> i64
pass64 -> n

tor any-positive { n: i64 } -> i64
any-positive = switch()
| [n > 0] -> 1
| default -> 0

tor missing-field-row { fieldmissing: i64 } -> i64
missing-field-row = switch()
| [fieldmissing == 1] -> -1
| default -> 0

tor arg-hit-at { nodes: [64]i64, argcount: i64, index: i64, ri: i64 } -> i64
arg-hit-at = switch()
| [index < 0 or index >= argcount or index >= 64] -> 0
| default |> cap64(n: index): acur
    |> at64(t: nodes, i: acur): inv
    |> inv-hit(inv, ri): v -> v

// Per-row argument checking for one schedule node. The walk starts at the
// node's contiguous ownership run and stops at the first foreign owner. It is
// aggregation only: every reference/access base and every contract-field
// spelling join is checked independently, while the node-level failure class
// remains the existing class-2/class-3 evidence.
tor combine-arg-check { fieldrow: i64, unres: i64, restcount: i64, restunres: i64, restmissing: i64 } -> { count: i64, unres: i64, fieldmissing: i64 }
combine-arg-check = switch()
| [fieldrow == -1] -> { count: 1 + restcount, unres: unres + restunres - unres * restunres, fieldmissing: 1 }
| default -> { count: 1 + restcount, unres: unres + restunres - unres * restunres, fieldmissing: restmissing }

tor node-arg-check-row { source: string, capfieldtext: string, nodes: [64]i64, argcount: i64, index: i64, ri: i64, owner: i64, caprowclamp: i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, fieldnamestarts: [8]i64, fieldnameends: [8]i64, valkinds: [64]i64, resolveinvocations: [64]i64, resolvearms: [64]i64, labelstarts: [64]i64, labelends: [64]i64, bindcount: i64, bindnodes: [64]i64, binddenotations: [64]i64, receiptcount: i64, receiptnodes: [8]i64, receiptdenotations: [8]i64 } -> { count: i64, unres: i64, fieldmissing: i64 }
node-arg-check-row = switch()
| [owner != ri] -> { count: 0, unres: 0, fieldmissing: 0 }
| default |> cap64(n: index): acur
    |> at64(t: valkinds, i: acur): valkind
    |> at64(t: resolveinvocations, i: acur): resinv
    |> at64(t: resolvearms, i: acur): resarm
    |> receipt-for(node: resinv, r: 0, receiptcount, receiptnodes, receiptdenotations): payloaddenot
    |> bind-for(node: resinv, b: 0, bindcount, bindnodes, binddenotations): binddenot
    |> resolved-denot(resarm, payloaddenot, binddenot): introdenot
    |> unres-val(valkind, binddenot: introdenot): unres
    |> at64(t: labelstarts, i: acur): labstart
    |> at64(t: labelends, i: acur): labend
    |> at8(t: capfieldbase, i: caprowclamp): fbase
    |> at8(t: capfieldcounts, i: caprowclamp): fcount
    |> field-resolve(source, capfieldtext, lstart: labstart, lend: labend, base: fbase, count: fcount, f: 0, fieldnamestarts, fieldnameends): fieldrow
    |> node-arg-check(source, capfieldtext, nodes, argcount, index: index + 1, ri, caprowclamp, capfieldbase, capfieldcounts, fieldnamestarts, fieldnameends, valkinds, resolveinvocations, resolvearms, labelstarts, labelends, bindcount, bindnodes, binddenotations, receiptcount, receiptnodes, receiptdenotations): rest |> combine-arg-check(fieldrow, unres, restcount: rest.count, restunres: rest.unres, restmissing: rest.fieldmissing): out -> out

// Per-row argument checking for one schedule node. The walk starts at the
// node's contiguous ownership run and stops at the first foreign owner.
tor node-arg-check { source: string, capfieldtext: string, nodes: [64]i64, argcount: i64, index: i64, ri: i64, caprowclamp: i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, fieldnamestarts: [8]i64, fieldnameends: [8]i64, valkinds: [64]i64, resolveinvocations: [64]i64, resolvearms: [64]i64, labelstarts: [64]i64, labelends: [64]i64, bindcount: i64, bindnodes: [64]i64, binddenotations: [64]i64, receiptcount: i64, receiptnodes: [8]i64, receiptdenotations: [8]i64 } -> { count: i64, unres: i64, fieldmissing: i64 }
node-arg-check = switch()
| [index < 0 or index >= argcount or index >= 64] -> { count: 0, unres: 0, fieldmissing: 0 }
| default |> cap64(n: index): acur
    |> at64(t: nodes, i: acur): owner
    |> node-arg-check-row(source, capfieldtext, nodes, argcount, index, ri, owner, caprowclamp, capfieldbase, capfieldcounts, fieldnamestarts, fieldnameends, valkinds, resolveinvocations, resolvearms, labelstarts, labelends, bindcount, bindnodes, binddenotations, receiptcount, receiptnodes, receiptdenotations): r -> r

// Reference arguments carry the denotation of the binding they resolve to.
// Kind-2 plain-integer literals are the one closed inline value slice: their
// denotation is the exact digit-span value interpreted below. Other
// non-reference values still carry -1 because their representation is open.
tor value-denot { valkind: i64, binddenot: i64, literal: i64 } -> i64
value-denot = switch()
| [valkind == 1] -> binddenot
| [valkind == 2] -> literal
| default -> -1

// Membrane tag carriage for the narrow value plane. Only a source literal is
// known by evaluation itself to be plain-int; receipt-backed references stay
// untagged/unknown here because receipt kind evidence does not cross this
// evaluator signature yet. 0 is explicit absence of a known membrane tag.
tor membrane-kind { valkind: i64 } -> i64
membrane-kind = switch()
| [valkind == 2] -> 1
| default -> 0

// Interpret the exact already-projected argint span as a non-negative i64.
// This is literal evaluation, not structure discovery: both endpoints are
// lowering evidence and no byte outside them is read. Negative literals,
// arithmetic, separators, floats, text, and overflow refactoring are outside
// this lane.
tor digit-value-walk { source: string, end: i64, i: i64, acc: i64 } -> i64
digit-value-walk = switch()
| [i < 0 or i >= end] -> acc
| default |> digit-value-walk(source, end, i: i + 1, acc: acc * 10 + (@as(i64, source[@intCast(i)]) - 48)): r -> r

tor literal-int { source: string, valkind: i64, start: i64, end: i64 } -> i64
literal-int = switch()
| [valkind == 2 and start >= 0] |> digit-value-walk(source, end, i: start, acc: 0): v -> v
| default -> -1

tor unres-val { valkind: i64, binddenot: i64 } -> i64
unres-val = switch()
| [(valkind == 1 or valkind == 3) and binddenot == -1] -> 1
| default -> 0

// Arm-payload resolution edges carry producer invocation plus structural arm
// row. Their denotation is the opaque receipt payload token of that producer;
// explicit invocation aliases continue through bind rows. This is passage
// only: no payload spelling, value representation, or outcome pattern is
// interpreted here.
tor resolved-denot { resarm: i64, payloaddenot: i64, binddenot: i64 } -> i64
resolved-denot = switch()
| [resarm != -1] -> payloaddenot
| default -> binddenot

// Access rows are structural composition evidence only. Kind 3 resolves its
// BASE reference through exactly the same binding-denotation edge as a plain
// reference; the selected field value is never represented. Non-access rows
// carry explicit absence: base/field spans -1 and depth 0.
tor access-base-denot { valkind: i64, binddenot: i64 } -> i64
access-base-denot = switch()
| [valkind == 3] -> binddenot
| default -> -1

tor access-field-span { valkind: i64, span: i64 } -> i64
access-field-span = switch()
| [valkind == 3] -> span
| default -> -1

tor access-field-count { valkind: i64, count: i64 } -> i64
access-field-count = switch()
| [valkind == 3] -> count
| default -> 0

// Normalized deep-access segment carriage. Evaluation performs a second,
// independently meaningful compaction: lowering argument rows belong to the
// schedule, while dispatch-argument rows exist only for arguments on nodes
// that actually dispatch. Segment owners therefore cannot be copied from
// lowering. This helper joins rows by their exact lowering argument owner and
// rewrites only that owner to the compacted dispatch-argument row.
tor segment-output-fit { row: i64 } -> i64
segment-output-fit = switch()
| [row >= 0 and row < 64] -> 1
| default -> 0

tor copy-access-segments { owner: i64, sourceowner: i64, enabled: i64, sourcecount: i64, count: i64, overflow: i64, sourcearguments: [64]i64, sourceordinals: [64]i64, sourcestarts: [64]i64, sourceends: [64]i64, arguments: [64]i64, ordinals: [64]i64, starts: [64]i64, ends: [64]i64 } -> { count: i64, overflow: i64, arguments: [64]i64, ordinals: [64]i64, starts: [64]i64, ends: [64]i64 }
copy-access-segments = capture { count, overflow, arguments, ordinals, starts, ends }
    ! as a |> for(0..@as(usize, @intCast(sourcecount)))
        ! each ui |> cap64(n: a.count): row
            |> cap64(n: @as(i64, @intCast(ui))): sourcerow
            |> at64(t: sourcearguments, i: sourcerow): segmentowner
            |> segment-output-fit(row: a.count): outputfit
            |> at64(t: sourceordinals, i: sourcerow): ordinal
            |> at64(t: sourcestarts, i: sourcerow): start
            |> at64(t: sourceends, i: sourcerow): end
            |> captured {
                count: a.count + (if(segmentowner == sourceowner) enabled else 0),
                overflow: a.overflow + (if(segmentowner == sourceowner) enabled * (1 - outputfit) else 0),
                arguments[@as(usize, @intCast(row))]: a.arguments[@as(usize, @intCast(row))] * (1 - (if(segmentowner == sourceowner) enabled * outputfit else 0)) + owner * (if(segmentowner == sourceowner) enabled * outputfit else 0),
                ordinals[@as(usize, @intCast(row))]: a.ordinals[@as(usize, @intCast(row))] * (1 - (if(segmentowner == sourceowner) enabled * outputfit else 0)) + ordinal * (if(segmentowner == sourceowner) enabled * outputfit else 0),
                starts[@as(usize, @intCast(row))]: a.starts[@as(usize, @intCast(row))] * (1 - (if(segmentowner == sourceowner) enabled * outputfit else 0)) + start * (if(segmentowner == sourceowner) enabled * outputfit else 0),
                ends[@as(usize, @intCast(row))]: a.ends[@as(usize, @intCast(row))] * (1 - (if(segmentowner == sourceowner) enabled * outputfit else 0)) + end * (if(segmentowner == sourceowner) enabled * outputfit else 0)
            }
    | captured r -> { r.count, r.overflow, r.arguments, r.ordinals, r.starts, r.ends }

// Outcome route readiness. producerarmplus stores matched arm row + 1 on the
// producer schedule row, so zero is explicit no-route evidence and arm row 0
// remains representable. An arm-chain head reads that producer evidence; an
// in-arm continuation inherits readiness from its preceding arm-body node.
tor edge-arm-at { rows: [64]i64, edge: i64 } -> i64
edge-arm-at = switch()
| [edge < 0] -> -2
| default |> cap64(n: edge): ec
    |> at64(t: rows, i: ec): v -> v

tor edge-selected-at { rows: [64]i64, edge: i64 } -> i64
edge-selected-at = switch()
| [edge < 0] -> 0
| default |> cap64(n: edge): ec
    |> at64(t: rows, i: ec): v -> v

tor route-arm { nodearm: i64, edgefrom: i64, edgearm: i64, edgeselected: i64, producerarmplus: i64 } -> i64
route-arm = switch()
| [nodearm == -1] -> 1
| [edgefrom < 0] -> 0
| [edgearm == -1 and producerarmplus == nodearm + 1] -> 1
| [edgearm == nodearm and edgeselected == 1] -> 1
| default -> 0

// Failure precedence: an unknown verb cannot even shape-check its fields, so
// class 1 precedes reference and field failures. A node whose item already
// stopped emits nothing. routefit is part of both gates: a nonmatching arm
// body neither dispatches nor exposes even a latent failure.
tor fail-class { caprow: i64, hasarg: i64, unres: i64, fieldrow: i64 } -> i64
fail-class = switch()
| [caprow == -1] -> 1
| [hasarg == 1 and unres == 1] -> 2
| [hasarg == 1 and fieldrow == -1] -> 3
| default -> 0

tor fail-eff { failclass: i64, itemfailed: i64, routefit: i64 } -> i64
fail-eff = switch()
| [failclass != 0 and itemfailed == 0 and routefit == 1] -> 1
| default -> 0

tor disp-fit { failclass: i64, itemfailed: i64, routefit: i64 } -> i64
disp-fit = switch()
| [failclass == 0 and itemfailed == 0 and routefit == 1] -> 1
| default -> 0

tor bind-fit { dispfit: i64, bkind: i64, rdenot: i64 } -> i64
bind-fit = switch()
| [dispfit == 1 and bkind == 1 and rdenot != -1] -> 1
| default -> 0

tor darg-fit { dispfit: i64, hasarg: i64 } -> i64
darg-fit = switch()
| [dispfit == 1 and hasarg == 1] -> 1
| default -> 0

tor zero-eval { } -> { dispatchnodes: [64]i64, dispatchcaps: [64]i64, dargdispatch: [64]i64, dargfieldrows: [64]i64, dargdenotations: [64]i64, dargaccessbasedenotations: [64]i64, dargaccessfieldstarts: [64]i64, dargaccessfieldends: [64]i64, dargaccessfieldcounts: [64]i64, bindnodes: [64]i64, bindnamestarts: [64]i64, bindnameends: [64]i64, binddenotations: [64]i64, failurenodes: [64]i64, failureclasses: [64]i64, faileditems: [16]i64 }
zero-eval -> { dispatchnodes: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dispatchcaps: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargdispatch: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargfieldrows: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargdenotations: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargaccessbasedenotations: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargaccessfieldstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargaccessfieldends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargaccessfieldcounts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, bindnodes: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, bindnamestarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, bindnameends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, binddenotations: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, failurenodes: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, failureclasses: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, faileditems: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 } }

// Evaluate one source turn into the flat dispatch-decision record. The
// schedule is lowering's node order exactly — evaluation owns schedule
// order, resolution, value flow, and item-local stopping, never effects.
pub tor evaluate { source: string, mode: i64, captext: string, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, capfieldtext: string, fieldnamestarts: [8]i64, fieldnameends: [8]i64, receiptcount: i64, receiptnodes: [8]i64, receiptdenotations: [8]i64, receiptoutcomes: [8]i64, armoutcomes: [32]i64 } -> { dispatchcount: i64, dispatchnodes: [64]i64, dispatchcaps: [64]i64, dispatchactivations: [64]i64, outcomecount: i64, outcomenodes: [64]i64, outcomeidentities: [64]i64, outcomearms: [64]i64, outcomedenotations: [64]i64, dargcount: i64, dargdispatch: [64]i64, dargfieldrows: [64]i64, dargkinds: [64]i64, dargdenotations: [64]i64, dargaccessbasedenotations: [64]i64, dargaccessfieldstarts: [64]i64, dargaccessfieldends: [64]i64, dargaccessfieldcounts: [64]i64, dargaccesssegmentcount: i64, dargaccesssegmentarguments: [64]i64, dargaccesssegmentordinals: [64]i64, dargaccesssegmentstarts: [64]i64, dargaccesssegmentends: [64]i64, dargaccesssegmentoverflow: i64, bindcount: i64, bindnodes: [64]i64, bindnamestarts: [64]i64, bindnameends: [64]i64, binddenotations: [64]i64, bindactivations: [64]i64, failurecount: i64, failurenodes: [64]i64, failureclasses: [64]i64, failureactivations: [64]i64 }

evaluate = aburo/lowering:lower(source, mode): l
    |> zero-eval(): z
    |> capture { dispatchcount: 0[i64], outcomecount: 0[i64], dargcount: 0[i64], bindcount: 0[i64], failurecount: 0[i64], argcursor: 0[i64], dargaccesssegmentcount: 0[i64], dargaccesssegmentoverflow: 0[i64], dargaccesssegmentarguments: z.dargaccessfieldcounts, dargaccesssegmentordinals: z.dargaccessfieldcounts, dargaccesssegmentstarts: z.dargaccessfieldcounts, dargaccesssegmentends: z.dargaccessfieldcounts, outcomenodes: z.dispatchnodes, outcomeidentities: z.dispatchnodes, outcomearms: z.dispatchnodes, outcomedenotations: z.dispatchnodes, nodeselected: z.dispatchnodes, producerarmplus: z.dispatchnodes, z.dispatchnodes, z.dispatchcaps, dispatchactivations: z.dispatchnodes, z.dargdispatch, z.dargfieldrows, dargkinds: z.dargdenotations, z.dargdenotations, z.dargaccessbasedenotations, z.dargaccessfieldstarts, z.dargaccessfieldends, z.dargaccessfieldcounts, z.bindnodes, z.bindnamestarts, z.bindnameends, z.binddenotations, bindactivations: z.dispatchnodes, z.failurenodes, z.failureclasses, failureactivations: z.dispatchnodes, z.faileditems }
    ! as a |> for(0..@as(usize, @intCast(l.nodecount)))
        ! each iu |> cap64(n: @as(i64, @intCast(iu))): ri
            |> at64(t: l.nodeitems, i: ri): itemraw
            |> cap16(n: itemraw): itemcap
            |> at16(t: a.faileditems, i: itemcap): itemfailed
            |> at64(t: l.nodearms, i: ri): nodearm
            |> at64(t: l.nodeedgefrom, i: ri): edgefrom
            |> edge-arm-at(rows: l.nodearms, edge: edgefrom): edgearm
            |> edge-selected-at(rows: a.nodeselected, edge: edgefrom): edgeselected
            |> edge-selected-at(rows: a.producerarmplus, edge: edgefrom): producerarmplus
            |> route-arm(nodearm, edgefrom, edgearm, edgeselected, producerarmplus): routefit
            |> at64(t: l.nodeverbstarts, i: ri): vstart
            |> at64(t: l.nodeverbends, i: ri): vend
            |> cap-resolve(source, captext, vstart, vend, c: 0, capcount, capnamestarts, capnameends): caprow
            |> cap8v(n: caprow): caprowclamp
            |> pass64(n: a.argcursor): argbase
            |> node-arg-check(source, capfieldtext, nodes: l.argnodes, l.argcount, index: argbase, ri, caprowclamp, capfieldbase, capfieldcounts, fieldnamestarts, fieldnameends, valkinds: l.argvaluekinds, resolveinvocations: l.argresolveinvocations, resolvearms: l.argresolvearms, labelstarts: l.arglabelstarts, labelends: l.arglabelends, a.bindcount, a.bindnodes, a.binddenotations, receiptcount, receiptnodes, receiptdenotations): argcheck
            |> any-positive(n: argcheck.count): hasarg
            |> pass64(n: argcheck.unres): unres
            |> pass64(n: argcheck.fieldmissing): fieldmissing
            |> missing-field-row(fieldmissing): fieldrow
            |> fail-class(caprow, hasarg, unres, fieldrow): failclass
            |> fail-eff(failclass, itemfailed, routefit): fail
            |> disp-fit(failclass, itemfailed, routefit): dispfit
            |> at64(t: l.nodebindingkinds, i: ri): bkind
            |> at64(t: l.nodealiasstarts, i: ri): alstart
            |> at64(t: l.nodealiasends, i: ri): alend
            |> receipt-for(node: ri, r: 0, receiptcount, receiptnodes, receiptdenotations): rdenot
            |> receipt-outcome-for(node: ri, r: 0, receiptcount, receiptnodes, receiptoutcomes): outcomeidentity
            |> arm-for-outcome(identity: outcomeidentity, row: 0, armoutcomes): outcomearm
            |> outcome-fit(nodearm, outcome: outcomeidentity, dispfit): outcomefit
            |> bind-fit(dispfit, bkind, rdenot): bindfit
            |> for(0..@as(usize, @intCast(l.argcount)))
                ! each ai |> arg-hit-at(nodes: l.argnodes, l.argcount, index: argbase + @as(i64, @intCast(ai)), ri): rowhit
                    |> cap64(n: argbase + @as(i64, @intCast(ai))): acur
                    |> at64(t: l.argvaluekinds, i: acur): valkind
                    |> at64(t: l.argresolveinvocations, i: acur): resinv
                    |> at64(t: l.argresolvearms, i: acur): resarm
                    |> receipt-for(node: resinv, r: 0, receiptcount, receiptnodes, receiptdenotations): payloaddenot
                    |> bind-for(node: resinv, b: 0, a.bindcount, a.bindnodes, a.binddenotations): binddenot
                    |> resolved-denot(resarm, payloaddenot, binddenot): introdenot
                    |> at64(t: l.argvaluestarts, i: acur): literalstart
                    |> at64(t: l.argvalueends, i: acur): literalend
                    |> literal-int(source, valkind, start: literalstart, end: literalend): literalvalue
                    |> value-denot(valkind, binddenot: introdenot, literal: literalvalue): denot
                    |> membrane-kind(valkind): dkind
                    |> at64(t: l.arglabelstarts, i: acur): labstart
                    |> at64(t: l.arglabelends, i: acur): labend
                    |> at64(t: l.argfieldstarts, i: acur): accessfstart
                    |> at64(t: l.argfieldends, i: acur): accessfend
                    |> at64(t: l.argfieldcounts, i: acur): accessfcount
                    |> access-base-denot(valkind, binddenot: introdenot): accessbase
                    |> access-field-span(valkind, span: accessfstart): accessstartout
                    |> access-field-span(valkind, span: accessfend): accessendout
                    |> access-field-count(valkind, count: accessfcount): accesscountout
                    |> at8(t: capfieldbase, i: caprowclamp): fbase
                    |> at8(t: capfieldcounts, i: caprowclamp): fcount
                    |> field-resolve(source, capfieldtext, lstart: labstart, lend: labend, base: fbase, count: fcount, f: 0, fieldnamestarts, fieldnameends): rowfield
                    |> darg-fit(dispfit, hasarg: rowhit): dargfit
                    |> copy-access-segments(owner: a.dargcount, sourceowner: argbase + @as(i64, @intCast(ai)), enabled: dargfit, sourcecount: l.argfieldsegmentcount, count: a.dargaccesssegmentcount, overflow: a.dargaccesssegmentoverflow, sourcearguments: l.argfieldsegmentarguments, sourceordinals: l.argfieldsegmentordinals, sourcestarts: l.argfieldsegmentstarts, sourceends: l.argfieldsegmentends, arguments: a.dargaccesssegmentarguments, ordinals: a.dargaccesssegmentordinals, starts: a.dargaccesssegmentstarts, ends: a.dargaccesssegmentends): segs
                    |> cap64(n: a.dargcount): da
                    |> captured {
                        dargcount: a.dargcount + dargfit,
                        argcursor: a.argcursor + rowhit,
                        dargaccesssegmentcount: segs.count,
                        dargaccesssegmentoverflow: segs.overflow,
                        dargaccesssegmentarguments: segs.arguments,
                        dargaccesssegmentordinals: segs.ordinals,
                        dargaccesssegmentstarts: segs.starts,
                        dargaccesssegmentends: segs.ends,
                        dargdispatch[@as(usize, @intCast(da))]: a.dargdispatch[@as(usize, @intCast(da))] * (1 - dargfit) + (a.dispatchcount) * dargfit,
                        dargfieldrows[@as(usize, @intCast(da))]: a.dargfieldrows[@as(usize, @intCast(da))] * (1 - dargfit) + rowfield * dargfit,
                        dargkinds[@as(usize, @intCast(da))]: a.dargkinds[@as(usize, @intCast(da))] * (1 - dargfit) + dkind * dargfit,
                        dargdenotations[@as(usize, @intCast(da))]: a.dargdenotations[@as(usize, @intCast(da))] * (1 - dargfit) + denot * dargfit,
                        dargaccessbasedenotations[@as(usize, @intCast(da))]: a.dargaccessbasedenotations[@as(usize, @intCast(da))] * (1 - dargfit) + accessbase * dargfit,
                        dargaccessfieldstarts[@as(usize, @intCast(da))]: a.dargaccessfieldstarts[@as(usize, @intCast(da))] * (1 - dargfit) + accessstartout * dargfit,
                        dargaccessfieldends[@as(usize, @intCast(da))]: a.dargaccessfieldends[@as(usize, @intCast(da))] * (1 - dargfit) + accessendout * dargfit,
                        dargaccessfieldcounts[@as(usize, @intCast(da))]: a.dargaccessfieldcounts[@as(usize, @intCast(da))] * (1 - dargfit) + accesscountout * dargfit
                    }
            |> cap64(n: a.dispatchcount): di
            |> cap64(n: a.outcomecount): oc
            |> cap64(n: a.bindcount): bi
            |> cap64(n: a.failurecount): fr
            |> captured {
                dispatchcount: a.dispatchcount + dispfit,
                outcomecount: a.outcomecount + outcomefit,
                bindcount: a.bindcount + bindfit,
                failurecount: a.failurecount + fail,
                dispatchnodes[@as(usize, @intCast(di))]: a.dispatchnodes[@as(usize, @intCast(di))] * (1 - dispfit) + ri * dispfit,
                dispatchcaps[@as(usize, @intCast(di))]: a.dispatchcaps[@as(usize, @intCast(di))] * (1 - dispfit) + caprow * dispfit,
                dispatchactivations[@as(usize, @intCast(di))]: a.dispatchactivations[@as(usize, @intCast(di))] * (1 - dispfit) + -1 * dispfit,
                outcomenodes[@as(usize, @intCast(oc))]: a.outcomenodes[@as(usize, @intCast(oc))] * (1 - outcomefit) + ri * outcomefit,
                outcomeidentities[@as(usize, @intCast(oc))]: a.outcomeidentities[@as(usize, @intCast(oc))] * (1 - outcomefit) + outcomeidentity * outcomefit,
                outcomearms[@as(usize, @intCast(oc))]: a.outcomearms[@as(usize, @intCast(oc))] * (1 - outcomefit) + outcomearm * outcomefit,
                outcomedenotations[@as(usize, @intCast(oc))]: a.outcomedenotations[@as(usize, @intCast(oc))] * (1 - outcomefit) + rdenot * outcomefit,
                nodeselected[@as(usize, @intCast(ri))]: a.nodeselected[@as(usize, @intCast(ri))] * (1 - routefit) + routefit,
                producerarmplus[@as(usize, @intCast(ri))]: a.producerarmplus[@as(usize, @intCast(ri))] * (1 - outcomefit) + (outcomearm + 1) * outcomefit,
                bindnodes[@as(usize, @intCast(bi))]: a.bindnodes[@as(usize, @intCast(bi))] * (1 - bindfit) + ri * bindfit,
                bindnamestarts[@as(usize, @intCast(bi))]: a.bindnamestarts[@as(usize, @intCast(bi))] * (1 - bindfit) + alstart * bindfit,
                bindnameends[@as(usize, @intCast(bi))]: a.bindnameends[@as(usize, @intCast(bi))] * (1 - bindfit) + alend * bindfit,
                binddenotations[@as(usize, @intCast(bi))]: a.binddenotations[@as(usize, @intCast(bi))] * (1 - bindfit) + rdenot * bindfit,
                bindactivations[@as(usize, @intCast(bi))]: a.bindactivations[@as(usize, @intCast(bi))] * (1 - bindfit) + -1 * bindfit,
                failurenodes[@as(usize, @intCast(fr))]: a.failurenodes[@as(usize, @intCast(fr))] * (1 - fail) + ri * fail,
                failureclasses[@as(usize, @intCast(fr))]: a.failureclasses[@as(usize, @intCast(fr))] * (1 - fail) + failclass * fail,
                failureactivations[@as(usize, @intCast(fr))]: a.failureactivations[@as(usize, @intCast(fr))] * (1 - fail) + -1 * fail,
                faileditems[@as(usize, @intCast(itemcap))]: a.faileditems[@as(usize, @intCast(itemcap))] * (1 - fail) + fail
            }
    | captured r -> { r.dispatchcount, r.dispatchnodes, r.dispatchcaps, r.dispatchactivations, r.outcomecount, r.outcomenodes, r.outcomeidentities, r.outcomearms, r.outcomedenotations, r.dargcount, r.dargdispatch, r.dargfieldrows, r.dargkinds, r.dargdenotations, r.dargaccessbasedenotations, r.dargaccessfieldstarts, r.dargaccessfieldends, r.dargaccessfieldcounts, r.dargaccesssegmentcount, r.dargaccesssegmentarguments, r.dargaccesssegmentordinals, r.dargaccesssegmentstarts, r.dargaccesssegmentends, r.dargaccesssegmentoverflow, r.bindcount, r.bindnodes, r.bindnamestarts, r.bindnameends, r.binddenotations, r.bindactivations, r.failurecount, r.failurenodes, r.failureclasses, r.failureactivations }
