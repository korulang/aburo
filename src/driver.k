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
// evidence is re-evaluated cumulatively in stable lowering schedule order;
// `cursor` is therefore the count of prefix rows already invoked, not a
// capability-independent scheduler. A later general driver must replace that
// prefix coverage with explicit row-selection evidence.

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


tor zero16 { } -> [16]i64
zero16 -> [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

// Activationless migration context: the current driver admits no effect
// deliveries, joins no contract effect identity, and every membrane receipt
// it feeds back answers activationless static or terminal work keyed -1.
// This is the explicit empty execution context of the schema migration, not
// a semantic claim about effect traffic.
tor negative32 { } -> [32]i64
negative32 -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor complete-fit { failurecount: i64, dispatchcount: i64, cursor: i64 } -> i64
complete-fit = switch()
| [failurecount == 0 and dispatchcount <= cursor] -> 1
| default -> 0

tor evidence { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, receiptnodes: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64, evalfailurecount: i64, evalfailurenodes: [8]i64, evalfailureclasses: [8]i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, receiptnodes: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64, evalfailurecount: i64, evalfailurenodes: [8]i64, evalfailureclasses: [8]i64 }
evidence -> { complete, parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, receiptnodes, receiptkinds, receiptplainints, evalfailurecount, evalfailurenodes, evalfailureclasses }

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

tor terminal { parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, receiptnodes: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64, failurecount: i64, dispatchcount: i64, cursor: i64, failurenodes64: [64]i64, failureclasses64: [64]i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, receiptnodes: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64, evalfailurecount: i64, evalfailurenodes: [8]i64, evalfailureclasses: [8]i64 }
terminal = zero8(): zn
    |> zero8(): zc
    |> copy-failures(count: failurecount, index: 0, sourcenodes: failurenodes64, sourceclasses: failureclasses64, outnodes: zn, outclasses: zc): failures
    |> complete-fit(failurecount, dispatchcount, cursor): complete
    |> evidence(complete, parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, receiptnodes, receiptkinds, receiptplainints, evalfailurecount: failurecount, evalfailurenodes: failures.nodes, evalfailureclasses: failures.classes): out -> out

tor driver-loop { source: string, scope: string, captext: string, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, capfieldtext: string, fieldnamestarts: [8]i64, fieldnameends: [8]i64, armoutcomes: [32]i64, parseverdict: i64, loweringnodecount: i64, receiptcount: i64, receiptnodescontext: [8]i64, receiptdenotations: [8]i64, receiptoutcomes: [8]i64, cursor: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, receiptnodesevidence: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, receiptnodes: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64, evalfailurecount: i64, evalfailurenodes: [8]i64, evalfailureclasses: [8]i64 }
driver-loop = zero16(): dz16
    |> negative32(): an32
    |> negative8(): ra8
    |> aburo/evaluator:evaluate(source, mode: 1, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, capfieldtext, fieldnamestarts, fieldnameends, receiptcount, receiptnodes: receiptnodescontext, receiptdenotations, receiptoutcomes, armoutcomes, deliverycount: 0, deliverynodes: dz16, deliveryeffects: dz16, deliveryordinals: dz16, deliverydenotations: dz16, deliverytags: dz16, armeffects: an32, receiptactivations: ra8): e
    |> if(e.dispatchcount > cursor and receiptcount < 8)
        | then |> zero8(): zf
            |> zero8(): zp
            |> at64(t: e.dispatchcaps, i: cursor): capability
            |> at8(t: capfieldbase, i: capability): fieldbase
            |> collect-args(e.dargcount, index: 0, dispatchrow: cursor, fieldbase, e.dargdispatch, e.dargfieldrows, e.dargdenotations, outcount: 0, fieldrows: zf, plainints: zp): args
            |> ones8(): kinds
            |> at64(t: e.dispatchnodes, i: cursor): node
            |> aburo/membrane:invoke(scope, node, capability, argcount: args.count, args.fieldrows, kinds, args.plainints): receipt
            |> set8(xs: invocationnodes, index: cursor, value: node): invocationnodes2
            |> set8(xs: invocationcaps, index: cursor, value: capability): invocationcaps2
            |> set8(xs: receiptnodescontext, index: receiptcount, value: receipt.node): receiptnodescontext2
            |> set8(xs: receiptdenotations, index: receiptcount, value: receipt.plainint): receiptdenotations2
            |> set8(xs: receiptoutcomes, index: receiptcount, value: receipt.outcome): receiptoutcomes2
            |> set8(xs: receiptnodesevidence, index: receiptcount, value: receipt.node): receiptnodesevidence2
            |> set8(xs: receiptkinds, index: receiptcount, value: receipt.kind): receiptkinds2
            |> set8(xs: receiptplainints, index: receiptcount, value: receipt.plainint): receiptplainints2
            |> driver-loop(source, scope, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, capfieldtext, fieldnamestarts, fieldnameends, armoutcomes, parseverdict, loweringnodecount, receiptcount: receiptcount + 1, receiptnodescontext: receiptnodescontext2, receiptdenotations: receiptdenotations2, receiptoutcomes: receiptoutcomes2, cursor: cursor + 1, invocationnodes: invocationnodes2, invocationcaps: invocationcaps2, receiptnodesevidence: receiptnodesevidence2, receiptkinds: receiptkinds2, receiptplainints: receiptplainints2): continued -> continued
        | else |> terminal(parseverdict, loweringnodecount, invocationcount: cursor, invocationnodes, invocationcaps, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, e.failurecount, e.dispatchcount, cursor, failurenodes64: e.failurenodes, failureclasses64: e.failureclasses): done -> done

pub tor run { source: string, scope: string, captext: string, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, capfieldtext: string, fieldnamestarts: [8]i64, fieldnameends: [8]i64, armoutcomes: [32]i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [8]i64, invocationcaps: [8]i64, receiptnodes: [8]i64, receiptkinds: [8]i64, receiptplainints: [8]i64, evalfailurecount: i64, evalfailurenodes: [8]i64, evalfailureclasses: [8]i64 }
run = aburo/parse_api:parse(source, mode: 1): p
    |> if(p.verdict == 0)
        | then |> aburo/lowering:lower(source, mode: 1): l
            |> zero8(): receiptnodescontext0
            |> zero8(): receiptdenotations0
            |> negative8(): receiptoutcomes0
            |> zero8(): invocationnodes0
            |> zero8(): invocationcaps0
            |> zero8(): receiptnodesevidence0
            |> zero8(): receiptkinds0
            |> zero8(): receiptplainints0
            |> driver-loop(source, scope, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, capfieldtext, fieldnamestarts, fieldnameends, armoutcomes, parseverdict: p.verdict, loweringnodecount: l.nodecount, receiptcount: 0, receiptnodescontext: receiptnodescontext0, receiptdenotations: receiptdenotations0, receiptoutcomes: receiptoutcomes0, cursor: 0, invocationnodes: invocationnodes0, invocationcaps: invocationcaps0, receiptnodesevidence: receiptnodesevidence0, receiptkinds: receiptkinds0, receiptplainints: receiptplainints0): executed -> executed
        | else |> zero8(): zn0
            |> zero8(): zn1
            |> zero8(): zn2
            |> zero8(): zn3
            |> zero8(): zn4
            |> zero8(): zn5
            |> zero8(): zn6
            |> evidence(complete: 0, parseverdict: p.verdict, loweringnodecount: 0, invocationcount: 0, invocationnodes: zn0, invocationcaps: zn1, receiptnodes: zn2, receiptkinds: zn3, receiptplainints: zn4, evalfailurecount: 0, evalfailurenodes: zn5, evalfailureclasses: zn6): refused -> refused
