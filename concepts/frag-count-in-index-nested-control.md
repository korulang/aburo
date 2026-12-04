---
type: belief
id: frag-count-in-index-nested-control
provenance: day3 divisor bisection lane, 2026-12-05
ts: 2026-12-05
tags: [aburo, evaluator, control, store, index-expression, semantics-gap]
---

An indexed store read whose index expression nests the store's own count
metadata leaf — `powers[powers.count - 1].value` — mis-evaluates inside
nested control (stream-arm done-chained bounded for, switch arm, insert
initializer), while the same program with a payload-binding index
`powers[k - 1]` evaluates exactly. Measured 2026-12-05 on main 5b73818:
the doubling insert `value: powers[powers.count - 1].value * 2` writes
rows 1,0,2,0,4 over iterations k=0..4 where honest doubling is 1,2,4,8,16;
`powers[k - 1]` in the identical shape writes exactly 1,2,4,8,16, and
both `powers.count + 100` as a bare initializer leaf and
`powers[0].value + 100` as a fixed-index initializer read are correct.
The gap is therefore neither count visibility nor store-read visibility
in insert initializers but specifically the count leaf nested inside the
index expression. A second unseparated gap rides the same vertical: in a
wide loop (130 iterations) rows inserted inside the loop read back zero
at late iterations and count metadata reads zero, while rows inserted
before the loop read correctly throughout — store state written inside
long-running control does not stably read back. Neither gap is routed
around: both are pinned red-first and the end-to-end oracle stays red
until the evaluator is fixed.

A third measured topology gap layers on both (2026-12-05, same lane):
splitting the fused build+consume loop into a narrow build loop whose
done arm chains the wide consumer loop is refused at contract derivation
with driver class 23 before any evaluation — control loops chained off
another loop's done arm are unsupported topology today. The fused loop
is therefore the only currently-derivable shape for build-then-consume
in one activation, and it is exactly the shape the first two gaps
corrupt. The day3 vertical is blocked on the conjunction, not on any
one seam.

RESOLVED 2026-12-05 (lane count-in-index-fix): the count-in-index gap was
never control-machine semantics — it was one lowering scan. `path-dot-walk`
in src/lowering.k scanned for the FIRST dot in a leaf span; for an indexed
read whose index expression nests a dotted leaf (`powers[powers.count - 1]`
in `powers[powers.count - 1].value`) the first dot is the index-interior
one, so the field segment resolved as the garbage span `count - 1].value`
to slot -1. The evaluator's indexed-read cell arithmetic
`base + idx * rowfields + slot` then read exactly one cell behind the
honest row — a one-row-lagged read that reproduces the measured 1,0,2,0,4
doubling exactly (k=2 reads row 0 → writes 2; k=3 reads row 1 → writes 0;
k=4 reads row 2 → writes 4). `powers[k - 1]` carries no dot inside the
brackets, which is why the payload-binding shape was exact. Fix: the dot
scan carries bracket depth and only accepts dots at depth zero
(`path-dot-depth-walk`); bracket-free spans scan exactly as before, so
capture paths and write paths are unchanged. Pin oracle
count_in_index_pin.k flipped green unweakened: prints 24, PASS
COUNTIDX-001 complete=1 evalf=0 driverf=0.

The in-wide-loop writeback gap did NOT share this root and remains open.
Post-fix scan evidence (scan_probe.k, v1/v2): at iteration k=6 the k==6
guard fires (ev.k6 reads back 6) but powers row values already read zero
while count still reads 5 in some shapes; by k=30 guards no longer fire
or their writes do not persist (k30=0), and the per-iteration capture
accumulator forest.count reads back zero at done despite default-arm
traffic — capture/store state written inside the wide loop degrades as
iteration count grows, with zero eval failures (evalf=0 throughout).
T22 post-fix still reads p1=2 p4=0 pc=0. The mechanism is unlocalized;
leading suspicion is per-iteration state threading in exec-control-loop
or write-block persistence across chained blocks, both of which narrow
loops survive. The gap is iteration-count-dependent, not shape-dependent.

