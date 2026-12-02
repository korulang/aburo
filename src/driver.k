// Aburo execution driver — narrow complete-program runtime orchestration.
//
// This module owns only the feedback loop across the already-separated seams:
// complete-source parse acceptance, lowering-count evidence, evaluator
// dispatch decisions, membrane invocation, and tagged plain-int receipt
// feedback. The evaluator remains decision-only; the membrane remains the
// only invocation boundary. Receipt outcome identity is carried back as
// evaluator context unchanged. Before the loop starts, evaluator vocabulary
// rows (capability count, name spans, field bases/counts/spans) and outcome/
// effect rows are derived from the served scope manifest — the manifest text
// itself is the flat byte text every span indexes, so no probe-fed vocabulary
// table participates anywhere in the lane. Unsupported contract evidence is
// a loud pre-invocation driver refusal, not positional inference. No source
// scanning, verb meaning, file input, repeated-effect delivery, custody,
// references, text, or AoC puzzle logic lives here.
//
// Narrowness is explicit fixed-row evidence for the sample-scale tracer:
// delivery transport carries at most 32 rows per closed batch/context, while
// invocation, receipt, and failure evidence carry at most 64 rows — one row
// per instance in the evaluator's fixed 64-row schedule. These widths cover
// the public 21-line sample (21 deliveries, 44 ordered invocations/receipts)
// and are not an unbounded-streaming claim. Dispatch evidence is re-evaluated
// after every receipt, but row position is never identity. The driver scans
// the evaluator-owned ordered instance schedule and selects the first row
// unanswered under the composite (static node, activation generation) key;
// duplicate keys and receipt-capacity exhaustion are explicit lane-internal
// driver failures rather than ordering guesses. Delivery rows are membrane
// transport output admitted into evaluator context after each producing
// invocation. They are never execution-context input, and admission over the
// fixed 32-row delivery width refuses loudly instead of truncating.

import aburo/parse_api
import aburo/lowering
import aburo/evaluator
import aburo/membrane
import aburo/contract
import aburo/vocabulary
import std/runtime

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

tor set64 { xs: [64]i64, index: i64, value: i64 } -> [64]i64
set64 = capture { xs, index, value }
    ! as a |> captured { xs[@as(usize, @intCast(a.index))]: a.value }
    | captured r -> r.xs

