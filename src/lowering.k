// Aburo lowering — pure Koru execution-input projection over parse evidence.
//
// Lowering normalizes the flat parse projection of aburo/parse_api into the
// executable schedule record the evaluator consumes: ordered invocation
// nodes, binding kinds, typed argument edges, structural reference
// resolution, exact provenance, parse-owned arm metadata carriage, and
// lowering-originated composition refusals. It carries structural facts and
// structural edges only — never
// values, bridge references, minted names, custody facts, contract verdicts,
// or dispatch evidence (concepts/frag-lowering-carries-disposition-never-value).
// Binding kind is source structure: 1 means the program explicitly introduces
// a runtime binding with `: name`, 0 means it does not; complete-program mode
// has no automatic language-visible semantic minting (SPEC §3.1), and whether
// an unbound non-void terminal result is admitted is contract/validation
// pressure lowering never owns (SPEC §4.4).
//
// Input discipline: every fact here is reprojected from aburo/parse_api rows.
// This module never invokes the grammar and never byte-scans source interiors
// to discover structure. The one source-byte read is the resolution join key:
// comparing the exact reference span against exact introduction spans for
// spelling equality. That comparison discovers no structure — both spans and
// both ownership rows are already parse evidence — it is the structural edge
// join itself, the only key the resolution edge can honestly carry until the
// parse seam types spelling identities itself.
//
// Chain-shape approximation, measured against the conformance slice: the
// parse projection resets chain step ordering per line, so a schedule node
// whose scan successor carries the next step in the same scan order is a pipe
// crossing, and a non-root step's producer is the immediately preceding
// schedule row. The narrow leading-arm continuation is normalized through parse-owned
// invocation arm rows and scan order. Broader multi-line items, multi-arm
// scope questions, and cross-item references remain documented pressure,
// not silent correctness.
//
// mode is threaded into parse_api unchanged; lowering behavior here does not
// yet diverge by mode because the oracle pins only mode-0 evidence.

import aburo/parse_api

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

tor cap128 { n: i64 } -> i64
cap128 = switch()
| [n < 0] -> 0
| [n > 127] -> 127
| default -> n

tor at128 { t: [128]i64, i: i64 } -> i64
at128 -> t[@as(usize, @intCast(i))]

tor cap32 { n: i64 } -> i64
cap32 = switch()
| [n < 0] -> 0
| [n > 31] -> 31
| default -> n

tor at64 { t: [64]i64, i: i64 } -> i64
at64 -> t[@as(usize, @intCast(i))]

tor at16 { t: [16]i64, i: i64 } -> i64
at16 -> t[@as(usize, @intCast(i))]

tor at32 { t: [32]i64, i: i64 } -> i64
at32 -> t[@as(usize, @intCast(i))]

tor cape { n: i64 } -> i64
cape = switch()
| [n < 0] -> 0
| [n > 511] -> 511
| default -> n

tor ate { t: [512]i64, i: i64 } -> i64
ate -> t[@as(usize, @intCast(i))]

// A node row is written when its owning item is not composition-refused and
// the fixed 64-row table has room; overflow drops nothing silently here
// because the parse projection itself bounds rows at 64 and counts overflow
// upstream.
tor node-fit { count: i64, accept: i64 } -> i64
node-fit = switch()
| [accept == 1 and count < 64] -> 1
| default -> 0

// Pipe crossing: the scan-adjacent successor row carries the next chain step.
// Steps reset per line in the parse projection, so step adjacency can only
// arise inside one line's chain. A leading arm body is different parse
// evidence: its first invocation is again step 0, but `invocationarms` says
// the row belongs to an arm and scan order places its armless producer
// immediately before it inside the same item. Lowering normalizes only that
// ownership/ordering join into continuation evidence; it does not decide
// outcome routing.
tor pipe-hit { nx: i64, step: i64 } -> i64
pipe-hit = switch()
| [nx == step + 1] -> 1
| default -> 0

tor arm-cross-hit { curarm: i64, nextarm: i64, nextstep: i64, curitem: i64, nextitem: i64 } -> i64
arm-cross-hit = switch()
| [curarm == -1 and nextarm != -1 and nextstep == 0 and curitem == nextitem] -> 1
| default -> 0

tor pipe-any { direct: i64, arm: i64 } -> i64
pipe-any = switch()
| [direct == 1 or arm == 1] -> 1
| default -> 0

tor next-pipes { steps: [64]i64, arms: [64]i64, items: [64]i64, count: i64, ri: i64, step: i64, arm: i64, item: i64 } -> i64
next-pipes = switch()
| [ri + 1 >= count or ri + 1 >= 64] -> 0
| default |> at64(t: steps, i: ri + 1): nx
    |> at64(t: arms, i: ri + 1): nextarm
    |> at64(t: items, i: ri + 1): nextitem
    |> pipe-hit(nx, step): directhit
    |> arm-cross-hit(curarm: arm, nextarm, nextstep: nx, curitem: item, nextitem): armhit
    |> pipe-any(direct: directhit, arm: armhit): v -> v

// Chain edge: a root step outside an arm has no producer; any later chain
// step is fed by the immediately preceding schedule row. The first
// invocation of an arm body is also parse step 0, so its continuation edge
// joins to the nearest preceding armless schedule row in the same item —
// the producer row established by parse scan order. This is structural
// connectivity only, never outcome routing or multi-arm scope semantics.
tor producer-walk { j: i64, item: i64, nodeitems: [64]i64, nodearms: [64]i64 } -> i64
producer-walk = switch()
| [j < 0] -> -1
| default |> at64(t: nodeitems, i: j): nitem
    |> at64(t: nodearms, i: j): narm
    |> if(nitem == item and narm == -1)
        | then -> j
        | else |> producer-walk(j: j - 1, item, nodeitems, nodearms): r -> r

tor producer-for { nodearm: i64, item: i64, schedulenodes: i64, scheduleitems: [64]i64, schedulearms: [64]i64 } -> i64
producer-for = switch()
| [nodearm < 0] -> -1
| default |> producer-walk(j: schedulenodes - 1, item, nodeitems: scheduleitems, nodearms: schedulearms): r -> r

tor edge-for { step: i64, nodecount: i64, item: i64, nodearm: i64, scheduleitems: [64]i64, schedulearms: [64]i64 } -> i64
edge-for = switch()
| [step == 0 and nodearm == -1] -> -1
| [step == 0] |> producer-for(nodearm, item, schedulenodes: nodecount, scheduleitems, schedulearms): r -> r
| default -> nodecount - 1

// One refusal per refused item: invocation rows are scan-ordered with
// non-decreasing item ownership, so the first row seen carrying a refused
// item index is the item's single refusal witness.
tor refusal-inc { refused: i64, item: i64, lastref: i64 } -> i64
refusal-inc = switch()
| [refused == 1 and item != lastref] -> 1
| default -> 0

// Argument rows are scan-ordered by owning invocation. Ownership-aware
// carriage consumes every contiguous row owned by the current invocation; the
// scan cursor is only the starting edge of that owned run, never a one-row
// join.
tor inv-hit { inv: i64, ri: i64 } -> i64
inv-hit = switch()
| [inv == ri] -> 1
| default -> 0

tor pass64 { n: i64 } -> i64
pass64 -> n

tor arg-hit-at { invocations: [64]i64, argcount: i64, index: i64, ri: i64 } -> i64
arg-hit-at = switch()
| [index < 0 or index >= argcount or index >= 64] -> 0
| default |> cap64(n: index): acur
    |> at64(t: invocations, i: acur): inv
    |> inv-hit(inv, ri): v -> v

tor arg-fit { hasarg: i64, accept: i64, count: i64 } -> i64
arg-fit = switch()
| [hasarg == 1 and accept == 1 and count < 64] -> 1
| default -> 0

// Deep field-access segment carriage. Lowering owns refusal compaction, so it
// cannot copy parse owner rows blindly: rows whose owning parse argument was
// refused disappear, while rows for surviving arguments are rewritten to the
// compacted lowering argument row. Parse segment rows already carry their
// logical argument owner; this helper joins on that owner instead of assuming
// one argument per invocation or a fixed-width contiguous segment block.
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

// Spelling equality over two exact evidence spans. This is the resolution
// join key, never interior scanning: both spans are parse-projected facts,
// and no byte is read outside them.
tor spans-equal { source: string, astart: i64, aend: i64, bstart: i64, bend: i64 } -> i64
spans-equal = switch()
| [astart < 0 or bstart < 0] -> 0
| [aend - astart != bend - bstart] -> 0
| [astart >= aend] -> 1
| [source[@intCast(astart)] != source[@intCast(bstart)]] -> 0
| default |> spans-equal(source, astart: astart + 1, aend, bstart: bstart + 1, bend): r -> r

// Structural resolution: walk the schedule rows preceding the consuming node
// and join the reference to the nearest preceding introduction in the same
// item whose spelling matches exactly. Resolution is the edge only — which
// introduction site the reference joins — never a value, a bridge reference,
// or a minted name. Rows at or after the consumer are never visible to it
// because dataflow crosses pipes forward only. Unresolved references carry
// row -1: external/prior-turn visibility is runtime/session evidence, not a
// lowering fact.
//
// Arm payload introductions are introduction sites too. For the narrow
// leading-arm vertical the candidate is exact and ownership-aware: when no
// preceding explicit invocation alias resolves, a reference inside an arm
// body may join that same arm's payload spelling. The invocation half of the
// edge is the armless producer row joined from parse scan order; the arm half
// is the stable parse arm row. This says nothing about shadowing or multiple
// arms.
tor resolve-finish { source: string, best: i64, beststart: i64, bestend: i64, arm: i64, producer: i64, refstart: i64, refend: i64, armpayloadstarts: [32]i64, armpayloadends: [32]i64 } -> { row: i64, start: i64, end: i64, arm: i64 }
resolve-finish = switch()
| [best != -1] -> { row: best, start: beststart, end: bestend, arm: -1 }
| [arm < 0 or producer < 0] -> { row: -1, start: -1, end: -1, arm: -1 }
| default |> cap32(n: arm): armcap
    |> at32(t: armpayloadstarts, i: armcap): pstart
    |> at32(t: armpayloadends, i: armcap): pend
    |> spans-equal(source, astart: refstart, aend: refend, bstart: pstart, bend: pend): eq
    |> if(eq == 1 and pstart != -1)
        | then -> { row: producer, start: pstart, end: pend, arm }
        | else -> { row: -1, start: -1, end: -1, arm: -1 }