CORRECTED 2026-12-06 (lane wide-loop-fix, base 51a35c9): the wide-loop
degradation is NOT iteration-count-dependent — that claim was inference,
not measurement, and it is falsified. Measured this lane, all evalf=0:
probe_t25.k (sibling topology, T22 shape, loop count rows.count *
forest.width = 25) reads p1=2 p4=0 pc=0 — byte-identical to T22 at count
130. probe_t6pin.k (same shape, pin's exact narrow bound forest.width + 1
= 6) reads the identical p1=2 p4=0 pc=0. scan_probe6.k (nested
done-chained topology, count 6) reads traffic=0 against honest >= 1.
Count-independent means static: the corruption is shape-dependent
resolution or write-path semantics, not rolling compaction, not iteration
budget, not per-iteration overwrite at scale. Compaction is eliminated as
a suspect by construction: the terminal control loop runs inside one
evaluate() call and compact-stream-state threads statecells unchanged.
Measured evidence matrix: pin (count-in-index initializer, count 6)
GREEN 24; binding-index doubling shapes red at every count with rows
0-1 correct (powers[0]=1, powers[1]=2) and rows >= 2 reading zero-valued
at done while powers.count reads 0 despite 5 inserts not failing any
bounds check — indexed reads of rows that would be out of range MUST
fail class 10, so the rows exist with wrong values and the bare count
leaf misreads independently. Unlocalized suspects in order: resolution
of binding-indexed read rows or their write targets in insert
initializers inside control loops, bare count-leaf resolution as a write
RHS, capture overwrite-block slot resolution in multi-write default
arms. Lane probes committed: scan_probe3.k (capture-accumulation scan),
scan_probe6.k, probe_t25.k, probe_t6pin.k, micro_probe.k, probe2.k —
the last two hit an unseparated evalf=1 evalc0=1 evaln0=-1 refusal in
shapes the scan probes never exercised (bare payload-binding insert
initializer leaf; literal 130 loop bound with 8+ guard arms), itself
unpinned evidence worth a separate seam.

NARROWED FURTHER same session: pin_bindidx.k — the exact green pin shape
with only the initializer swapped to binding-index powers[k - 1] — flips
GREEN verbatim (24, PASS BINDIDX-001). The payload-binding initializer is
exonerated in narrow control. Which exposes a witness weakness in the
green oracle itself: the pin's 24 evidence reads only powers[1] and
powers[2]. Rows 3+ are unwitnessed in every currently-green shape, so
'doubling degrades past row 2 in all shapes including the pin' is not
excluded by any green control and is consistent with every red measured:
T22 p1=2 correct (row 1 witnessed correct everywhere) p4=0, scan probes'
v6=0. The red remainder localizes to: rows past 2 in-loop doubling reads
OR literal-index store reads of rows >= 3 as bare snapshot RHS OR the
bare count leaf as write RHS OR multi-write overwrite blocks — the next
discriminating probe is the green pin shape with the default arm reading
powers[3]/powers[4] added to the accumulation arithmetic, one compile.

FURTHER same session: pin_rows34.k — pin shape witnessing rows 3 and 4
in the accumulation arithmetic — GREEN verbatim (48 = 24+8+16, PASS
ROWS34-001). Doubling rows 0-4 are correct in the pin shape end to end;
the store rows themselves are exonerated. pin_bareleaf.k — pin shape plus
two chained single-write overwrite blocks reading bare leaves
(ev.p4: powers[4].value, ev.pc: powers.count) in the default arm — RED:
stdout prints only the first chain print (48), invocation count truncates
to inv=2 against an expected longer chain, verdict evidence r0=5 r1=48.
The corruption therefore localizes to the snapshot overwrite-block shape
itself — chained/multi overwrite captured blocks in wide-loop default
arms — not to rows, not to initializers, not to iteration count. The
truncated print chain is itself anomalous (later prints missing) and may
be the same seam or a neighbouring one; unpinned.

CORRECTED 2026-12-06 (lane arm-write-walk-fix, base c459f24): the
"overwrite snapshot shape red seam" was never a write defect at all —
it was witness-channel truncation, and the prior lane's localization
("corruption localizes to the snapshot overwrite-block shape itself")
was inference from a broken measurement channel, not measurement.
Inversion probes decisive: with print order reversed (ev.p4 printed
FIRST), pin-shape writes all land correctly — literal write ev.p4: 7
reads back 7 in both block positions, store-read write ev.p4:
powers[4].value reads back 16 — across single-block multi-write AND
chained-block shapes. exec-arm-write-walk, merge-write-rows block-id
assignment, and capture-write application are exonerated end to end;
first-write-lands evidence was an artifact of only the first chained
print ever executing. Root cause: append-control-print in
src/evaluator.k emitted exactly ONE terminal-control print dispatch —
node-for-arm resolves only the first invocation node of the done arm —
so chained print-int invocations past the first never minted dispatch
rows (inv=2 against 3 prints + stream). Fix: the emission iterates all
node rows of the print arm in a capture/for accumulation loop with
scan-loop-style conditional index writes. Post-fix evidence: pin
shapes print full chains (48/16/x, inv=4); scan_probe guards fire and
persist through k=129 with traffic=1220 (was k30+ dead, traffic=0);
count_in_index_pin 24 and pin_rows34 48 controls green verbatim.

NEWLY EXPOSED SEAM (was masked by the witness channel): re-evaluation
rounds re-apply arm inserts cumulatively. Decisive arithmetic
progression, one compile (probe_count.k): powers.count printed once at
done reads 5 (honest); printed three times chained reads 5, 10, 15 —
each membrane receipt triggers a re-evaluation round and each round
re-applies every insert. Count leaves read storecounts[root] directly
(eval-expr-bound leafkind 5), so the corruption is real row
duplication, not resolution. Capture overwrites multiply too:
scan_probe traffic=1220 against honest ~122 with 10 print receipts.
Within round 1 all state is honest. The seam is re-evaluation replay
semantics in the streaming driver/evaluator state threading — whether
re-evaluation is meant to replay deterministically from a fixed
baseline or dedupe write application by generation key — unlocalized,
next lane's root question. pin_bareleaf stays red only on this seam:
prints 48/16/15 against verdict receipts[3]==5.

