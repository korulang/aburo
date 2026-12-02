// Aburo execution driver — narrow complete-program runtime orchestration.
//
// This module owns only the feedback loop across the already-separated seams:
// complete-source parse acceptance, lowering-count evidence, evaluator
// dispatch decisions, membrane invocation, and tagged plain-int receipt
// feedback. The evaluator remains decision-only; the membrane remains the
// only invocation boundary. Receipt outcome identity is carried back as
// evaluator context unchanged. No source scanning, verb meaning, file input,
// repeated-effect delivery, custody, references, text, or AoC puzzle logic
// lives here.
//
// Narrowness is explicit in the fixed rows: at most eight receipts are fed
// back because the evaluator context itself is fixed at eight rows. Dispatch
// evidence is re-evaluated after every receipt, but row position is never
// identity. The driver scans the evaluator-owned ordered instance schedule
// and selects the first row unanswered under the composite (static node,
// activation generation) key; duplicate keys and receipt-capacity exhaustion
// are explicit lane-internal driver failures rather than ordering guesses.
// Delivery rows are explicit closed-batch input until membrane effect
// transport exists.

import aburo/parse_api
import aburo/lowering
import aburo/evaluator
import aburo/membrane

tor at64 { t: [64]i64, i: i64 } -> i64
at64 -> t[@as(usize, @intCast(i))]

tor at8 { t: [8]i64, i: i64 } -> i64
at8 -> t[@as(usize, @intCast(i))]

tor set8 { xs: [8]i64, index: i64, value: i64 } -> [8]i64
set8 = capture { xs, index, value }
    ! as a |> captured { xs[@as(usize, @intCast(a.index))]: a.value }
    | captured r -> r.xs

tor zero8 { } -> [8]i64
zero8 -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor ones8 { } -> [8]i64
ones8 -> [8]i64{ 1, 1, 1, 1, 1, 1, 1, 1 }

tor negative8 { } -> [8]i64
negative8 -> [8]i64{ -1, -1, -1, -1, -1, -1, -1, -1 }


tor cap64 { n: i64 } -> i64
cap64 = switch()
| [n < 0] -> 0
| [n > 63] -> 63
| default -> n

// Composite receipt evidence: one row answers a dispatch instance only when
// both halves of the (static node, generation) key match. There is no static
// node fallback — repeated generations of one node are distinct instances.
tor receipt-key-hit { node: i64, key: i64, r: i64, receiptcount: i64, receiptnodes: [8]i64, receiptactivations: [8]i64 } -> i64
receipt-key-hit = switch()
| [r >= receiptcount or r >= 8] -> 0
| default |> at8(t: receiptnodes, i: r): rn
    |> at8(t: receiptactivations, i: r): ra
    |> if(rn == node and ra == key)
        | then -> 1
        | else |> receipt-key-hit(node, key, r: r + 1, receiptcount, receiptnodes, receiptactivations): hit -> hit

// Unruly schedule evidence: duplicate composite dispatch keys make receipt
// correlation ambiguous, so the driver must refuse ordering rather than guess.
tor duplicate-key-forward { node: i64, key: i64, row: i64, dispatchcount: i64, dispatchnodes: [64]i64, dispatchactivations: [64]i64 } -> i64
duplicate-key-forward = switch()
| [row >= dispatchcount or row >= 64] -> 0
| default |> cap64(n: row): rc
    |> at64(t: dispatchnodes, i: rc): nn
    |> at64(t: dispatchactivations, i: rc): nk
    |> if(nn == node and nk == key)
        | then -> 1
        | else |> duplicate-key-forward(node, key, row: row + 1, dispatchcount, dispatchnodes, dispatchactivations): hit -> hit

tor first-duplicate-key-row { row: i64, dispatchcount: i64, dispatchnodes: [64]i64, dispatchactivations: [64]i64 } -> i64
first-duplicate-key-row = switch()
| [row >= dispatchcount or row >= 64] -> -1
| default |> cap64(n: row): rc
    |> at64(t: dispatchnodes, i: rc): node
    |> at64(t: dispatchactivations, i: rc): key
    |> duplicate-key-forward(node, key, row: row + 1, dispatchcount, dispatchnodes, dispatchactivations): dup
    |> if(dup == 1)
        | then -> row
        | else |> first-duplicate-key-row(row: row + 1, dispatchcount, dispatchnodes, dispatchactivations): found -> found