tor resolve-walk { source: string, j: i64, limit: i64, item: i64, refstart: i64, refend: i64, best: i64, beststart: i64, bestend: i64, scheduleitems: [64]i64, aliasstarts: [64]i64, aliasends: [64]i64, arm: i64, producer: i64, armpayloadstarts: [32]i64, armpayloadends: [32]i64 } -> { row: i64, start: i64, end: i64, arm: i64 }
resolve-walk = switch()
| [j >= limit] |> resolve-finish(source, best, beststart, bestend, arm, producer, refstart, refend, armpayloadstarts, armpayloadends): r -> r
| default |> at64(t: aliasstarts, i: j): alstart
    |> at64(t: aliasends, i: j): alend
    |> at64(t: scheduleitems, i: j): nitem
    |> spans-equal(source, astart: refstart, aend: refend, bstart: alstart, bend: alend): eq
    |> if(eq == 1 and nitem == item and alstart != -1)
        | then |> resolve-walk(source, j: j + 1, limit, item, refstart, refend, best: j, beststart: alstart, bestend: alend, scheduleitems, aliasstarts, aliasends, arm, producer, armpayloadstarts, armpayloadends): r -> r
        | else |> resolve-walk(source, j: j + 1, limit, item, refstart, refend, best, beststart, bestend, scheduleitems, aliasstarts, aliasends, arm, producer, armpayloadstarts, armpayloadends): r -> r

tor binding-kind { bindstart: i64 } -> i64
binding-kind = switch()
| [bindstart != -1] -> 1
| default -> 0

tor zero-lowering { } -> { nodeitems: [64]i64, nodearms: [64]i64, nodesteps: [64]i64, nodeverbstarts: [64]i64, nodeverbends: [64]i64, nodecallstarts: [64]i64, nodecallends: [64]i64, nodealiasstarts: [64]i64, nodealiasends: [64]i64, nodebindingkinds: [64]i64, nodepipes: [64]i64, nodeedgefrom: [64]i64, argnodes: [64]i64, arglabelstarts: [64]i64, arglabelends: [64]i64, argsepstarts: [64]i64, argsepends: [64]i64, argvaluekinds: [64]i64, argvaluestarts: [64]i64, argvalueends: [64]i64, argcommastarts: [64]i64, argcommaends: [64]i64, argresolveinvocations: [64]i64, argresolvearms: [64]i64, argresolvestarts: [64]i64, argresolveends: [64]i64, argfieldstarts: [64]i64, argfieldends: [64]i64, argfieldcounts: [64]i64 }
zero-lowering -> { nodeitems: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, nodearms: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, nodesteps: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, nodeverbstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, nodeverbends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, nodecallstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, nodecallends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, nodealiasstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, nodealiasends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, nodebindingkinds: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, nodepipes: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, nodeedgefrom: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argnodes: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, arglabelstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, arglabelends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argsepstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argsepends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argvaluekinds: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argvaluestarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argvalueends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argcommastarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argcommaends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argresolveinvocations: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argresolvearms: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argresolvestarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argresolveends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argfieldstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argfieldends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argfieldcounts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 } }

// Lower one source turn into the flat execution-input record. Items the parse
// projection marks as unbound-chain crossings are lowering-originated
// composition refusals: hidden dataflow may not run, so the illegal
// composition yields no executable schedule rows and no typed argument rows
// for the item, and exactly one refusal per item. Whether the producer of
// such a chain may still schedule as a bare item is spec-open; the oracle
// pins the conservative empty-schedule reading implemented here.

// ===== L02/L03 capture-skeleton and expression carriage =====
// Capture seed/write rows, expression trees, and the two static composition
// refusals (unqualified capture write C-057, capture root collision C-061)
// are lowering-owned per the evaluator-state-arithmetic design: both are
// detectable without execution, so they never reach the evaluator as
// failure rows. Unqualified writes are suppressed from the executable write
// evidence entirely — a write row that may not run is a lie about the
// schedule. writeroots is the structural resolution edge from a write row
// to the capture row its qualified target path names, joined by exact
// spelling comparison over source bytes — the only honest key until the
// parse seam types spelling identities, same discipline as resolve-walk.

tor carriage-fit-under { count: i64, cap: i64 } -> i64
carriage-fit-under = switch()
| [count < cap] -> 1
| default -> 0

tor spell-eq-walk { source: string, ai: i64, aend: i64, bi: i64, bend: i64 } -> i64
spell-eq-walk = switch()
| [ai >= aend and bi >= bend] -> 1
| [ai >= aend or bi >= bend] -> 0
| [source[@intCast(ai)] != source[@intCast(bi)]] -> 0
| default |> spell-eq-walk(source, ai: ai + 1, aend, bi: bi + 1, bend): r -> r

tor spell-eq { source: string, astart: i64, aend: i64, bstart: i64, bend: i64 } -> i64
spell-eq = switch()
| [aend - astart != bend - bstart] -> 0
| default |> spell-eq-walk(source, ai: astart, aend, bi: bstart, bend): r -> r

// First dot byte at bracket depth zero inside a path span, or -1. The path
// is already grammar-accepted structure; this only re-slices the root/field
// segment boundary. Indexed segments carry expressions inside the brackets,
// and those expressions can nest dotted leaves of their own —
// powers[powers.count - 1].value — whose dots belong to the index interior,
// never to the path structure. A first-dot scan mistook the index-interior
// dot for the field separator, resolving the field segment as the garbage
// span count - 1].value to slot -1; the evaluator then read one cell behind
// the honest row. Bracket-free spans scan exactly as a first-dot scan did.
tor path-dot-walk { source: string, i: i64, end: i64 } -> i64
path-dot-walk = path-dot-depth-walk(source, i, end, depth: 0): r -> r

tor path-dot-depth-walk { source: string, i: i64, end: i64, depth: i64 } -> i64
path-dot-depth-walk = switch()
| [i >= end] -> -1
| [source[@intCast(i)] == 46 and depth == 0] -> i
| default |> pass64(n: if(source[@intCast(i)] == 91) 1 else if(source[@intCast(i)] == 93) -1 else 0): dd
    |> path-dot-depth-walk(source, i: i + 1, end, depth: depth + dd): r -> r

// Resolve the root segment of one qualified write path against the capture
// root rows by exact spelling. Returns the capture row or -1.
tor writeroot-walk { source: string, rootstart: i64, rootend: i64, j: i64, capcount: i64, capnamestarts: [32]i64, capnameends: [32]i64 } -> i64
writeroot-walk = switch()
| [j >= capcount or j >= 32] -> -1
| default |> at32(t: capnamestarts, i: j): ns
    |> at32(t: capnameends, i: j): ne
    |> spell-eq(source, astart: rootstart, aend: rootend, bstart: ns, bend: ne): hit
    |> if(hit == 1)
        | then -> j
        | else |> writeroot-walk(source, rootstart, rootend, j: j + 1, capcount, capnamestarts, capnameends): r -> r

tor collision-walk { source: string, i: i64, j: i64, capcount: i64, capnamestarts: [32]i64, capnameends: [32]i64 } -> i64
collision-walk = switch()
| [i >= capcount or i >= 32] -> 0
| [j >= capcount or j >= 32] |> collision-walk(source, i: i + 1, j: i + 2, capcount, capnamestarts, capnameends): r -> r
| default |> at32(t: capnamestarts, i): as_
    |> at32(t: capnameends, i): ae
    |> at32(t: capnamestarts, i: j): bs
    |> at32(t: capnameends, i: j): be
    |> spell-eq(source, astart: as_, aend: ae, bstart: bs, bend: be): hit
    |> if(hit == 1)
        | then -> 1
        | else |> collision-walk(source, i, j: j + 1, capcount, capnamestarts, capnameends): r -> r

// Copy the parse projection's capture evidence into execution-input rows.
// Qualified writes copy with their root resolution edge; unqualified writes
// are composition-refused and dropped. Capture rows pass through; a root
// collision adds exactly one refusal for the colliding pair class.
tor cap-carriage { source: string, capcount: i64, capitems: [32]i64, capnamestarts: [32]i64, capnameends: [32]i64, seedcount: i64, writecount: i64, writeitems: [64]i64, writeblocks: [64]i64, writeordinals: [64]i64, writepathstarts: [64]i64, writepathends: [64]i64, writequalifieds: [64]i64, writerhsexprs: [64]i64 } -> { writecount: i64, writeitems: [64]i64, writeblocks: [64]i64, writeordinals: [64]i64, writepathkinds: [64]i64, writepathstarts: [64]i64, writepathends: [64]i64, writeroots: [64]i64, writerhsexprs: [64]i64, refusals: i64 }

cap-carriage = capture {
    count: 0[i64], refusals: 0[i64],
    writeitems: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeblocks: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeordinals: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writepathkinds: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writepathstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writepathends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeroots: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writerhsexprs: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
}
! as a |> for(0..@as(usize, @intCast(writecount)))
    ! each wi |> at64(t: writequalifieds, i: @as(i64, @intCast(wi))): qual
        |> at64(t: writepathstarts, i: @as(i64, @intCast(wi))): ps
        |> at64(t: writepathends, i: @as(i64, @intCast(wi))): pe
        |> path-dot-walk(source, i: ps, end: pe): dotat
        |> writeroot-walk(source, rootstart: ps, rootend: if(dotat == -1) pe else dotat, j: 0, capcount, capnamestarts, capnameends): rootrow
        |> cap64(n: a.count): wslot
        |> carriage-fit-under(a.count, cap: 64): wfit
        |> at64(t: writeitems, i: @as(i64, @intCast(wi))): srcitem
        |> at64(t: writeblocks, i: @as(i64, @intCast(wi))): srcblock
        |> at64(t: writeordinals, i: @as(i64, @intCast(wi))): srcord
        |> at64(t: writerhsexprs, i: @as(i64, @intCast(wi))): srcrhs
        |> captured {
            count: a.count + qual,
            refusals: a.refusals + (1 - qual),
            writeitems[@as(usize, @intCast(wslot))]: a.writeitems[@as(usize, @intCast(wslot))] * (1 - qual * wfit) + srcitem * qual * wfit,
            writeblocks[@as(usize, @intCast(wslot))]: a.writeblocks[@as(usize, @intCast(wslot))] * (1 - qual * wfit) + srcblock * qual * wfit,
            writeordinals[@as(usize, @intCast(wslot))]: a.writeordinals[@as(usize, @intCast(wslot))] * (1 - qual * wfit) + srcord * qual * wfit,
            writepathkinds[@as(usize, @intCast(wslot))]: a.writepathkinds[@as(usize, @intCast(wslot))] * (1 - qual * wfit) + 1 * qual * wfit,
            writepathstarts[@as(usize, @intCast(wslot))]: a.writepathstarts[@as(usize, @intCast(wslot))] * (1 - qual * wfit) + ps * qual * wfit,
            writepathends[@as(usize, @intCast(wslot))]: a.writepathends[@as(usize, @intCast(wslot))] * (1 - qual * wfit) + pe * qual * wfit,
            writeroots[@as(usize, @intCast(wslot))]: a.writeroots[@as(usize, @intCast(wslot))] * (1 - qual * wfit) + rootrow * qual * wfit,
            writerhsexprs[@as(usize, @intCast(wslot))]: a.writerhsexprs[@as(usize, @intCast(wslot))] * (1 - qual * wfit) + srcrhs * qual * wfit
        }
| captured r |> collision-walk(source, i: 0, j: 1, capcount, capnamestarts, capnameends): collision -> { writecount: r.count, r.writeitems, r.writeblocks, r.writeordinals, r.writepathkinds, r.writepathstarts, r.writepathends, r.writeroots, r.writerhsexprs, refusals: r.refusals + collision }