FALSIFIED same lane, same session: the re-application seam is not a
missing fixed baseline. Hypothesis — replay is total per round, so
threading cumulative statecells/statestorecounts/stateseeded as the
next round's input is the multiplication — predicts that threading the
drain's original baseline instead yields stable counts. Measured
opposite: with baseline threading, chained powers.count prints read
1/2/3 (one insert visible per round) against honest 5 — so replay is
watermark-gated partial, not total, and cumulative threading is load
-bearing for writes that legitimately apply once. Yet with cumulative
threading every insert re-applies per round (5/10/15). The seam is
therefore the missing write-application dedupe across re-evaluation
rounds: mutation evidence (mutationactivations keys) does not thread
through stream-step at all — its signature carries only
statecells/statestorecounts/stateseeded — so re-expanded control
instances cannot skip already-applied writes. Activation keys are
stable across rounds (keybase threads in streamcontrol index 1), which
is the join key a dedupe would use. Experiment reverted; driver.k in
the lane carries no diff.

RESOLVED 2026-12-04 (lane write-dedupe, base 217c4f5): the re-application
seam was the missing cross-round write-application dedupe, exactly as
localized. Mutation evidence now threads the streaming driver as cumulative
stream state: evaluate-stream accepts startmutationcount plus the six
evidence arrays (zero-defaulted), seed-static-roots initializes the round's
evidence from them instead of empty, and the driver carries the evaluator's
output evidence through stream-step/stream-drain/stream-admission/
compact-stream-state/driver-stream-tail alongside statecells/storecounts/
seeded. The dedupe itself is evaluator-owned: apply-block scans rows
[0, mutationstart) — prior-round applications only — for the composite
(block, ordinal, activation-generation) key and skips re-application on a
hit. Rows appended inside the live round never participate, so bounded-loop
iterations of one activation, which share their key honestly within a single
round, still apply in full. Seed writes needed no dedupe: the seeded array
already guards re-introduction structurally, and activationless terminal
writes keyed -1 dedupe correctly on the same mechanism since -1 is stable
across rounds. Measured green, one compile each: probe_count chained prints
read 5/5/5 (was 5/10/15) with inv=4 evalf=0; pin_bareleaf prints 48/16/5
PASS BARELEAF-001. Koru surface facts cost two compiles: call parens hug
arguments (PARSE003), and bare-argument punning is mandatory — a label whose
value leaf name matches the field is a parse error, not style (PARSE005).


REVISED 2026-12-06 (lane class23): the third paragraph's class-23 topology
reading was never the contract seam refusing chained loops. Measured against
the exact oracle source with lowering-row evidence: the guard
`| [0 < k + 1]` used `<`, which the cmpop grammar never spelled, so the line
failed shape parse, scan-ok zeroed the arm-row write, and the never-written
zero row read back as a phantom kind-0 outcome arm — validation class 23 was
the phantom, not the topology. Implementing `<` across grammar, cmpop
projection, and guard comparison clears derivation entirely (driverf=0,
evaluation reached). Chained done-to-done loops are NOT contract-refused;
what remains unsupported is evaluator execution of a loop nested inside
another loop's done arm — exec-control-loop runs one loop level per arm and
never recurses — plus indentation-parent derivation reading same-indent
guard/each arms as siblings of the enclosing done arm, which executes loop3's
guards in loop2's done context where the loop payload is absent (class 6).
The topology gap is real but lives in expansion recursion and membership
derivation, not in the contract seam.

RESOLVED 2026-12-04 (lane class23): done-chained nested-loop expansion is
evaluator recursion plus direct body membership, not contract topology and
not a reason to weaken the oracle. The ruled indentation discipline is that
a deeper guard belongs to its nearer control arm while a same-indent guard
belongs outward; the l16 oracle text itself was therefore mis-indented, and
repairing that text was pin repair rather than semantic weakening. Lowering's
parent-edge derivation was correct once given honest indentation. Evaluation
now completes a done arm's own writes, detects a `for` chained on that done
arm, expands that nested loop before any dependent continuation, and carries
the innermost done arm forward as the terminal print continuation. Guard and
default execution select direct children of the switch arm; descendants of a
nested control are not flattened into the enclosing body where their loop
payload is absent. Foggy forest's unweakened l16 oracle prints the required
all-tree and checkerboard counts through the full driver pipeline. Residual
scope is explicit: loops chained on guard or each arms are neither ruled nor
implemented by this vertical; only the done-chained expansion shape pressured
by L07/l16 is resolved here.