// Dynamic row selection: scan the evaluator-owned ordered dispatch schedule
// and choose the first composite instance unanswered by receipt context. Row
// position is evidence for this scan only, never identity; insertion or
// retraction of earlier rows cannot make a static prefix count impersonate an
// unanswered instance.
tor select-dispatch-row { row: i64, dispatchcount: i64, dispatchnodes: [64]i64, dispatchactivations: [64]i64, receiptcount: i64, receiptnodes: [8]i64, receiptactivations: [8]i64 } -> i64
select-dispatch-row = switch()
| [row >= dispatchcount or row >= 64] -> -1
| default |> cap64(n: row): rc
    |> at64(t: dispatchnodes, i: rc): node
    |> at64(t: dispatchactivations, i: rc): key
    |> receipt-key-hit(node, key, r: 0, receiptcount, receiptnodes, receiptactivations): answered
    |> if(answered == 1)
        | then |> select-dispatch-row(row: row + 1, dispatchcount, dispatchnodes, dispatchactivations, receiptcount, receiptnodes, receiptactivations): selected -> selected
        | else -> row

tor complete-fit { failurecount: i64, selected: i64, driverfailurecount: i64 } -> i64
complete-fit = switch()
| [failurecount == 0 and selected == -1 and driverfailurecount == 0] -> 1
| default -> 0

tor evidence { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, invocationactivations: [8]i64, receiptnodes: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64, receiptactivations: [8]i64, evalfailurecount: i64, evalfailurenodes: [8]i64, evalfailureclasses: [8]i64, driverfailurecount: i64, driverfailurenodes: [8]i64, driverfailureclasses: [8]i64, driverfailureactivations: [8]i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, invocationactivations: [8]i64, receiptnodes: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64, receiptactivations: [8]i64, evalfailurecount: i64, evalfailurenodes: [8]i64, evalfailureclasses: [8]i64, driverfailurecount: i64, driverfailurenodes: [8]i64, driverfailureclasses: [8]i64, driverfailureactivations: [8]i64 }
evidence -> { complete, parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, invocationactivations, receiptnodes, receiptkinds, receiptplainints, receiptactivations, evalfailurecount, evalfailurenodes, evalfailureclasses, driverfailurecount, driverfailurenodes, driverfailureclasses, driverfailureactivations }

tor copy-failures { count: i64, index: i64, sourcenodes: [64]i64, sourceclasses: [64]i64, outnodes: [8]i64, outclasses: [8]i64 } -> { nodes: [8]i64, classes: [8]i64 }
copy-failures = switch()
| [index >= count or index >= 8] -> { nodes: outnodes, classes: outclasses }
| default |> at64(t: sourcenodes, i: index): node
    |> at64(t: sourceclasses, i: index): failureclass
    |> set8(xs: outnodes, index, value: node): nodes2
    |> set8(xs: outclasses, index, value: failureclass): classes2
    |> copy-failures(count, index: index + 1, sourcenodes, sourceclasses, outnodes: nodes2, outclasses: classes2): copied -> copied

tor collect-one { hit: i64, rowfield: i64, denot: i64, index: i64, dargcount: i64, dispatchrow: i64, fieldbase: i64, dargdispatch: [64]i64, dargfieldrows: [64]i64, dargdenotations: [64]i64, outcount: i64, fieldrows: [8]i64, plainints: [8]i64 } -> { count: i64, fieldrows: [8]i64, plainints: [8]i64 }
collect-one = if(hit == 1)
    | then |> set8(xs: fieldrows, index: outcount, value: rowfield - fieldbase): f2
        |> set8(xs: plainints, index: outcount, value: denot): p2
        |> collect-args(dargcount, index: index + 1, dispatchrow, fieldbase, dargdispatch, dargfieldrows, dargdenotations, outcount: outcount + 1, fieldrows: f2, plainints: p2): collected -> collected
    | else |> collect-args(dargcount, index: index + 1, dispatchrow, fieldbase, dargdispatch, dargfieldrows, dargdenotations, outcount, fieldrows, plainints): collected -> collected