// ===== L04/L06/L08 control/store carriage =====
// Control and store rows carry into the execution-input record with three
// structural resolution edges and four lowering-owned composition refusals.
// insertstores joins insertion root spellings to store rows; storewriteroots
// joins the root segment of each indexed write path to its store row;
// guardarms joins guard rows to their arm rows by exact numeric line-span
// equality (both spans are parse evidence — no byte reading for that join).
// Unqualified (unindexed or fieldless) stored-write paths are composition-
// refused and dropped from executable rows, one refusal per suppressed row —
// the C-054 discipline mirroring C-057. Store root collisions inside the
// store namespace and across the capture/store state-container namespace are
// one refusal per colliding pair class (C-059/C-060/C-061). Block-bodied
// `for` lines (C-018) and non-final `default` switch arms add one refusal
// per offending line/arm.

tor storeroot-walk { source: string, rootstart: i64, rootend: i64, j: i64, storecount: i64, storenamestarts: [16]i64, storenameends: [16]i64 } -> i64
storeroot-walk = switch()
| [j >= storecount or j >= 16] -> -1
| default |> at16(t: storenamestarts, i: j): ns
    |> at16(t: storenameends, i: j): ne
    |> spell-eq(source, astart: rootstart, aend: rootend, bstart: ns, bend: ne): hit
    |> if(hit == 1)
        | then -> j
        | else |> storeroot-walk(source, rootstart, rootend, j: j + 1, storecount, storenamestarts, storenameends): r -> r

// First `[` or `.` byte inside a path span terminates the root segment.
tor root-end-walk { source: string, i: i64, end: i64 } -> i64
root-end-walk = switch()
| [i >= end] -> end
| [source[@intCast(i)] == 91 or source[@intCast(i)] == 46] -> i
| default |> root-end-walk(source, i: i + 1, end): r -> r

tor storecollision-walk { source: string, i: i64, j: i64, storecount: i64, storenamestarts: [16]i64, storenameends: [16]i64 } -> i64
storecollision-walk = switch()
| [i >= storecount or i >= 16] -> 0
| [j >= storecount or j >= 16] |> storecollision-walk(source, i: i + 1, j: i + 2, storecount, storenamestarts, storenameends): r -> r
| default |> at16(t: storenamestarts, i): as_
    |> at16(t: storenameends, i): ae
    |> at16(t: storenamestarts, i: j): bs
    |> at16(t: storenameends, i: j): be
    |> spell-eq(source, astart: as_, aend: ae, bstart: bs, bend: be): hit
    |> if(hit == 1)
        | then -> 1
        | else |> storecollision-walk(source, i, j: j + 1, storecount, storenamestarts, storenameends): r -> r

tor crosscollision-walk { source: string, i: i64, j: i64, capcount: i64, storecount: i64, capnamestarts: [32]i64, capnameends: [32]i64, storenamestarts: [16]i64, storenameends: [16]i64 } -> i64
crosscollision-walk = switch()
| [i >= capcount or i >= 32] -> 0
| [j >= storecount or j >= 16] |> crosscollision-walk(source, i: i + 1, j: 0, capcount, storecount, capnamestarts, capnameends, storenamestarts, storenameends): r -> r
| default |> at32(t: capnamestarts, i): as_
    |> at32(t: capnameends, i): ae
    |> at16(t: storenamestarts, i: j): bs
    |> at16(t: storenameends, i: j): be
    |> spell-eq(source, astart: as_, aend: ae, bstart: bs, bend: be): hit
    |> if(hit == 1)
        | then -> 1
        | else |> crosscollision-walk(source, i, j: j + 1, capcount, storecount, capnamestarts, capnameends, storenamestarts, storenameends): r -> r

// Exact spelling match of an arm name span against the literal `default`.
tor is-default-spell { source: string, start: i64, end: i64 } -> i64
is-default-spell = switch()
| [end - start != 7] -> 0
| [source[@intCast(start)] != 100] -> 0
| [source[@intCast(start + 1)] != 101] -> 0
| [source[@intCast(start + 2)] != 102] -> 0
| [source[@intCast(start + 3)] != 97] -> 0
| [source[@intCast(start + 4)] != 117] -> 0
| [source[@intCast(start + 5)] != 108] -> 0
| [source[@intCast(start + 6)] != 116] -> 0
| default -> 1

// One refusal per `default` arm that is not the final arm of its owning item.
tor nonfinal-inner { i: i64, j: i64, armcount: i64, armitems: [32]i64, armstarts: [32]i64, kindstarts: [32]i64, item: i64, indent: i64 } -> i64
nonfinal-inner = switch()
| [j >= armcount or j >= 32] -> 0
| default |> at32(t: armitems, i: j): aj
    |> at32(t: armstarts, i: j): astart
    |> at32(t: kindstarts, i: j): kstart
    |> if(j > i and kstart - astart < indent)
        | then -> 0
        | else |> if(aj == item and j > i and kstart - astart == indent)
            | then -> 1
            | else |> nonfinal-inner(i, j: j + 1, armcount, armitems, armstarts, kindstarts, item, indent): r -> r

tor nonfinal-walk { source: string, i: i64, armcount: i64, armitems: [32]i64, armstarts: [32]i64, kindstarts: [32]i64, namestarts: [32]i64, nameends: [32]i64 } -> i64
nonfinal-walk = switch()
| [i >= armcount or i >= 32] -> 0
| default |> at32(t: namestarts, i): ns
    |> at32(t: nameends, i): ne
    |> is-default-spell(source, start: ns, end: ne): isdef
    |> at32(t: armitems, i): ai
    |> at32(t: armstarts, i): astart
    |> at32(t: kindstarts, i): kstart
    |> nonfinal-inner(i, j: 0, armcount, armitems, armstarts, kindstarts, item: ai, indent: kstart - astart): later
    |> if(isdef == 1 and later == 1)
        | then |> nonfinal-walk(source, i: i + 1, armcount, armitems, armstarts, kindstarts, namestarts, nameends): r -> 1 + r
        | else |> nonfinal-walk(source, i: i + 1, armcount, armitems, armstarts, kindstarts, namestarts, nameends): r -> r

// Guard-to-arm join: exact numeric line-span equality against arm rows.
tor guardarm-walk { gstart: i64, gend: i64, j: i64, armcount: i64, armstarts: [32]i64, armends: [32]i64 } -> i64
guardarm-walk = switch()
| [j >= armcount or j >= 32] -> -1
| default |> at32(t: armstarts, i: j): as_
    |> at32(t: armends, i: j): ae
    |> if(as_ == gstart and ae == gend)
        | then -> j
        | else |> guardarm-walk(gstart, gend, j: j + 1, armcount, armstarts, armends): r -> r

// insertstores resolution edge over insertion rows.
tor insert-resolve-all { source: string, insertcount: i64, insertnamestarts: [16]i64, insertnameends: [16]i64, storecount: i64, storenamestarts: [16]i64, storenameends: [16]i64 } -> [16]i64
insert-resolve-all = capture { rows: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 } }
! as a |> for(0..@as(usize, @intCast(insertcount)))
    ! each ui |> cap16(n: @as(i64, @intCast(ui))): slot
        |> at16(t: insertnamestarts, i: slot): ns
        |> at16(t: insertnameends, i: slot): ne
        |> storeroot-walk(source, rootstart: ns, rootend: ne, j: 0, storecount, storenamestarts, storenameends): hit
        |> captured {
            rows[@as(usize, @intCast(slot))]: hit
        }
| captured r -> r.rows

// guardarms resolution edge over guard rows.
tor guard-resolve-all { guardcount: i64, guardlinestarts: [32]i64, guardlineends: [32]i64, armcount: i64, armstarts: [32]i64, armends: [32]i64 } -> [32]i64
guard-resolve-all = capture { rows: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 } }
! as a |> for(0..@as(usize, @intCast(guardcount)))
    ! each ui |> cap32(n: @as(i64, @intCast(ui))): slot
        |> at32(t: guardlinestarts, i: slot): gs
        |> at32(t: guardlineends, i: slot): ge
        |> guardarm-walk(gstart: gs, gend: ge, j: 0, armcount, armstarts, armends): hit
        |> captured {
            rows[@as(usize, @intCast(slot))]: hit
        }
| captured r -> r.rows

// Stored-write carriage. Qualified (indexed + fielded) write rows copy with
// their store-root resolution edge; unqualified rows are composition-refused
// and dropped, one refusal per row — a write row that may not run is a lie
// about the schedule.
tor storewrite-carriage { source: string, storewritecount: i64, storewriteitems: [64]i64, storewriteblocks: [64]i64, storewriteordinals: [64]i64, storewritepathstarts: [64]i64, storewritepathends: [64]i64, storewritequalifieds: [64]i64, storewriteindexexprs: [64]i64, storewriterhsexprs: [64]i64, storecount: i64, storenamestarts: [16]i64, storenameends: [16]i64 } -> { writecount: i64, writeitems: [64]i64, writeblocks: [64]i64, writeordinals: [64]i64, writepathstarts: [64]i64, writepathends: [64]i64, writeindexexprs: [64]i64, writerhsexprs: [64]i64, writeroots: [64]i64, refusals: i64 }
storewrite-carriage = capture {
    count: 0[i64], refusals: 0[i64],
    writeitems: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeblocks: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeordinals: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writepathstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writepathends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeindexexprs: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writerhsexprs: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeroots: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
}
! as a |> for(0..@as(usize, @intCast(storewritecount)))
    ! each wi |> cap64(n: @as(i64, @intCast(wi))): src
        |> at64(t: storewritequalifieds, i: src): qual
        |> carriage-fit-under(a.count, cap: 64): wfit
        |> cap64(n: a.count): wslot
        |> at64(t: storewriteitems, i: src): srcitem
        |> at64(t: storewriteblocks, i: src): srcblock
        |> at64(t: storewriteordinals, i: src): srcord
        |> at64(t: storewritepathstarts, i: src): srcps
        |> at64(t: storewritepathends, i: src): srcpe
        |> at64(t: storewriteindexexprs, i: src): srcidx
        |> at64(t: storewriterhsexprs, i: src): srcrhs
        |> root-end-walk(source, i: srcps, end: srcpe): rootend
        |> storeroot-walk(source, rootstart: srcps, rootend, j: 0, storecount, storenamestarts, storenameends): rootrow
        |> captured {
            count: a.count + qual,
            refusals: a.refusals + (1 - qual),
            writeitems[@as(usize, @intCast(wslot))]: a.writeitems[@as(usize, @intCast(wslot))] * (1 - qual * wfit) + srcitem * qual * wfit,
            writeblocks[@as(usize, @intCast(wslot))]: a.writeblocks[@as(usize, @intCast(wslot))] * (1 - qual * wfit) + srcblock * qual * wfit,
            writeordinals[@as(usize, @intCast(wslot))]: a.writeordinals[@as(usize, @intCast(wslot))] * (1 - qual * wfit) + srcord * qual * wfit,
            writepathstarts[@as(usize, @intCast(wslot))]: a.writepathstarts[@as(usize, @intCast(wslot))] * (1 - qual * wfit) + srcps * qual * wfit,
            writepathends[@as(usize, @intCast(wslot))]: a.writepathends[@as(usize, @intCast(wslot))] * (1 - qual * wfit) + srcpe * qual * wfit,
            writeindexexprs[@as(usize, @intCast(wslot))]: a.writeindexexprs[@as(usize, @intCast(wslot))] * (1 - qual * wfit) + srcidx * qual * wfit,
            writerhsexprs[@as(usize, @intCast(wslot))]: a.writerhsexprs[@as(usize, @intCast(wslot))] * (1 - qual * wfit) + srcrhs * qual * wfit,
            writeroots[@as(usize, @intCast(wslot))]: a.writeroots[@as(usize, @intCast(wslot))] * (1 - qual * wfit) + rootrow * qual * wfit
        }
