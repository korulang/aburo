---
type: belief
id: frag-plane-caps-policy-vs-structural
provenance: measured 2026-12-04 in the wide-planes lane, stage 1
ts: 2026-12-04
tags: [aburo, evaluator, planes, capacity, measurement]
provenance2: widened 2026-12-04 in wide-planes stage 2 with measured write-path shape limits
---

An evaluator plane cap is either a policy constant or a structural array
width, and the two cost differently by orders of magnitude — never treat a
cap as structural before reading its backing. valid-itercount read as a
fixed plane in lane notes; measured, it is one comparison in one switch
guard with no iteration-indexed array behind it, and lifting it 1024 to
65536 cost zero compile time within noise while the loud-overflow path
(class 12) survives untouched. The cell plane is the opposite shape:
[1024]i64 is a value-semantics array threaded through every evaluator
call, so widening it inflates both literal source size and per-call copy
traffic — its cost must be measured per step, not assumed from the
iteration result. The discipline generalizes: before any widening work,
classify the cap (grep the constant, find whether an array of that width
exists), pin overflow loudness first, and measure compile wall time on a
direct oracle before and after — the number, not the guess, decides how
far the plane honestly goes.

## Widening companion — the write-path shape limits measured in stage 2

Three write-path shapes are measured NOT available for capacity proofs, and
each is a separate upstream question, never a lane workaround: insertion
inside a loop each-body completes without failure yet leaves the store
count at zero (a 2100-iteration insert loop prints count 0); scan-phase
insertion into the SECOND declared store likewise completes clean with the
count reading zero, while the same insert into a fifth store fails loud
class 12 exactly as the write-guard rules — so single-store writes execute,
multi-store write resolution does not; and one insert block may carry at
most eight field writes (the staging arrays are [8]i64) — a 40-field block
dies at driver contract validation 23 before evaluation. The honest cell
plane proof beyond 1024 therefore wants either mass scan insertion (513+
rows, no fixture carries that) or multi-store resolution fixed upstream.

## Expression plane — structural width, measured stage 3

The expression plane is structural in the strict sense: [256]i64 parallel
rows cross parse, lowering, execution lowering, and evaluator signatures,
with width-minus-one clamps and scalar row-validity guards repeating the
capacity. Widening it to 512 therefore requires one semantic capacity across
array types, literal sentinel lengths, lookup scans, emission fit gates,
leaf-resolution sweep bounds, and evaluator row guards; a type-only edit
recreates the old boundary under correct types. Measured in the
expression-width-512 lane on the day24 direct oracle, clean local cache:
baseline 70.96s build+run against 72.30s after the lift, with both binaries
executing green — the cost of this doubling was within ordinary noise, but
the correct report is the pair of numbers rather than a zero-cost slogan.
Plane admission is not downstream completion: the merged Day 11 oracle fits
the widened plane (driver failure class 7 absent) and then fails later in
evaluator semantics, which must be reported as a downstream blocker rather
than read back as expression-capacity evidence.

## Widened planes do not remove backend-emission shape dependence

Stage 4 measurement in the Day 6 compression lane sharpens what “admitted”
means: a program can fit cells, iterations, and expression rows and still be
precisely blocked before execution by emitted-Zig pointer/value type errors.
The same lane reproduced that failure class on the day24 control while L14
compiled and executed green, so backend emission is shape-dependent rather
than a uniform widened-plane cost. A capacity proof is therefore three
separate receipts, never one: representation fits the plane; emitted Zig
typechecks; produced binary executes the oracle semantics. Day 6 measured
the first receipt decisively and failed at the second before any semantic
answer could be claimed.

## Recursive descent converts structural plane width into a depth ceiling

Evolved 2026-12-04 by the Day 6 clean-compiler measurement: widening a
structural plane does not merely add compile-time copy traffic when the
consumer recursively threads that plane by value. The expression parser's
operator-tail walkers were corrected to iterate rather than recurse once per
operator, yet the remaining precedence/parenthesis descent still crashed
before evaluation. LLDB pinned the cycle `expr-factor -> expr-project ->
expr-bitxor -> expr-bitand -> expr-shiftexpr -> expr-addexpr -> expr-term ->
expr-factor`; each activation carried six `[512]i64` expression arrays in
Input/Output structs, consuming roughly 300 KB per nested parenthesis cycle
in Debug output, so depth-12 generated arithmetic exhausted the macOS main
thread's 8 MB stack. ReleaseFast output crashed too. The general ruling is
therefore sharper than "measure copy cost": an algorithm over a widened
structural plane must be iterative, heap-resident, or otherwise avoid
plane-by-value recursion before the widened width can count as admitted for
deep inputs. Smaller controls staying green do not refute the ceiling; they
only show that shallow workloads fit beneath it.

## Heap-resident planes break the recursion ceiling — measured 2026-12-04, parser-depth lane

The depth ceiling measured in the oracle lane is not structural to recursive descent itself: it was structural to threading the widened plane BY VALUE through that descent. Evolved by the parser-depth lane measurement: the same depth-12 generated parenthesis arithmetic that exhausted the 8 MB main-thread stack under by-value planes parses to completion (parse=0, 1434 expression rows) once the six planes live once on the heap as std/list rows and cross the descent as pointer-width `*std/list:List_i64<list>` borrows — the shape koru regression 810_192 pins in fillpows. The oracle binary now executes to rc=0 instead of crashing in expr_addexpr_event.handler; failure moved downstream and changed class. The discipline sharpens again: a structural plane's admission cost is not merely copy traffic, it is the SHAPE of the algorithm threading it — recursion over borrowed heap state admits what recursion over value state cannot, without changing the plane's width or the parser's semantics. Append-only emission is the enabling invariant: rows append exactly at the count high-water mark, duplicate witnesses never rewrite, so shared mutable backing is observably identical to the value-threaded clamps it replaced. And the next wall is now precisely visible: 1434 rows against the 512-row expression plane fail loud at driver failure class 7 before any invocation — capacity widening is a separate question from depth, and the two must never be conflated in one verdict.