tor collect-args { dargcount: i64, index: i64, dispatchrow: i64, fieldbase: i64, dargdispatch: [64]i64, dargfieldrows: [64]i64, dargdenotations: [64]i64, outcount: i64, fieldrows: [8]i64, plainints: [8]i64 } -> { count: i64, fieldrows: [8]i64, plainints: [8]i64 }
collect-args = switch()
| [index >= dargcount or outcount >= 8] -> { count: outcount, fieldrows, plainints }
| default |> at64(t: dargdispatch, i: index): owner
    |> at64(t: dargfieldrows, i: index): rowfield
    |> at64(t: dargdenotations, i: index): denot
    |> if(owner == dispatchrow)
        | then |> collect-one(hit: 1, rowfield, denot, index, dargcount, dispatchrow, fieldbase, dargdispatch, dargfieldrows, dargdenotations, outcount, fieldrows, plainints): collected -> collected
        | else |> collect-one(hit: 0, rowfield, denot, index, dargcount, dispatchrow, fieldbase, dargdispatch, dargfieldrows, dargdenotations, outcount, fieldrows, plainints): collected -> collected

tor terminal { parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, invocationactivations: [8]i64, receiptnodes: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64, receiptactivations: [8]i64, failurecount: i64, selected: i64, failurenodes64: [64]i64, failureclasses64: [64]i64, driverfailurecount: i64, driverfailurenode: i64, driverfailureclass: i64, driverfailureactivation: i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, invocationactivations: [8]i64, receiptnodes: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64, receiptactivations: [8]i64, evalfailurecount: i64, evalfailurenodes: [8]i64, evalfailureclasses: [8]i64, driverfailurecount: i64, driverfailurenodes: [8]i64, driverfailureclasses: [8]i64, driverfailureactivations: [8]i64 }
terminal = zero8(): zn
    |> zero8(): zc
    |> zero8(): zdn
    |> zero8(): zdc
    |> zero8(): zda
    |> copy-failures(count: failurecount, index: 0, sourcenodes: failurenodes64, sourceclasses: failureclasses64, outnodes: zn, outclasses: zc): failures
    |> set8(xs: zdn, index: 0, value: driverfailurenode): drivernodes
    |> set8(xs: zdc, index: 0, value: driverfailureclass): driverclasses
    |> set8(xs: zda, index: 0, value: driverfailureactivation): driveractivations
    |> complete-fit(failurecount, selected, driverfailurecount): complete
    |> evidence(complete, parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, invocationactivations, receiptnodes, receiptkinds, receiptplainints, receiptactivations, evalfailurecount: failurecount, evalfailurenodes: failures.nodes, evalfailureclasses: failures.classes, driverfailurecount, driverfailurenodes: drivernodes, driverfailureclasses: driverclasses, driverfailureactivations: driveractivations): out -> out