| captured r -> { writecount: r.count, r.writeitems, r.writeblocks, r.writeordinals, r.writepathstarts, r.writepathends, r.writeindexexprs, r.writerhsexprs, r.writeroots, r.refusals }

// Control-parent ownership for arm-bodied nested control. The parent edge is
// structural lowering evidence: the nearest preceding arm in the same item
// whose marker indentation is strictly smaller. Top-level host arms carry -1.
tor arm-parent-back { row: i64, scan: i64, item: i64, indent: i64, armcount: i64, armitems: [32]i64, armstarts: [32]i64, kindstarts: [32]i64 } -> i64
arm-parent-back = switch()
| [scan < 0 or scan >= armcount or scan >= 32] -> -1
| default |> cap32(n: scan): sc
    |> at32(t: armitems, i: sc): si
    |> at32(t: armstarts, i: sc): ss
    |> at32(t: kindstarts, i: sc): sk
    |> pass64(n: sk - ss): sindent
    |> if(si != item)
        | then -> -1
        | else |> if(scan < row and sindent < indent)
            | then -> scan
            | else |> arm-parent-back(row, scan: scan - 1, item, indent, armcount, armitems, armstarts, kindstarts): r -> r

tor armparents-all { armcount: i64, armitems: [32]i64, armstarts: [32]i64, kindstarts: [32]i64 } -> [32]i64
armparents-all = neg32j(): z
    |> capture { parents: z }
    ! as a |> for(0..32)
        ! each ru |> pass64(n: @as(i64, @intCast(ru))): row
            |> cap32(n: row): rc
            |> at32(t: armitems, i: rc): item
            |> at32(t: armstarts, i: rc): astart
            |> at32(t: kindstarts, i: rc): kstart
            |> pass64(n: kstart - astart): indent
            |> pass64(n: if(row < armcount) 1 else 0): live
            |> arm-parent-back(row, scan: row - 1, item, indent, armcount, armitems, armstarts, kindstarts): parent
            |> pass64(n: if(live == 1) parent else -1): outv
            |> set32j(xs: a.parents, index: row, value: outv): parents2
            |> captured { parents: parents2 }
    | captured r -> r.parents

pub tor lower { source: string, mode: i64 } -> { nodecount: i64, nodeitems: [64]i64, nodearms: [64]i64, nodesteps: [64]i64, nodeverbstarts: [64]i64, nodeverbends: [64]i64, nodecallstarts: [64]i64, nodecallends: [64]i64, nodealiasstarts: [64]i64, nodealiasends: [64]i64, nodebindingkinds: [64]i64, nodepipes: [64]i64, nodeedgefrom: [64]i64, argcount: i64, argnodes: [64]i64, arglabelstarts: [64]i64, arglabelends: [64]i64, argsepstarts: [64]i64, argsepends: [64]i64, argvaluekinds: [64]i64, argvaluestarts: [64]i64, argvalueends: [64]i64, argcommastarts: [64]i64, argcommaends: [64]i64, argresolveinvocations: [64]i64, argresolvearms: [64]i64, argresolvestarts: [64]i64, argresolveends: [64]i64, argfieldstarts: [64]i64, argfieldends: [64]i64, argfieldcounts: [64]i64, argfieldsegmentcount: i64, argfieldsegmentarguments: [64]i64, argfieldsegmentordinals: [64]i64, argfieldsegmentstarts: [64]i64, argfieldsegmentends: [64]i64, argfieldsegmentoverflow: i64, armcount: i64, armitems: [32]i64, armkinds: [32]i64, armcontrolparents: [32]i64, armstarts: [32]i64, armends: [32]i64, kindstarts: [32]i64, kindends: [32]i64, namestarts: [32]i64, nameends: [32]i64, payloadstarts: [32]i64, payloadends: [32]i64, bodystarts: [32]i64, bodyends: [32]i64, armoverflow: i64, refusalcount: i64, nodeoverflow: i64, argoverflow: i64, exproverflow: i64, capcount: i64, capitems: [32]i64, capnamestarts: [32]i64, capnameends: [32]i64, seedcount: i64, seedcaptures: [128]i64, seedordinals: [128]i64, seedfieldstarts: [128]i64, seedfieldends: [128]i64, seedexprs: [128]i64, writecount: i64, writeitems: [64]i64, writeblocks: [64]i64, writeordinals: [64]i64, writepathkinds: [64]i64, writepathstarts: [64]i64, writepathends: [64]i64, writeroots: [64]i64, writerhsexprs: [64]i64, exprcount: i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, guardcount: i64, guardlinestarts: [32]i64, guardlineends: [32]i64, guardcmpopers: [32]i64, guardlefts: [32]i64, guardrights: [32]i64, guardarms: [32]i64, forcount: i64, foritems: [16]i64, forlinestarts: [16]i64, forlineends: [16]i64, forloexprs: [16]i64, forhiexprs: [16]i64, forblockcount: i64, storecount: i64, storeitems: [16]i64, storenamestarts: [16]i64, storenameends: [16]i64, storecapstarts: [16]i64, storecapends: [16]i64, storefieldcount: i64, storefieldstores: [64]i64, storefieldordinals: [64]i64, storefieldstarts: [64]i64, storefieldends: [64]i64, insertcount: i64, insertitems: [16]i64, insertnamestarts: [16]i64, insertnameends: [16]i64, insertstores: [16]i64, insertfieldcount: i64, insertfieldinserts: [64]i64, insertfieldordinals: [64]i64, insertfieldstarts: [64]i64, insertfieldends: [64]i64, insertfieldexprs: [64]i64, storewritecount: i64, storewriteitems: [64]i64, storewriteblocks: [64]i64, storewriteordinals: [64]i64, storewritepathstarts: [64]i64, storewritepathends: [64]i64, storewriteindexexprs: [64]i64, storewriterhsexprs: [64]i64, storewriteroots: [64]i64 }