tor zero64 { } -> [64]i64
zero64 -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor negative64 { } -> [64]i64
negative64 -> [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor cap32d { n: i64 } -> i64
cap32d = switch()
| [n < 0] -> 0
| [n > 31] -> 31
| default -> n

tor at32d { t: [32]i64, i: i64 } -> i64
at32d -> t[@as(usize, @intCast(i))]

tor zero32 { } -> [32]i64
zero32 -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

// Admission seam defense. Classes are lane-internal integer encodings:
// 3 malformed ordinal evidence (bad count, non-dense, or non-monotone),
// 4 duplicate ordinal, 5 uncorrelated envelope evidence, 6 fixed delivery
// capacity exhaustion. They are refusals before evaluation, never repairs.
tor ordinal-shape-walk { ordinals: [32]i64, count: i64, index: i64 } -> i64
ordinal-shape-walk = switch()
| [index >= count or index >= 32] -> 0
| default |> cap32d(n: index): row
    |> at32d(t: ordinals, i: row): ordinal
    |> if(ordinal != index)
        | then -> 1
        | else |> ordinal-shape-walk(ordinals, count, index: index + 1): bad -> bad

tor duplicate-ordinal-inner { ordinals: [32]i64, count: i64, i: i64, j: i64 } -> i64
duplicate-ordinal-inner = switch()
| [j >= count or j >= 32] -> 0
| default |> cap32d(n: i): ir
    |> cap32d(n: j): jr
    |> at32d(t: ordinals, i: ir): iv
    |> at32d(t: ordinals, i: jr): jv
    |> if(iv == jv)
        | then -> 1
        | else |> duplicate-ordinal-inner(ordinals, count, i, j: j + 1): dup -> dup

tor duplicate-ordinal-walk { ordinals: [32]i64, count: i64, i: i64 } -> i64
duplicate-ordinal-walk = switch()
| [i + 1 >= count or i >= 31] -> 0
| default |> duplicate-ordinal-inner(ordinals, count, i, j: i + 1): here
    |> if(here == 1)
        | then -> 1
        | else |> duplicate-ordinal-walk(ordinals, count, i: i + 1): dup -> dup

tor correlated-fit { receiptnode: i64, node: i64 } -> i64
correlated-fit = switch()
| [receiptnode == node] -> 1
| default -> 0

tor admission-failure-class { existingcount: i64, batchcount: i64, ordinalbad: i64, duplicate: i64, correlated: i64 } -> i64
admission-failure-class = switch()
| [batchcount < 0 or batchcount > 32 or ordinalbad == 1] -> 3
| [duplicate == 1] -> 4
| [correlated != 1] -> 5
| [existingcount + batchcount > 32] -> 6
| default -> 0

tor admission-copy-count { batchcount: i64, failureclass: i64 } -> i64
admission-copy-count = switch()
| [failureclass == 0] -> batchcount
| default -> 0

// Translate one invocation-enclosed membrane batch into evaluator delivery
// rows. Producer node identity is attached from the producing invocation;
// effect identity, ordinal, payload denotation, and tag are copied unchanged.
tor admit-batch { producernode: i64, batchcount: i64, batcheffects: [32]i64, batchordinals: [32]i64, batchkinds: [32]i64, batchplainints: [32]i64, correlated: i64, deliverycount: i64, deliverynodes: [32]i64, deliveryeffects: [32]i64, deliveryordinals: [32]i64, deliverydenotations: [32]i64, deliverytags: [32]i64 } -> { failureclass: i64, count: i64, nodes: [32]i64, effects: [32]i64, ordinals: [32]i64, denotations: [32]i64, tags: [32]i64 }
admit-batch = ordinal-shape-walk(ordinals: batchordinals, count: batchcount, index: 0): ordinalbad
    |> duplicate-ordinal-walk(ordinals: batchordinals, count: batchcount, i: 0): duplicate
    |> admission-failure-class(existingcount: deliverycount, batchcount, ordinalbad, duplicate, correlated): failureclass
    |> admission-copy-count(batchcount, failureclass): copycount
    |> capture { count: deliverycount, nodes: deliverynodes, effects: deliveryeffects, ordinals: deliveryordinals, denotations: deliverydenotations, tags: deliverytags }
    ! as a |> for(0..@as(usize, @intCast(copycount)))
        ! each bu |> cap32d(n: @as(i64, @intCast(bu))): brow
            |> at32d(t: batcheffects, i: brow): effect
            |> at32d(t: batchordinals, i: brow): ordinal
            |> at32d(t: batchkinds, i: brow): kind
            |> at32d(t: batchplainints, i: brow): plainint
            |> cap32d(n: a.count): outrow
            |> captured {
                count: a.count + 1,
                nodes[@as(usize, @intCast(outrow))]: producernode,
                effects[@as(usize, @intCast(outrow))]: effect,
                ordinals[@as(usize, @intCast(outrow))]: ordinal,
                denotations[@as(usize, @intCast(outrow))]: plainint,
                tags[@as(usize, @intCast(outrow))]: kind
            }
    | captured r -> { failureclass, r.count, r.nodes, r.effects, r.ordinals, r.denotations, r.tags }


tor cap64 { n: i64 } -> i64
cap64 = switch()
| [n < 0] -> 0
| [n > 63] -> 63
| default -> n

// Composite receipt evidence: one row answers a dispatch instance only when
// both halves of the (static node, generation) key match. There is no static
// node fallback — repeated generations of one node are distinct instances.
tor receipt-key-hit { node: i64, key: i64, r: i64, receiptcount: i64, receiptnodes: [64]i64, receiptactivations: [64]i64 } -> i64
receipt-key-hit = switch()
| [r >= receiptcount or r >= 64] -> 0
| default |> at64(t: receiptnodes, i: r): rn
    |> at64(t: receiptactivations, i: r): ra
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
tor select-dispatch-row { row: i64, dispatchcount: i64, dispatchnodes: [64]i64, dispatchactivations: [64]i64, receiptcount: i64, receiptnodes: [64]i64, receiptactivations: [64]i64 } -> i64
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

tor evidence { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
evidence -> { complete, parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, invocationactivations, receiptnodes, receiptkinds, receiptplainints, receiptactivations, evalfailurecount, evalfailurenodes, evalfailureclasses, driverfailurecount, driverfailurenodes, driverfailureclasses, driverfailureactivations }

tor copy-failures { count: i64, index: i64, sourcenodes: [64]i64, sourceclasses: [64]i64, outnodes: [64]i64, outclasses: [64]i64 } -> { nodes: [64]i64, classes: [64]i64 }
copy-failures = switch()
| [index >= count or index >= 64] -> { nodes: outnodes, classes: outclasses }
| default |> at64(t: sourcenodes, i: index): node
    |> at64(t: sourceclasses, i: index): failureclass
    |> set64(xs: outnodes, index, value: node): nodes2
    |> set64(xs: outclasses, index, value: failureclass): classes2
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

tor terminal { parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, failurecount: i64, selected: i64, failurenodes64: [64]i64, failureclasses64: [64]i64, driverfailurecount: i64, driverfailurenode: i64, driverfailureclass: i64, driverfailureactivation: i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
terminal = zero64(): zn
    |> zero64(): zc
    |> zero64(): zdn
    |> zero64(): zdc
    |> zero64(): zda
    |> copy-failures(count: failurecount, index: 0, sourcenodes: failurenodes64, sourceclasses: failureclasses64, outnodes: zn, outclasses: zc): failures
    |> set64(xs: zdn, index: 0, value: driverfailurenode): drivernodes
    |> set64(xs: zdc, index: 0, value: driverfailureclass): driverclasses
    |> set64(xs: zda, index: 0, value: driverfailureactivation): driveractivations
    |> complete-fit(failurecount, selected, driverfailurecount): complete
    |> evidence(complete, parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, invocationactivations, receiptnodes, receiptkinds, receiptplainints, receiptactivations, evalfailurecount: failurecount, evalfailurenodes: failures.nodes, evalfailureclasses: failures.classes, driverfailurecount, driverfailurenodes: drivernodes, driverfailureclasses: driverclasses, driverfailureactivations: driveractivations): out -> out

// Contract derivation refusal evidence. The class is the derive seam's
// lane-internal refusal class; no invocation is attempted after it.
tor contract-refusal { parseverdict: i64, loweringnodecount: i64, failureclass: i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
contract-refusal = zero64(): zn0
    |> zero64(): zn1
    |> negative64(): za0
    |> zero64(): zn2
    |> zero64(): zn3
    |> zero64(): zn4
    |> negative64(): za1
    |> zero64(): zn5
    |> zero64(): zn6
    |> zero64(): zd0
    |> zero64(): zd1
    |> negative64(): zd2
    |> set64(xs: zd0, index: 0, value: 0): dnodes
    |> set64(xs: zd1, index: 0, value: failureclass): dclasses
    |> set64(xs: zd2, index: 0, value: -1): dactivations
    |> evidence(complete: 0, parseverdict, loweringnodecount, invocationcount: 0, invocationnodes: zn0, invocationcaps: zn1, invocationactivations: za0, receiptnodes: zn2, receiptkinds: zn3, receiptplainints: zn4, receiptactivations: za1, evalfailurecount: 0, evalfailurenodes: zn5, evalfailureclasses: zn6, driverfailurecount: 1, driverfailurenodes: dnodes, driverfailureclasses: dclasses, driverfailureactivations: dactivations): refused -> refused

// The loop owns only selection/correlation. Evaluation owns schedule order;
// the membrane owns invocation. `driverfailure` class 1 is duplicate dispatch
// instance-key evidence, class 2 is fixed receipt-capacity exhaustion, and
// classes 3/4/5/6 are malformed-ordinal, duplicate-ordinal, uncorrelated,
// and delivery-capacity admission refusals; all are lane-internal integer
// encodings, not final public vocabulary.
tor driver-loop { source: string, scope: string, captext: string, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, capfieldtext: string, fieldnamestarts: [8]i64, fieldnameends: [8]i64, armoutcomes: [32]i64, deliverycount: i64, deliverynodes: [32]i64, deliveryeffects: [32]i64, deliveryordinals: [32]i64, deliverydenotations: [32]i64, deliverytags: [32]i64, armeffects: [32]i64, parseverdict: i64, loweringnodecount: i64, receiptcount: i64, receiptnodescontext: [64]i64, receiptdenotations: [64]i64, receiptoutcomes: [64]i64, receiptactivationscontext: [64]i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodesevidence: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivationsevidence: [64]i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
driver-loop = aburo/evaluator:evaluate(source, mode: 1, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, capfieldtext, fieldnamestarts, fieldnameends, receiptcount, receiptnodes: receiptnodescontext, receiptdenotations, receiptoutcomes, armoutcomes, deliverycount, deliverynodes, deliveryeffects, deliveryordinals, deliverydenotations, deliverytags, armeffects, receiptactivations: receiptactivationscontext): e
    |> first-duplicate-key-row(row: 0, e.dispatchcount, e.dispatchnodes, e.dispatchactivations): duplicate-row
    |> select-dispatch-row(row: 0, e.dispatchcount, e.dispatchnodes, e.dispatchactivations, receiptcount, receiptnodes: receiptnodescontext, receiptactivations: receiptactivationscontext): selected
    |> if(duplicate-row >= 0)
        | then |> cap64(n: duplicate-row): dr
            |> at64(t: e.dispatchnodes, i: dr): badnode
            |> at64(t: e.dispatchactivations, i: dr): badkey
            |> terminal(parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, invocationactivations, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, e.failurecount, selected: -1, failurenodes64: e.failurenodes, failureclasses64: e.failureclasses, driverfailurecount: 1, driverfailurenode: badnode, driverfailureclass: 1, driverfailureactivation: badkey): unruly -> unruly
        | else |> if(selected >= 0 and receiptcount < 64)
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
                |> correlated-fit(receiptnode: receipt.node, node): correlated
                |> admit-batch(producernode: node, batchcount: receipt.deliverycount, batcheffects: receipt.deliveryeffects, batchordinals: receipt.deliveryordinals, batchkinds: receipt.deliverykinds, batchplainints: receipt.deliveryplainints, correlated, deliverycount, deliverynodes, deliveryeffects, deliveryordinals, deliverydenotations, deliverytags): admitted
                |> set64(xs: invocationnodes, index: invocationcount, value: node): invocationnodes2
                |> set64(xs: invocationcaps, index: invocationcount, value: capability): invocationcaps2
                |> set64(xs: invocationactivations, index: invocationcount, value: generation): invocationactivations2
                |> if(admitted.failureclass != 0)
                    | then |> terminal(parseverdict, loweringnodecount, invocationcount: invocationcount + 1, invocationnodes: invocationnodes2, invocationcaps: invocationcaps2, invocationactivations: invocationactivations2, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, e.failurecount, selected, failurenodes64: e.failurenodes, failureclasses64: e.failureclasses, driverfailurecount: 1, driverfailurenode: node, driverfailureclass: admitted.failureclass, driverfailureactivation: generation): admissionstop -> admissionstop
                    | else |> set64(xs: receiptnodescontext, index: receiptcount, value: receipt.node): receiptnodescontext2
                        |> set64(xs: receiptdenotations, index: receiptcount, value: receipt.plainint): receiptdenotations2
                        |> set64(xs: receiptoutcomes, index: receiptcount, value: receipt.outcome): receiptoutcomes2
                        |> set64(xs: receiptactivationscontext, index: receiptcount, value: generation): receiptactivationscontext2
                        |> set64(xs: receiptnodesevidence, index: receiptcount, value: receipt.node): receiptnodesevidence2
                        |> set64(xs: receiptkinds, index: receiptcount, value: receipt.kind): receiptkinds2
                        |> set64(xs: receiptplainints, index: receiptcount, value: receipt.plainint): receiptplainints2
                        |> set64(xs: receiptactivationsevidence, index: receiptcount, value: generation): receiptactivationsevidence2
                        |> driver-loop(source, scope, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, capfieldtext, fieldnamestarts, fieldnameends, armoutcomes, deliverycount: admitted.count, deliverynodes: admitted.nodes, deliveryeffects: admitted.effects, deliveryordinals: admitted.ordinals, deliverydenotations: admitted.denotations, deliverytags: admitted.tags, armeffects, parseverdict, loweringnodecount, receiptcount: receiptcount + 1, receiptnodescontext: receiptnodescontext2, receiptdenotations: receiptdenotations2, receiptoutcomes: receiptoutcomes2, receiptactivationscontext: receiptactivationscontext2, invocationcount: invocationcount + 1, invocationnodes: invocationnodes2, invocationcaps: invocationcaps2, invocationactivations: invocationactivations2, receiptnodesevidence: receiptnodesevidence2, receiptkinds: receiptkinds2, receiptplainints: receiptplainints2, receiptactivationsevidence: receiptactivationsevidence2): continued -> continued
            | else |> if(selected >= 0)
                | then |> cap64(n: selected): csr
                    |> at64(t: e.dispatchnodes, i: csr): capacitynode
                    |> at64(t: e.dispatchactivations, i: csr): capacitykey
                    |> terminal(parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, invocationactivations, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, e.failurecount, selected, failurenodes64: e.failurenodes, failureclasses64: e.failureclasses, driverfailurecount: 1, driverfailurenode: capacitynode, driverfailureclass: 2, driverfailureactivation: capacitykey): capacitystop -> capacitystop
                | else |> terminal(parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, invocationactivations, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, e.failurecount, selected, failurenodes64: e.failurenodes, failureclasses64: e.failureclasses, driverfailurecount: 0, driverfailurenode: 0, driverfailureclass: 0, driverfailureactivation: -1): done -> done

// Refusal-class join across the two derivation seams. Vocabulary scan or
// capacity refusals precede contract-row refusals; either is a loud
// pre-invocation driver refusal, never a repair.
tor vocabulary-or-contract-failure { vocabfailure: i64, contractfailure: i64 } -> i64
vocabulary-or-contract-failure = switch()
| [vocabfailure != 0] -> vocabfailure
| default -> contractfailure

pub tor run { source: string, scope: string } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
run = aburo/parse_api:parse(source, mode: 1): p
    |> if(p.verdict == 0)
        | then |> aburo/lowering:lower(source, mode: 1): l
            |> std/runtime:scope-manifest(name: scope)
                | ok manifest |> aburo/vocabulary:derive(manifest): vocab
                    |> aburo/contract:derive(manifest, source, vocab.capcount, l.armcount, l.armoverflow, l.armitems, l.armkinds, armnamestarts: l.namestarts, armnameends: l.nameends, l.nodecount, l.nodeitems, l.nodearms, l.nodeverbstarts, l.nodeverbends): derived
                    |> vocabulary-or-contract-failure(vocabfailure: vocab.failureclass, contractfailure: derived.failureclass): contractfailure
                    |> if(contractfailure == 0)
                        | then |> zero64(): receiptnodescontext0
                            |> zero64(): receiptdenotations0
                            |> negative64(): receiptoutcomes0
                            |> negative64(): receiptactivationscontext0
                            |> zero64(): invocationnodes0
                            |> zero64(): invocationcaps0
                            |> negative64(): invocationactivations0
                            |> zero64(): receiptnodesevidence0
                            |> zero64(): receiptkinds0
                            |> zero64(): receiptplainints0
                            |> negative64(): receiptactivationsevidence0
                            |> zero32(): deliverynodes0
                            |> zero32(): deliveryeffects0
                            |> zero32(): deliveryordinals0
                            |> zero32(): deliverydenotations0
                            |> zero32(): deliverytags0
                            |> driver-loop(source, scope, captext: manifest, vocab.capcount, vocab.capnamestarts, vocab.capnameends, vocab.capfieldbase, vocab.capfieldcounts, capfieldtext: manifest, vocab.fieldnamestarts, vocab.fieldnameends, derived.armoutcomes, deliverycount: 0, deliverynodes: deliverynodes0, deliveryeffects: deliveryeffects0, deliveryordinals: deliveryordinals0, deliverydenotations: deliverydenotations0, deliverytags: deliverytags0, derived.armeffects, parseverdict: p.verdict, loweringnodecount: l.nodecount, receiptcount: 0, receiptnodescontext: receiptnodescontext0, receiptdenotations: receiptdenotations0, receiptoutcomes: receiptoutcomes0, receiptactivationscontext: receiptactivationscontext0, invocationcount: 0, invocationnodes: invocationnodes0, invocationcaps: invocationcaps0, invocationactivations: invocationactivations0, receiptnodesevidence: receiptnodesevidence0, receiptkinds: receiptkinds0, receiptplainints: receiptplainints0, receiptactivationsevidence: receiptactivationsevidence0): executed -> executed
                        | else |> contract-refusal(parseverdict: p.verdict, loweringnodecount: l.nodecount, failureclass: contractfailure): refused -> refused
                | not-found |> contract-refusal(parseverdict: p.verdict, loweringnodecount: l.nodecount, failureclass: 20): missing -> missing
        | else |> zero64(): zn0
            |> zero64(): zn1
            |> negative64(): za0
            |> zero64(): zn2
            |> zero64(): zn3
            |> zero64(): zn4
            |> negative64(): za1
            |> zero64(): zn5
            |> zero64(): zn6
            |> zero64(): zd0
            |> zero64(): zd1
            |> negative64(): zd2
            |> evidence(complete: 0, parseverdict: p.verdict, loweringnodecount: 0, invocationcount: 0, invocationnodes: zn0, invocationcaps: zn1, invocationactivations: za0, receiptnodes: zn2, receiptkinds: zn3, receiptplainints: zn4, receiptactivations: za1, evalfailurecount: 0, evalfailurenodes: zn5, evalfailureclasses: zn6, driverfailurecount: 0, driverfailurenodes: zd0, driverfailureclasses: zd1, driverfailureactivations: zd2): refused -> refused