// The loop owns only selection/correlation. Evaluation owns schedule order;
// the membrane owns invocation. `driverfailure` class 1 is duplicate dispatch
// instance-key evidence and class 2 is fixed receipt-capacity exhaustion;
// both are lane-internal integer encodings, not final public vocabulary.
tor driver-loop { source: string, scope: string, captext: string, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, capfieldtext: string, fieldnamestarts: [8]i64, fieldnameends: [8]i64, armoutcomes: [32]i64, deliverycount: i64, deliverynodes: [16]i64, deliveryeffects: [16]i64, deliveryordinals: [16]i64, deliverydenotations: [16]i64, deliverytags: [16]i64, armeffects: [32]i64, parseverdict: i64, loweringnodecount: i64, receiptcount: i64, receiptnodescontext: [8]i64, receiptdenotations: [8]i64, receiptoutcomes: [8]i64, receiptactivationscontext: [8]i64, invocationcount: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, invocationactivations: [8]i64, receiptnodesevidence: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64, receiptactivationsevidence: [8]i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, invocationactivations: [8]i64, receiptnodes: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64, receiptactivations: [8]i64, evalfailurecount: i64, evalfailurenodes: [8]i64, evalfailureclasses: [8]i64, driverfailurecount: i64, driverfailurenodes: [8]i64, driverfailureclasses: [8]i64, driverfailureactivations: [8]i64 }
driver-loop = aburo/evaluator:evaluate(source, mode: 1, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, capfieldtext, fieldnamestarts, fieldnameends, receiptcount, receiptnodes: receiptnodescontext, receiptdenotations, receiptoutcomes, armoutcomes, deliverycount, deliverynodes, deliveryeffects, deliveryordinals, deliverydenotations, deliverytags, armeffects, receiptactivations: receiptactivationscontext): e
    |> first-duplicate-key-row(row: 0, e.dispatchcount, e.dispatchnodes, e.dispatchactivations): duplicate-row
    |> select-dispatch-row(row: 0, e.dispatchcount, e.dispatchnodes, e.dispatchactivations, receiptcount, receiptnodes: receiptnodescontext, receiptactivations: receiptactivationscontext): selected
    |> if(duplicate-row >= 0)
        | then |> cap64(n: duplicate-row): dr
            |> at64(t: e.dispatchnodes, i: dr): badnode
            |> at64(t: e.dispatchactivations, i: dr): badkey
            |> terminal(parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, invocationactivations, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, e.failurecount, selected: -1, failurenodes64: e.failurenodes, failureclasses64: e.failureclasses, driverfailurecount: 1, driverfailurenode: badnode, driverfailureclass: 1, driverfailureactivation: badkey): unruly -> unruly
        | else |> if(selected >= 0 and receiptcount < 8)
            | then |> zero8(): zf
                |> zero8(): zp
                |> cap64(n: selected): sr
                |> at64(t: e.dispatchcaps, i: sr): capability
                |> at8(t: capfieldbase, i: capability): fieldbase
                |> collect-args(e.dargcount, index: 0, dispatchrow: selected, fieldbase, e.dargdispatch, e.dargfieldrows, e.dargdenotations, outcount: 0, fieldrows: zf, plainints: zp): args
                |> ones8(): kinds
                |> at64(t: e.dispatchnodes, i: sr): node
                |> at64(t: e.dispatchactivations, i: sr): generation
                |> aburo/membrane:invoke(scope, node, capability, argcount: args.count, args.fieldrows, kinds, args.plainints): receipt
                |> set8(xs: invocationnodes, index: invocationcount, value: node): invocationnodes2
                |> set8(xs: invocationcaps, index: invocationcount, value: capability): invocationcaps2
                |> set8(xs: invocationactivations, index: invocationcount, value: generation): invocationactivations2
                |> set8(xs: receiptnodescontext, index: receiptcount, value: receipt.node): receiptnodescontext2
                |> set8(xs: receiptdenotations, index: receiptcount, value: receipt.plainint): receiptdenotations2
                |> set8(xs: receiptoutcomes, index: receiptcount, value: receipt.outcome): receiptoutcomes2
                |> set8(xs: receiptactivationscontext, index: receiptcount, value: generation): receiptactivationscontext2
                |> set8(xs: receiptnodesevidence, index: receiptcount, value: receipt.node): receiptnodesevidence2
                |> set8(xs: receiptkinds, index: receiptcount, value: receipt.kind): receiptkinds2
                |> set8(xs: receiptplainints, index: receiptcount, value: receipt.plainint): receiptplainints2
                |> set8(xs: receiptactivationsevidence, index: receiptcount, value: generation): receiptactivationsevidence2
                |> driver-loop(source, scope, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, capfieldtext, fieldnamestarts, fieldnameends, armoutcomes, deliverycount, deliverynodes, deliveryeffects, deliveryordinals, deliverydenotations, deliverytags, armeffects, parseverdict, loweringnodecount, receiptcount: receiptcount + 1, receiptnodescontext: receiptnodescontext2, receiptdenotations: receiptdenotations2, receiptoutcomes: receiptoutcomes2, receiptactivationscontext: receiptactivationscontext2, invocationcount: invocationcount + 1, invocationnodes: invocationnodes2, invocationcaps: invocationcaps2, invocationactivations: invocationactivations2, receiptnodesevidence: receiptnodesevidence2, receiptkinds: receiptkinds2, receiptplainints: receiptplainints2, receiptactivationsevidence: receiptactivationsevidence2): continued -> continued
            | else |> if(selected >= 0)
                | then |> cap64(n: selected): csr
                    |> at64(t: e.dispatchnodes, i: csr): capacitynode
                    |> at64(t: e.dispatchactivations, i: csr): capacitykey
                    |> terminal(parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, invocationactivations, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, e.failurecount, selected, failurenodes64: e.failurenodes, failureclasses64: e.failureclasses, driverfailurecount: 1, driverfailurenode: capacitynode, driverfailureclass: 2, driverfailureactivation: capacitykey): capacitystop -> capacitystop
                | else |> terminal(parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, invocationactivations, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, e.failurecount, selected, failurenodes64: e.failurenodes, failureclasses64: e.failureclasses, driverfailurecount: 0, driverfailurenode: 0, driverfailureclass: 0, driverfailureactivation: -1): done -> done