lower = aburo/parse_api:parse(source, mode): p
    |> zero-lowering(): z
    |> aburo/parse_api:ctl-second-pass(source, p.itemcount, p.itemstarts, seedexprcount: p.exprcount, seedexproverflow: p.exproverflow, seedexpropers: p.expropers, seedexprlefts: p.exprlefts, seedexprrights: p.exprrights, seedexprleafkinds: p.exprleafkinds, seedexprleafstarts: p.exprleafstarts, seedexprleafends: p.exprleafends): cp
    |> capture { refusalcount: 0[i64], nodecount: 0[i64], argcount: 0[i64], argcursor: 0[i64], argfieldsegmentcount: 0[i64], argfieldsegmentoverflow: 0[i64], argfieldsegmentarguments: z.argfieldcounts, argfieldsegmentordinals: z.argfieldcounts, argfieldsegmentstarts: z.argfieldcounts, argfieldsegmentends: z.argfieldcounts, lastrefitem: -1[i64], z.nodeitems, z.nodearms, z.nodesteps, z.nodeverbstarts, z.nodeverbends, z.nodecallstarts, z.nodecallends, z.nodealiasstarts, z.nodealiasends, z.nodebindingkinds, z.nodepipes, z.nodeedgefrom, z.argnodes, z.arglabelstarts, z.arglabelends, z.argsepstarts, z.argsepends, z.argvaluekinds, z.argvaluestarts, z.argvalueends, argcommastarts: z.argfieldcounts, argcommaends: z.argfieldcounts, z.argresolveinvocations, z.argresolvearms, z.argresolvestarts, z.argresolveends, z.argfieldstarts, z.argfieldends, z.argfieldcounts }
    ! as a |> for(0..@as(usize, @intCast(p.invocationcount)))
        ! each iu |> cap64(n: @as(i64, @intCast(iu))): ri
            |> at64(t: p.invocationitems, i: ri): itemraw
            |> cap16(n: itemraw): itemcap
            |> at16(t: p.itemunboundchain, i: itemcap): refused
            |> node-fit(count: a.nodecount, accept: 1 - refused): nodefit
            |> cap64(n: a.nodecount): nodecap
            |> at64(t: p.invocationsteps, i: ri): step
            |> at64(t: p.invocationarms, i: ri): nodearm
            |> next-pipes(steps: p.invocationsteps, arms: p.invocationarms, items: p.invocationitems, count: p.invocationcount, ri, step, arm: nodearm, item: itemraw): pipes
            |> edge-for(step, a.nodecount, item: itemraw, nodearm, scheduleitems: a.nodeitems, schedulearms: a.nodearms): edgefrom
            |> refusal-inc(refused, item: itemraw, lastref: a.lastrefitem): refinc
            |> at64(t: p.verbstarts, i: ri): vstart
            |> at64(t: p.verbends, i: ri): vend
            |> at64(t: p.callstarts, i: ri): cstart
            |> at64(t: p.callends, i: ri): cend
            |> at64(t: p.bindstarts, i: ri): bstartv
            |> at64(t: p.bindends, i: ri): bendv
            |> binding-kind(bindstart: bstartv): bkind
            |> producer-for(nodearm, item: itemraw, schedulenodes: a.nodecount, scheduleitems: a.nodeitems, schedulearms: a.nodearms): producer
            |> pass64(n: a.argcursor): argbase
            |> for(0..@as(usize, @intCast(p.argumentcount)))
                ! each ai |> arg-hit-at(invocations: p.argumentinvocations, argcount: p.argumentcount, index: argbase + @as(i64, @intCast(ai)), ri): hasarg
                    |> arg-fit(hasarg, accept: 1 - refused, count: a.argcount): argfit
                    |> cap64(n: a.argcount): argumentrow
                    |> cap64(n: argbase + @as(i64, @intCast(ai))): acur
                    |> at64(t: p.argumentreferencestarts, i: acur): refstart
                    |> at64(t: p.argumentreferenceends, i: acur): refend
                    |> at64(t: p.argumentlabelstarts, i: acur): labstart
                    |> at64(t: p.argumentlabelends, i: acur): labend
                    |> at64(t: p.argumentseparatorstarts, i: acur): sepstart
                    |> at64(t: p.argumentseparatorends, i: acur): sepend
                    |> at64(t: p.argumentvaluekinds, i: acur): valkind
                    |> at64(t: p.argumentvaluestarts, i: acur): valstart
                    |> at64(t: p.argumentvalueends, i: acur): valend
                    |> at64(t: p.argumentcommastarts, i: acur): commastart
                    |> at64(t: p.argumentcommaends, i: acur): commaend
                    |> at64(t: p.argumentfieldstarts, i: acur): fstart
                    |> at64(t: p.argumentfieldends, i: acur): fend
                    |> at64(t: p.argumentfieldcounts, i: acur): fcount
                    |> copy-access-segments(owner: a.argcount, sourceowner: argbase + @as(i64, @intCast(ai)), enabled: hasarg * (1 - refused), sourcecount: p.argumentfieldsegmentcount, count: a.argfieldsegmentcount, overflow: a.argfieldsegmentoverflow, sourcearguments: p.argumentfieldsegmentarguments, sourceordinals: p.argumentfieldsegmentordinals, sourcestarts: p.argumentfieldsegmentstarts, sourceends: p.argumentfieldsegmentends, arguments: a.argfieldsegmentarguments, ordinals: a.argfieldsegmentordinals, starts: a.argfieldsegmentstarts, ends: a.argfieldsegmentends): segs
                    |> resolve-walk(source, j: 0, limit: a.nodecount, item: itemraw, refstart, refend, best: -1, beststart: -1, bestend: -1, scheduleitems: a.nodeitems, aliasstarts: a.nodealiasstarts, aliasends: a.nodealiasends, arm: nodearm, producer, armpayloadstarts: p.payloadstarts, armpayloadends: p.payloadends): res
                    |> captured {
                        argcount: a.argcount + argfit,
                        argcursor: a.argcursor + hasarg,
                        argfieldsegmentcount: segs.count,
                        argfieldsegmentoverflow: segs.overflow,
                        argfieldsegmentarguments: segs.arguments,
                        argfieldsegmentordinals: segs.ordinals,
                        argfieldsegmentstarts: segs.starts,
                        argfieldsegmentends: segs.ends,
                        argnodes[@as(usize, @intCast(argumentrow))]: a.argnodes[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (a.nodecount) * argfit,
                        arglabelstarts[@as(usize, @intCast(argumentrow))]: a.arglabelstarts[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (labstart) * argfit,
                        arglabelends[@as(usize, @intCast(argumentrow))]: a.arglabelends[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (labend) * argfit,
                        argsepstarts[@as(usize, @intCast(argumentrow))]: a.argsepstarts[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (sepstart) * argfit,
                        argsepends[@as(usize, @intCast(argumentrow))]: a.argsepends[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (sepend) * argfit,
                        argvaluekinds[@as(usize, @intCast(argumentrow))]: a.argvaluekinds[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (valkind) * argfit,
                        argvaluestarts[@as(usize, @intCast(argumentrow))]: a.argvaluestarts[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (valstart) * argfit,
                        argvalueends[@as(usize, @intCast(argumentrow))]: a.argvalueends[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (valend) * argfit,
                        argcommastarts[@as(usize, @intCast(argumentrow))]: a.argcommastarts[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (commastart) * argfit,
                        argcommaends[@as(usize, @intCast(argumentrow))]: a.argcommaends[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (commaend) * argfit,
                        argresolveinvocations[@as(usize, @intCast(argumentrow))]: a.argresolveinvocations[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (res.row) * argfit,
                        argresolvearms[@as(usize, @intCast(argumentrow))]: a.argresolvearms[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (res.arm) * argfit,
                        argresolvestarts[@as(usize, @intCast(argumentrow))]: a.argresolvestarts[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (res.start) * argfit,
                        argresolveends[@as(usize, @intCast(argumentrow))]: a.argresolveends[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (res.end) * argfit,
                        argfieldstarts[@as(usize, @intCast(argumentrow))]: a.argfieldstarts[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (fstart) * argfit,
                        argfieldends[@as(usize, @intCast(argumentrow))]: a.argfieldends[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (fend) * argfit,
                        argfieldcounts[@as(usize, @intCast(argumentrow))]: a.argfieldcounts[@as(usize, @intCast(argumentrow))] * (1 - argfit) + (fcount) * argfit
                    }
            |> captured {
                nodecount: a.nodecount + nodefit,
                refusalcount: a.refusalcount + refinc,
                lastrefitem: if(refused == 1) itemraw else a.lastrefitem,
                nodeitems[@as(usize, @intCast(nodecap))]: a.nodeitems[@as(usize, @intCast(nodecap))] * (1 - nodefit) + (itemraw) * nodefit,
                nodearms[@as(usize, @intCast(nodecap))]: a.nodearms[@as(usize, @intCast(nodecap))] * (1 - nodefit) + (nodearm) * nodefit,
                nodesteps[@as(usize, @intCast(nodecap))]: a.nodesteps[@as(usize, @intCast(nodecap))] * (1 - nodefit) + (step) * nodefit,
                nodeverbstarts[@as(usize, @intCast(nodecap))]: a.nodeverbstarts[@as(usize, @intCast(nodecap))] * (1 - nodefit) + (vstart) * nodefit,
                nodeverbends[@as(usize, @intCast(nodecap))]: a.nodeverbends[@as(usize, @intCast(nodecap))] * (1 - nodefit) + (vend) * nodefit,
                nodecallstarts[@as(usize, @intCast(nodecap))]: a.nodecallstarts[@as(usize, @intCast(nodecap))] * (1 - nodefit) + (cstart) * nodefit,
                nodecallends[@as(usize, @intCast(nodecap))]: a.nodecallends[@as(usize, @intCast(nodecap))] * (1 - nodefit) + (cend) * nodefit,
                nodealiasstarts[@as(usize, @intCast(nodecap))]: a.nodealiasstarts[@as(usize, @intCast(nodecap))] * (1 - nodefit) + (bstartv) * nodefit,
                nodealiasends[@as(usize, @intCast(nodecap))]: a.nodealiasends[@as(usize, @intCast(nodecap))] * (1 - nodefit) + (bendv) * nodefit,
                nodebindingkinds[@as(usize, @intCast(nodecap))]: a.nodebindingkinds[@as(usize, @intCast(nodecap))] * (1 - nodefit) + (bkind) * nodefit,
                nodepipes[@as(usize, @intCast(nodecap))]: a.nodepipes[@as(usize, @intCast(nodecap))] * (1 - nodefit) + (pipes) * nodefit,
                nodeedgefrom[@as(usize, @intCast(nodecap))]: a.nodeedgefrom[@as(usize, @intCast(nodecap))] * (1 - nodefit) + (edgefrom) * nodefit
            }
    | captured r |> cap-carriage(source, p.capcount, p.capitems, p.capnamestarts, p.capnameends, p.seedcount, p.writecount, p.writeitems, p.writeblocks, p.writeordinals, p.writepathstarts, p.writepathends, p.writequalifieds, p.writerhsexprs): cc
        |> storewrite-carriage(source, cp.storewritecount, cp.storewriteitems, cp.storewriteblocks, cp.storewriteordinals, cp.storewritepathstarts, cp.storewritepathends, cp.storewritequalifieds, cp.storewriteindexexprs, cp.storewriterhsexprs, cp.storecount, cp.storenamestarts, cp.storenameends): swc
        |> insert-resolve-all(source, cp.insertcount, cp.insertnamestarts, cp.insertnameends, cp.storecount, cp.storenamestarts, cp.storenameends): insr
        |> guard-resolve-all(cp.guardcount, cp.guardlinestarts, cp.guardlineends, p.armcount, p.armstarts, p.armends): gar
        |> armparents-all(p.armcount, p.armitems, p.armstarts, p.kindstarts): armparents
        |> nonfinal-walk(source, i: 0, p.armcount, p.armitems, p.armstarts, p.kindstarts, p.namestarts, p.nameends): nonfinal
        |> storecollision-walk(source, i: 0, j: 1, cp.storecount, cp.storenamestarts, cp.storenameends): storecoll
        |> crosscollision-walk(source, i: 0, j: 0, p.capcount, cp.storecount, p.capnamestarts, p.capnameends, cp.storenamestarts, cp.storenameends): crosscoll -> { r.nodecount, r.nodeitems, r.nodearms, r.nodesteps, r.nodeverbstarts, r.nodeverbends, r.nodecallstarts, r.nodecallends, r.nodealiasstarts, r.nodealiasends, r.nodebindingkinds, r.nodepipes, r.nodeedgefrom, r.argcount, r.argnodes, r.arglabelstarts, r.arglabelends, r.argsepstarts, r.argsepends, r.argvaluekinds, r.argvaluestarts, r.argvalueends, r.argcommastarts, r.argcommaends, r.argresolveinvocations, r.argresolvearms, r.argresolvestarts, r.argresolveends, r.argfieldstarts, r.argfieldends, r.argfieldcounts, r.argfieldsegmentcount, r.argfieldsegmentarguments, r.argfieldsegmentordinals, r.argfieldsegmentstarts, r.argfieldsegmentends, r.argfieldsegmentoverflow, p.armcount, p.armitems, p.armkinds, armcontrolparents: armparents, p.armstarts, p.armends, p.kindstarts, p.kindends, p.namestarts, p.nameends, p.payloadstarts, p.payloadends, p.bodystarts, p.bodyends, p.armoverflow, refusalcount: r.refusalcount + cc.refusals + swc.refusals + nonfinal + storecoll + crosscoll + cp.forblockcount, nodeoverflow: p.invocationoverflow, argoverflow: p.argumentoverflow, cp.exproverflow, p.capcount, p.capitems, p.capnamestarts, p.capnameends, p.seedcount, p.seedcaptures, p.seedordinals, p.seedfieldstarts, p.seedfieldends, p.seedexprs, cc.writecount, cc.writeitems, cc.writeblocks, cc.writeordinals, cc.writepathkinds, cc.writepathstarts, cc.writepathends, cc.writeroots, cc.writerhsexprs, cp.exprcount, cp.expropers, cp.exprlefts, cp.exprrights, cp.exprleafkinds, cp.exprleafstarts, cp.exprleafends, cp.guardcount, cp.guardlinestarts, cp.guardlineends, cp.guardcmpopers, cp.guardlefts, cp.guardrights, guardarms: gar, cp.forcount, cp.foritems, cp.forlinestarts, cp.forlineends, cp.forloexprs, cp.forhiexprs, cp.forblockcount, cp.storecount, cp.storeitems, cp.storenamestarts, cp.storenameends, cp.storecapstarts, cp.storecapends, cp.storefieldcount, cp.storefieldstores, cp.storefieldordinals, cp.storefieldstarts, cp.storefieldends, cp.insertcount, cp.insertitems, cp.insertnamestarts, cp.insertnameends, insertstores: insr, cp.insertfieldcount, cp.insertfieldinserts, cp.insertfieldordinals, cp.insertfieldstarts, cp.insertfieldends, cp.insertfieldexprs, storewritecount: swc.writecount, storewriteitems: swc.writeitems, storewriteblocks: swc.writeblocks, storewriteordinals: swc.writeordinals, storewritepathstarts: swc.writepathstarts, storewritepathends: swc.writepathends, storewriteindexexprs: swc.writeindexexprs, storewriterhsexprs: swc.writerhsexprs, storewriteroots: swc.writeroots }

// ===== Lowering→evaluator join projection (L05 lane) =====
// lowerexecution reprojects the lowering record into the exact state/expr/
// write input-row shape the evaluator consumes, so real Aburo source text
// drives real evaluator mutations through parse→lower→evaluate with no
// hand-constructed rows anywhere in the lane. Everything here is structural
// reprojection plus spelling joins over exact provenance spans — the same
// discipline as writeroot resolution; no value is computed.
//
// Slice boundaries (documented pressure, never silent correctness):
// - staterootnodes is -2 for every capture root: capture items are
//   program-static introductions with no schedule node (CAPL-004), so the
//   evaluator seeds them before the instance scan. Node-attached
//   introductions do not exist in source yet.
// - staterootseedexprs still carries the ordinal-0 seed row per capture
//   for the node-attached slice; program-static seeding is owned by the
//   seedrow* evidence below: every capture seed field's expression tree
//   row, owner root, and declared ordinal, one row per declared field.
// - writenodes is -1 for every write row: arm-introduced write blocks have
//   no owning invocation node. The evaluator derives arm ownership from
//   lowering scan order internally and executes them per activation
//   generation / terminal outcome routing. Freestanding captured blocks
//   (no enclosing arm) do not execute in this slice.
// - leaf resolution joins kind-3 dotted capture reads to (root, slot) by
//   exact spelling: root segment before the first dot against capture root
//   spellings, field segment after it against that capture's seed field
//   spellings in written order. Unresolvable leaves carry -1 and fail as
//   operand-legibility at evaluation — never a silent default.
// - Store state (kinds 2/3) and kind-4/5 leaves are not projected here;
//   the store lanes land their own join surface.

tor zero64j { } -> [64]i64
zero64j -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor neg64j { } -> [64]i64
neg64j -> [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }


tor zeroe { } -> [512]i64
zeroe -> [512]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor nege { } -> [512]i64
nege -> [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor sete { xs: [512]i64, index: i64, value: i64 } -> [512]i64
sete = capture { xs, index, value }
    ! as a |> captured { xs[@as(usize, @intCast(a.index))]: a.value }
    | captured r -> r.xs

tor zero32j { } -> [32]i64
zero32j -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor neg32j { } -> [32]i64
neg32j -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor set64j { xs: [64]i64, index: i64, value: i64 } -> [64]i64
set64j = capture { xs, index, value }
    ! as a |> captured { xs[@as(usize, @intCast(a.index))]: a.value }
    | captured r -> r.xs

tor set32j { xs: [32]i64, index: i64, value: i64 } -> [32]i64
set32j = capture { xs, index, value }
    ! as a |> captured { xs[@as(usize, @intCast(a.index))]: a.value }
    | captured r -> r.xs

// Field-slot resolution: the written-order ordinal of the seed field of
// capture `cap` whose spelling matches fstart..fend exactly, or -1.
tor fieldslot-walk { source: string, fstart: i64, fend: i64, cap: i64, s: i64, seedcount: i64, seedcaptures: [128]i64, seedordinals: [128]i64, seedfieldstarts: [128]i64, seedfieldends: [128]i64 } -> i64
fieldslot-walk = switch()
| [s >= seedcount or s >= 128] -> -1
| default |> cap64(n: s): sc
    |> at128(t: seedcaptures, i: sc): owner
    |> at128(t: seedfieldstarts, i: sc): fs
    |> at128(t: seedfieldends, i: sc): fe
    |> spell-eq(source, astart: fstart, aend: fend, bstart: fs, bend: fe): hit
    |> at128(t: seedordinals, i: sc): ord
    |> if(owner == cap and hit == 1)
        | then -> ord
        | else |> fieldslot-walk(source, fstart, fend, cap, s: s + 1, seedcount, seedcaptures, seedordinals, seedfieldstarts, seedfieldends): r -> r

// Resolve one dotted capture path span to (root, slot). Root segment is the
// bytes before the first dot, field segment the bytes after it.
tor path-resolve { source: string, pstart: i64, pend: i64, capcount: i64, capnamestarts: [32]i64, capnameends: [32]i64, seedcount: i64, seedcaptures: [128]i64, seedordinals: [128]i64, seedfieldstarts: [128]i64, seedfieldends: [128]i64 } -> { root: i64, slot: i64 }
path-resolve = path-dot-walk(source, i: pstart, end: pend): dot
    |> if(dot < 0)
        | then -> { root: -1, slot: -1 }
        | else |> writeroot-walk(source, rootstart: pstart, rootend: dot, j: 0, capcount, capnamestarts, capnameends): root
            |> fieldslot-walk(source, fstart: dot + 1, fend: pend, cap: root, s: 0, seedcount, seedcaptures, seedordinals, seedfieldstarts, seedfieldends): slot
            |> pass64(n: if(root < 0) -1 else slot): slotout -> { root, slot: slotout }

// Store field-slot resolution: written-order ordinal of a field belonging to
// one store declaration row, exact spelling only.
tor storefieldslot-walk { source: string, fstart: i64, fend: i64, store: i64, s: i64, storefieldcount: i64, storefieldstores: [64]i64, storefieldordinals: [64]i64, storefieldstarts: [64]i64, storefieldends: [64]i64 } -> i64
storefieldslot-walk = switch()
| [s >= storefieldcount or s >= 64] -> -1
| default |> cap64(n: s): sc
    |> at64(t: storefieldstores, i: sc): owner
    |> at64(t: storefieldstarts, i: sc): fs
    |> at64(t: storefieldends, i: sc): fe
    |> spell-eq(source, astart: fstart, aend: fend, bstart: fs, bend: fe): hit
    |> at64(t: storefieldordinals, i: sc): ord
    |> if(owner == store and hit == 1)
        | then -> ord
        | else |> storefieldslot-walk(source, fstart, fend, store, s: s + 1, storefieldcount, storefieldstores, storefieldordinals, storefieldstarts, storefieldends): r -> r

// Exact `count` metadata spelling. A dotted store-root path whose field
// segment is exactly this spelling is container metadata (leafkind 5); row
// fields named count remain reachable only through indexed row paths.
tor count-metadata-spell { source: string, start: i64, end: i64 } -> i64
count-metadata-spell = switch()
| [end - start != 5] -> 0
| [source[@intCast(start)] != 99] -> 0
| [source[@intCast(start + 1)] != 111] -> 0
| [source[@intCast(start + 2)] != 117] -> 0
| [source[@intCast(start + 3)] != 110] -> 0
| [source[@intCast(start + 4)] != 116] -> 0
| default -> 1

// Leaf-resolution walk over the expression table. Capture leaves resolve in
// the capture namespace; indexed store reads resolve root+field in the store
// namespace and copy their index tree root out of the leaf row's left slot.
// Dotted store `.count` metadata arrives from parse as an indistinguishable
// kind-3 dotted leaf and is reclassified here to kind 5 by exact spelling.
tor leafresolve-all { source: string, exprcount: i64, expropers: [512]i64, exprlefts: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, capcount: i64, capnamestarts: [32]i64, capnameends: [32]i64, seedcount: i64, seedcaptures: [128]i64, seedordinals: [128]i64, seedfieldstarts: [128]i64, seedfieldends: [128]i64, storecount: i64, storenamestarts: [16]i64, storenameends: [16]i64, storefieldcount: i64, storefieldstores: [64]i64, storefieldordinals: [64]i64, storefieldstarts: [64]i64, storefieldends: [64]i64 } -> { roots: [512]i64, slots: [512]i64, kinds: [512]i64, indexexprs: [512]i64 }
leafresolve-all = nege(): zr
    |> nege(): zs
    |> nege(): zi
    |> capture { roots: zr, slots: zs, kinds: exprleafkinds, indexexprs: zi }
    ! as a |> for(0..512)
        ! each eu |> pass64(n: @as(i64, @intCast(eu))): e
            |> ate(t: exprleafkinds, i: e): lk
            |> ate(t: exprleafstarts, i: e): ls
            |> ate(t: exprleafends, i: e): le
            |> ate(t: exprlefts, i: e): xl
            |> path-resolve(source, pstart: ls, pend: le, capcount, capnamestarts, capnameends, seedcount, seedcaptures, seedordinals, seedfieldstarts, seedfieldends): pr
            |> root-end-walk(source, i: ls, end: le): rootend
            |> storeroot-walk(source, rootstart: ls, rootend, j: 0, storecount, storenamestarts, storenameends): srow
            |> path-dot-walk(source, i: ls, end: le): dot
            |> storefieldslot-walk(source, fstart: dot + 1, fend: le, store: srow, s: 0, storefieldcount, storefieldstores, storefieldordinals, storefieldstarts, storefieldends): sslot
            |> count-metadata-spell(source, start: dot + 1, end: le): iscountmeta
            |> pass64(n: if(e < exprcount and ls >= 0) 1 else 0): live
            |> pass64(n: if(live == 1 and lk == 3 and pr.root >= 0) 1 else 0): capfit
            |> pass64(n: if(live == 1 and lk == 3 and pr.root < 0 and srow >= 0 and iscountmeta == 1) 1 else 0): metafit
            |> pass64(n: if(live == 1 and lk == 4 and srow >= 0) 1 else 0): idxfit
            |> pass64(n: if(capfit == 1) pr.root else capcount + srow): rootv0
            |> pass64(n: if(capfit + metafit + idxfit == 0) -1 else rootv0): rootv
            |> pass64(n: if(capfit == 1) pr.slot else if(idxfit == 1) sslot else -1): slotv
            |> pass64(n: if(metafit == 1) 5 else lk): kindv
            |> pass64(n: if(idxfit == 1) xl else -1): indexv
            |> sete(xs: a.roots, index: e, value: rootv): roots2
            |> sete(xs: a.slots, index: e, value: slotv): slots2
            |> sete(xs: a.kinds, index: e, value: kindv): kinds2
            |> sete(xs: a.indexexprs, index: e, value: indexv): indexexprs2
            |> captured { roots: roots2, slots: slots2, kinds: kinds2, indexexprs: indexexprs2 }
    | captured r -> { r.roots, r.slots, r.kinds, r.indexexprs }

// Write-path slot walk: every write row's field segment resolves to its
// written-order slot inside the already-resolved root capture.
tor writeslot-all { source: string, writecount: i64, writepathstarts: [64]i64, writepathends: [64]i64, writeroots: [64]i64, seedcount: i64, seedcaptures: [128]i64, seedordinals: [128]i64, seedfieldstarts: [128]i64, seedfieldends: [128]i64 } -> [64]i64
writeslot-all = zero64j(): z0
    |> capture { slots: z0 }
    ! as a |> for(0..64)
        ! each wu |> pass64(n: @as(i64, @intCast(wu))): w
            |> at64(t: writepathstarts, i: w): ps
            |> at64(t: writepathends, i: w): pe
            |> at64(t: writeroots, i: w): root
            |> path-dot-walk(source, i: ps, end: pe): dot
            |> fieldslot-walk(source, fstart: dot + 1, fend: pe, cap: root, s: 0, seedcount, seedcaptures, seedordinals, seedfieldstarts, seedfieldends): slot
            |> pass64(n: if(w < writecount and root >= 0 and dot >= 0) slot else -1): slotout
            |> set64j(xs: a.slots, index: w, value: slotout): slots2
            |> captured { slots: slots2 }
    | captured r -> r.slots

// Per-capture field counts and first-seed expression rows, in capture row
// order. seedexprs carries the ordinal-0 seed row's expression tree root.
tor stateroot-assemble { capcount: i64, seedcount: i64, seedcaptures: [128]i64, seedordinals: [128]i64, seedexprs: [128]i64 } -> { fieldcounts: [32]i64, seedexprrows: [32]i64 }
stateroot-assemble = zero32j(): zf
    |> neg32j(): n32
    |> capture { fieldcounts: zf, seedexprrows: n32, seen: zf }
    ! as a |> for(0..128)
        ! each su |> pass64(n: @as(i64, @intCast(su))): s
            |> at128(t: seedcaptures, i: s): cap
            |> at128(t: seedexprs, i: s): xpr
            |> cap32(n: cap): capc
            |> at32(t: a.fieldcounts, i: capc): cur
            |> at32(t: a.seen, i: capc): saw
            |> pass64(n: if(s < seedcount and cap >= 0 and cap < 32) 1 else 0): fit
            |> set32j(xs: a.fieldcounts, index: cap, value: cur + fit): fc2
            |> pass64(n: if(fit == 1 and saw == 0) xpr else a.seedexprrows[@as(usize, @intCast(capc))]): keepx
            |> set32j(xs: a.seedexprrows, index: cap, value: keepx): se2
            |> set32j(xs: a.seen, index: cap, value: saw + fit): seen2
            |> captured { fieldcounts: fc2, seedexprrows: se2, seen: seen2 }
    | captured r -> { r.fieldcounts, r.seedexprrows }

// Integer interpretation of one exact digit span. Store construction carries
// the capacity literal as source evidence; execution projection owns the
// digit interpretation here rather than synthesizing capacity elsewhere.
tor storecap-digit-walk { source: string, i: i64, end: i64, acc: i64 } -> i64
storecap-digit-walk = switch()
| [i >= end] -> acc
| default |> pass64(n: @as(i64, @intCast(source[@intCast(i)])) - 48): d
    |> storecap-digit-walk(source, i: i + 1, end, acc: acc * 10 + d): r -> r

// Count field declarations owned by one store row.
tor storefield-count-walk { store: i64, i: i64, storefieldcount: i64, storefieldstores: [64]i64, acc: i64 } -> i64
storefield-count-walk = switch()
| [i >= storefieldcount or i >= 64] -> acc
| default |> cap64(n: i): ic
    |> at64(t: storefieldstores, i: ic): owner
    |> pass64(n: if(owner == store) 1 else 0): hit
    |> storefield-count-walk(store, i: i + 1, storefieldcount, storefieldstores, acc: acc + hit): r -> r

// Unify program-static capture roots with store roots. Captures occupy the
// first capcount slots; stores follow in declaration order and therefore keep
// the same dense cell-base discipline the evaluator already uses.
tor store-root-overlay { source: string, capcount: i64, capfieldcounts: [32]i64, capseedexprs: [32]i64, storecount: i64, storecapstarts: [16]i64, storecapends: [16]i64, storefieldcount: i64, storefieldstores: [64]i64 } -> { staterootcount: i64, staterootnodes: [32]i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, staterootseedexprs: [32]i64 }
store-root-overlay = zero32j(): zn
    |> zero32j(): zk
    |> zero32j(): zc
    |> zero32j(): zf
    |> neg32j(): zs
    |> capture { staterootnodes: zn, staterootkinds: zk, storecapacities: zc, staterootfieldcounts: zf, staterootseedexprs: zs }
    ! as a |> for(0..32)
        ! each ru |> pass64(n: @as(i64, @intCast(ru))): r
            |> pass64(n: if(r < capcount) 1 else 0): iscap
            |> pass64(n: if(r >= capcount and r < capcount + storecount) 1 else 0): isstore
            |> pass64(n: r - capcount): sraw
            |> pass64(n: if(sraw < 0) 0 else sraw): spos
            |> pass64(n: if(spos > 15) 15 else spos): s16
            |> at16(t: storecapstarts, i: @as(i32, @intCast(s16))): cs
            |> at16(t: storecapends, i: @as(i32, @intCast(s16))): ce
            |> storecap-digit-walk(source, i: cs, end: ce, acc: 0): capv
            |> storefield-count-walk(store: spos, i: 0, storefieldcount, storefieldstores, acc: 0): sfc
            |> cap32(n: r): rc
            |> at32(t: capfieldcounts, i: rc): cfc
            |> at32(t: capseedexprs, i: rc): cseed
            |> pass64(n: iscap + isstore): valid
            |> pass64(n: if(iscap == 1) 1 else 2 * isstore): kindv
            |> pass64(n: if(iscap == 1) cfc else sfc * isstore): fcv
            |> pass64(n: if(iscap == 1) cseed else -1): seedv
            |> set32j(xs: a.staterootnodes, index: r, value: -2 * valid): nodes2
            |> set32j(xs: a.staterootkinds, index: r, value: kindv): kinds2
            |> set32j(xs: a.storecapacities, index: r, value: capv * isstore): caps2
            |> set32j(xs: a.staterootfieldcounts, index: r, value: fcv): fields2
            |> set32j(xs: a.staterootseedexprs, index: r, value: seedv): seeds2
            |> captured { staterootnodes: nodes2, staterootkinds: kinds2, storecapacities: caps2, staterootfieldcounts: fields2, staterootseedexprs: seeds2 }
    | captured r -> { staterootcount: capcount + storecount, r.staterootnodes, r.staterootkinds, r.storecapacities, r.staterootfieldcounts, r.staterootseedexprs }

// Invocation-argument capture reads are expression evidence too, even though
// capture/store extraction only expressionizes seed/write/control interiors.
// Project each kind-3 argument value as one capture-read leaf row, preserving
// its exact source span; leaf resolution below then owns root/slot joining.
tor append-arg-capture-leaves { source: string, argcount: i64, argvaluekinds: [64]i64, argvaluestarts: [64]i64, argvalueends: [64]i64, exprcount: i64, exproverflow: i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64 } -> { exprcount: i64, exproverflow: i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafindexexprs: [512]i64 }
append-arg-capture-leaves = nege(): nidx
    |> capture { exprcount, exproverflow, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafindexexprs: nidx }
    ! as a |> for(0..64)
        ! each au |> pass64(n: @as(i64, @intCast(au))): ai
            |> cap64(n: ai): ac
            |> at64(t: argvaluekinds, i: ac): vk
            |> at64(t: argvaluestarts, i: ac): vs
            |> at64(t: argvalueends, i: ac): ve
            |> pass64(n: if(ai < argcount and vk == 3) 1 else 0): leafhit
            |> pass64(n: leafhit * @as(i64, @intFromBool(a.exprcount < 512))): fit
            |> pass64(n: leafhit - fit): overflowhit
            |> cape(n: a.exprcount): row
            |> sete(xs: a.expropers, index: row, value: a.expropers[@as(usize, @intCast(row))] * (1 - fit)): xo2
            |> sete(xs: a.exprlefts, index: row, value: a.exprlefts[@as(usize, @intCast(row))] * (1 - fit) + -1 * fit): xl2
            |> sete(xs: a.exprrights, index: row, value: a.exprrights[@as(usize, @intCast(row))] * (1 - fit) + -1 * fit): xr2
            |> sete(xs: a.exprleafkinds, index: row, value: a.exprleafkinds[@as(usize, @intCast(row))] * (1 - fit) + 3 * fit): xk2
            |> sete(xs: a.exprleafstarts, index: row, value: a.exprleafstarts[@as(usize, @intCast(row))] * (1 - fit) + vs * fit): xs2
            |> sete(xs: a.exprleafends, index: row, value: a.exprleafends[@as(usize, @intCast(row))] * (1 - fit) + ve * fit): xe2
            |> captured { exprcount: a.exprcount + leafhit, exproverflow: a.exproverflow + overflowhit, expropers: xo2, exprlefts: xl2, exprrights: xr2, exprleafkinds: xk2, exprleafstarts: xs2, exprleafends: xe2, a.exprleafindexexprs }
    | captured r -> { r.exprcount, r.exproverflow, r.expropers, r.exprlefts, r.exprrights, r.exprleafkinds, r.exprleafstarts, r.exprleafends, r.exprleafindexexprs }

tor maxwriteblock-walk { i: i64, writecount: i64, writeblocks: [64]i64, acc: i64 } -> i64
maxwriteblock-walk = switch()
| [i >= writecount or i >= 64] -> acc
| default |> cap64(n: i): ic
    |> at64(t: writeblocks, i: ic): b
    |> pass64(n: if(b > acc) b else acc): next
    |> maxwriteblock-walk(i: i + 1, writecount, writeblocks, acc: next): r -> r

// Merge capture writes, insert-field rows, and indexed stored writes into the
// unified execution write table. Selection is by exact source position, so
// rows remain scan-ordered across the three input surfaces while each block's
// rows stay contiguous. Block ids are re-based into one global namespace:
// capture blocks first, then one block per insertion item, then stored-write
// blocks. Roots are unified state roots (captures first, stores after).
tor merge-write-rows { source: string, capcount: i64, capturewritecount: i64, capturewriteordinals: [64]i64, capturewriteroots: [64]i64, capturewritepathstarts: [64]i64, capturewritepathslots: [64]i64, capturewriterhsexprs: [64]i64, capturewriteblocks: [64]i64, insertcount: i64, insertfieldcount: i64, insertfieldinserts: [64]i64, insertfieldordinals: [64]i64, insertfieldstarts: [64]i64, insertfieldends: [64]i64, insertfieldexprs: [64]i64, insertstores: [16]i64, storewritecount: i64, storewriteordinals: [64]i64, storewriteroots: [64]i64, storewritepathstarts: [64]i64, storewritepathends: [64]i64, storewriteindexexprs: [64]i64, storewriterhsexprs: [64]i64, storewriteblocks: [64]i64, storefieldcount: i64, storefieldstores: [64]i64, storefieldordinals: [64]i64, storefieldstarts: [64]i64, storefieldends: [64]i64, capturewriteitems: [64]i64, insertitems: [16]i64, storewriteitems: [64]i64 } -> { writecount: i64, writenodes: [64]i64, writeordinals: [64]i64, writeroots: [64]i64, writepathkinds: [64]i64, writepathslots: [64]i64, writeindexexprs: [64]i64, writerhsexprs: [64]i64, writeblocks: [64]i64, writeitems: [64]i64, writepathstarts: [64]i64 }
merge-write-rows = maxwriteblock-walk(i: 0, writecount: capturewritecount, writeblocks: capturewriteblocks, acc: -1): maxcapblock
    |> pass64(n: maxcapblock + 1): insertbase
    |> pass64(n: insertbase + insertcount): storebase
    |> neg64j(): wn0
    |> zero64j(): wo0
    |> zero64j(): wr0
    |> zero64j(): wpk0
    |> zero64j(): wps0
    |> neg64j(): wi0
    |> zero64j(): wrhs0
    |> zero64j(): wb0
    |> zero64j(): wit0
    |> zero64j(): wpt0
    |> capture { writecount: 0[i64], ccur: 0[i64], icur: 0[i64], scur: 0[i64], writenodes: wn0, writeordinals: wo0, writeroots: wr0, writepathkinds: wpk0, writepathslots: wps0, writeindexexprs: wi0, writerhsexprs: wrhs0, writeblocks: wb0, writeitems: wit0, writepathstarts: wpt0 }
    ! as a |> for(0..64)
        ! each mu |> cap64(n: a.ccur): cc
            |> cap64(n: a.icur): ic
            |> cap64(n: a.scur): sc
            |> pass64(n: if(a.ccur < capturewritecount) 1 else 0): cvalid
            |> pass64(n: if(a.icur < insertfieldcount) 1 else 0): ivalid
            |> pass64(n: if(a.scur < storewritecount) 1 else 0): svalid
            |> at64(t: capturewritepathstarts, i: cc): cpos
            |> at64(t: insertfieldstarts, i: ic): ipos
            |> at64(t: storewritepathstarts, i: sc): spos
            |> pass64(n: if(cvalid == 1 and (ivalid == 0 or cpos < ipos) and (svalid == 0 or cpos < spos)) 1 else 0): choosec
            |> pass64(n: if(choosec == 0 and ivalid == 1 and (svalid == 0 or ipos < spos)) 1 else 0): choosei
            |> pass64(n: if(choosec == 0 and choosei == 0 and svalid == 1) 1 else 0): chooses
            |> pass64(n: choosec + choosei + chooses): chosen
            |> at64(t: capturewriteordinals, i: cc): cord
            |> at64(t: capturewriteroots, i: cc): croot
            |> at64(t: capturewritepathslots, i: cc): cslot
            |> at64(t: capturewriterhsexprs, i: cc): crhs
            |> at64(t: capturewriteblocks, i: cc): cblock
            |> at64(t: insertfieldinserts, i: ic): iinsert
            |> at64(t: insertfieldordinals, i: ic): iord
            |> at64(t: insertfieldstarts, i: ic): ifstart
            |> at64(t: insertfieldends, i: ic): ifend
            |> at64(t: insertfieldexprs, i: ic): irhs
            |> at16(t: insertstores, i: iinsert): istore
            |> storefieldslot-walk(source, fstart: ifstart, fend: ifend, store: istore, s: 0, storefieldcount, storefieldstores, storefieldordinals, storefieldstarts, storefieldends): islot
            |> at64(t: storewriteordinals, i: sc): sord
            |> at64(t: storewriteroots, i: sc): sroot
            |> at64(t: storewritepathends, i: sc): spend
            |> at64(t: storewriteindexexprs, i: sc): sidx
            |> at64(t: storewriterhsexprs, i: sc): srhs
            |> at64(t: storewriteblocks, i: sc): sblock
            |> at64(t: capturewriteitems, i: cc): citem
            |> at64(t: storewriteitems, i: sc): sitem
            |> at16(t: insertitems, i: iinsert): iitem
            |> path-dot-walk(source, i: spos, end: spend): sdot
            |> storefieldslot-walk(source, fstart: sdot + 1, fend: spend, store: sroot, s: 0, storefieldcount, storefieldstores, storefieldordinals, storefieldstarts, storefieldends): sslot
            |> pass64(n: if(choosec == 1) cord else if(choosei == 1) iord else sord): ordv
            |> pass64(n: if(choosec == 1) croot else if(choosei == 1) capcount + istore else capcount + sroot): rootv
            |> pass64(n: if(choosec == 1) 1 else if(choosei == 1) 3 else 2): kindv
            |> pass64(n: if(choosec == 1) cslot else if(choosei == 1) islot else sslot): slotv
            |> pass64(n: if(chooses == 1) sidx else -1): indexv
            |> pass64(n: if(choosec == 1) crhs else if(choosei == 1) irhs else srhs): rhsv
            |> pass64(n: if(choosec == 1) cblock else if(choosei == 1) insertbase + iinsert else storebase + sblock): blockv
            |> pass64(n: if(choosec == 1) citem else if(choosei == 1) iitem else sitem): itemv
            |> pass64(n: if(choosec == 1) cpos else if(choosei == 1) ipos else spos): pathv
            |> cap64(n: a.writecount): row
            |> pass64(n: if(chosen == 1 and a.writecount < 64) 1 else 0): fit
            |> set64j(xs: a.writeordinals, index: row, value: a.writeordinals[@as(usize, @intCast(row))] * (1 - fit) + ordv * fit): ordinals2
            |> set64j(xs: a.writeroots, index: row, value: a.writeroots[@as(usize, @intCast(row))] * (1 - fit) + rootv * fit): roots2
            |> set64j(xs: a.writepathkinds, index: row, value: a.writepathkinds[@as(usize, @intCast(row))] * (1 - fit) + kindv * fit): kinds2
            |> set64j(xs: a.writepathslots, index: row, value: a.writepathslots[@as(usize, @intCast(row))] * (1 - fit) + slotv * fit): slots2
            |> set64j(xs: a.writeindexexprs, index: row, value: a.writeindexexprs[@as(usize, @intCast(row))] * (1 - fit) + indexv * fit): indexes2
            |> set64j(xs: a.writerhsexprs, index: row, value: a.writerhsexprs[@as(usize, @intCast(row))] * (1 - fit) + rhsv * fit): rhss2
            |> set64j(xs: a.writeblocks, index: row, value: a.writeblocks[@as(usize, @intCast(row))] * (1 - fit) + blockv * fit): blocks2
            |> set64j(xs: a.writeitems, index: row, value: a.writeitems[@as(usize, @intCast(row))] * (1 - fit) + itemv * fit): items2
            |> set64j(xs: a.writepathstarts, index: row, value: a.writepathstarts[@as(usize, @intCast(row))] * (1 - fit) + pathv * fit): paths2
            |> captured {
                writecount: a.writecount + chosen,
                ccur: a.ccur + choosec,
                icur: a.icur + choosei,
                scur: a.scur + chooses,
                a.writenodes,
                writeordinals: ordinals2,
                writeroots: roots2,
                writepathkinds: kinds2,
                writepathslots: slots2,
                writeindexexprs: indexes2,
                writerhsexprs: rhss2,
                writeblocks: blocks2,
                writeitems: items2,
                writepathstarts: paths2
            }
    | captured r -> { r.writecount, r.writenodes, r.writeordinals, r.writeroots, r.writepathkinds, r.writepathslots, r.writeindexexprs, r.writerhsexprs, r.writeblocks, r.writeitems, r.writepathstarts }

pub tor lowerexecution { source: string, mode: i64 } -> { staterootcount: i64, staterootnodes: [32]i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, staterootseedexprs: [32]i64, exprcount: i64, exproverflow: i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64, writecount: i64, writenodes: [64]i64, writeordinals: [64]i64, writeroots: [64]i64, writepathkinds: [64]i64, writepathslots: [64]i64, writeindexexprs: [64]i64, writerhsexprs: [64]i64, writeblocks: [64]i64, writeitems: [64]i64, writepathstarts: [64]i64, seedrowcount: i64, seedrowcaptures: [128]i64, seedrowordinals: [128]i64, seedrowexprs: [128]i64 }
lowerexecution = lower(source, mode): l
    |> append-arg-capture-leaves(source, l.argcount, l.argvaluekinds, l.argvaluestarts, l.argvalueends, l.exprcount, l.exproverflow, l.expropers, l.exprlefts, l.exprrights, l.exprleafkinds, l.exprleafstarts, l.exprleafends): ax
    |> leafresolve-all(source, ax.exprcount, ax.expropers, ax.exprlefts, ax.exprleafkinds, ax.exprleafstarts, ax.exprleafends, l.capcount, l.capnamestarts, l.capnameends, l.seedcount, l.seedcaptures, l.seedordinals, l.seedfieldstarts, l.seedfieldends, l.storecount, l.storenamestarts, l.storenameends, l.storefieldcount, l.storefieldstores, l.storefieldordinals, l.storefieldstarts, l.storefieldends): leaves
    |> writeslot-all(source, l.writecount, l.writepathstarts, l.writepathends, l.writeroots, l.seedcount, l.seedcaptures, l.seedordinals, l.seedfieldstarts, l.seedfieldends): wslots
    |> merge-write-rows(source, l.capcount, capturewritecount: l.writecount, capturewriteordinals: l.writeordinals, capturewriteroots: l.writeroots, capturewritepathstarts: l.writepathstarts, capturewritepathslots: wslots, capturewriterhsexprs: l.writerhsexprs, capturewriteblocks: l.writeblocks, l.insertcount, l.insertfieldcount, l.insertfieldinserts, l.insertfieldordinals, l.insertfieldstarts, l.insertfieldends, l.insertfieldexprs, l.insertstores, l.storewritecount, l.storewriteordinals, l.storewriteroots, l.storewritepathstarts, l.storewritepathends, l.storewriteindexexprs, l.storewriterhsexprs, l.storewriteblocks, l.storefieldcount, l.storefieldstores, l.storefieldordinals, l.storefieldstarts, l.storefieldends, capturewriteitems: l.writeitems, l.insertitems, l.storewriteitems): mw
    |> stateroot-assemble(l.capcount, l.seedcount, l.seedcaptures, l.seedordinals, l.seedexprs): roots
    |> store-root-overlay(source, l.capcount, capfieldcounts: roots.fieldcounts, capseedexprs: roots.seedexprrows, l.storecount, l.storecapstarts, l.storecapends, l.storefieldcount, l.storefieldstores): sr
    |> pass64(n: sr.staterootcount): rootcount -> { staterootcount: rootcount, sr.staterootnodes, sr.staterootkinds, sr.storecapacities, sr.staterootfieldcounts, sr.staterootseedexprs, ax.exprcount, ax.exproverflow, ax.expropers, ax.exprlefts, ax.exprrights, exprleafkinds: leaves.kinds, ax.exprleafstarts, ax.exprleafends, exprleafroots: leaves.roots, exprleafslots: leaves.slots, exprleafindexexprs: leaves.indexexprs, mw.writecount, mw.writenodes, mw.writeordinals, mw.writeroots, mw.writepathkinds, mw.writepathslots, mw.writeindexexprs, mw.writerhsexprs, mw.writeblocks, mw.writeitems, mw.writepathstarts, seedrowcount: l.seedcount, seedrowcaptures: l.seedcaptures, seedrowordinals: l.seedordinals, seedrowexprs: l.seedexprs }