pub tor run { source: string, scope: string, captext: string, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, capfieldtext: string, fieldnamestarts: [8]i64, fieldnameends: [8]i64, armoutcomes: [32]i64, deliverycount: i64, deliverynodes: [16]i64, deliveryeffects: [16]i64, deliveryordinals: [16]i64, deliverydenotations: [16]i64, deliverytags: [16]i64, armeffects: [32]i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, invocationactivations: [8]i64, receiptnodes: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64, receiptactivations: [8]i64, evalfailurecount: i64, evalfailurenodes: [8]i64, evalfailureclasses: [8]i64, driverfailurecount: i64, driverfailurenodes: [8]i64, driverfailureclasses: [8]i64, driverfailureactivations: [8]i64 }
run = aburo/parse_api:parse(source, mode: 1): p
    |> if(p.verdict == 0)
        | then |> aburo/lowering:lower(source, mode: 1): l
            |> zero8(): receiptnodescontext0
            |> zero8(): receiptdenotations0
            |> negative8(): receiptoutcomes0
            |> negative8(): receiptactivationscontext0
            |> zero8(): invocationnodes0
            |> zero8(): invocationcaps0
            |> negative8(): invocationactivations0
            |> zero8(): receiptnodesevidence0
            |> zero8(): receiptkinds0
            |> zero8(): receiptplainints0
            |> negative8(): receiptactivationsevidence0
            |> driver-loop(source, scope, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, capfieldtext, fieldnamestarts, fieldnameends, armoutcomes, deliverycount, deliverynodes, deliveryeffects, deliveryordinals, deliverydenotations, deliverytags, armeffects, parseverdict: p.verdict, loweringnodecount: l.nodecount, receiptcount: 0, receiptnodescontext: receiptnodescontext0, receiptdenotations: receiptdenotations0, receiptoutcomes: receiptoutcomes0, receiptactivationscontext: receiptactivationscontext0, invocationcount: 0, invocationnodes: invocationnodes0, invocationcaps: invocationcaps0, invocationactivations: invocationactivations0, receiptnodesevidence: receiptnodesevidence0, receiptkinds: receiptkinds0, receiptplainints: receiptplainints0, receiptactivationsevidence: receiptactivationsevidence0): executed -> executed
        | else |> zero8(): zn0
            |> zero8(): zn1
            |> negative8(): za0
            |> zero8(): zn2
            |> zero8(): zn3
            |> zero8(): zn4
            |> negative8(): za1
            |> zero8(): zn5
            |> zero8(): zn6
            |> zero8(): zd0
            |> zero8(): zd1
            |> negative8(): zd2
            |> evidence(complete: 0, parseverdict: p.verdict, loweringnodecount: 0, invocationcount: 0, invocationnodes: zn0, invocationcaps: zn1, invocationactivations: za0, receiptnodes: zn2, receiptkinds: zn3, receiptplainints: zn4, receiptactivations: za1, evalfailurecount: 0, evalfailurenodes: zn5, evalfailureclasses: zn6, driverfailurecount: 0, driverfailurenodes: zd0, driverfailureclasses: zd1, driverfailureactivations: zd2): refused -> refused
