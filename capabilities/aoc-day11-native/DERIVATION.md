# Feasibility oracle — closed-form derivation scaffold for the scan arithmetic

## Verified foundations (this lane, committed)

- `feasibility_oracle.py` — exact DP feasibility, zero mismatches vs brute force.
- `truthtable.out` — zero inconsistencies over predicated features
  (s, sb, pc, hasv, straight_at_p, up1_ok, b2cont): a closed form over these
  few boundary predicates provably exists.
- Exact pair criterion: validity = straight-exists ∧ ≥2 distinct pair-start
  letters; distinct-letter pair-starts are automatically non-overlapping.

## Derivation skeleton (case analysis to complete)

Scan state: positions 0..p fixed, v = digit at p, b2 = digit at p-1,
s = 7-p free positions at p+1..7. Only s in 0..4 need analysis (s >= 5 always
feasible — five consecutive free positions always admit the aabcc packing:
pairs aa(0,1), cc(3,4), straight abc(1,2,3) sharing endpoint letters).

Straight completion cases (sb==0 means a new straight must involve free positions):
  - internal free straight: needs 3 consecutive free positions, i.e. s >= 3;
    letters free (abc always works, non-forbidden).
  - straight start at p: needs s >= 2 and v+1, v+2 non-forbidden and <= 25.
  - straight start at p-1: needs s >= 1 and b2+1 == v and v+1 non-forbidden <= 25.

Pair completion capacity: positions p..7 form a contiguous run of s+1
positions (straddle pair at (p,p+1) has forced letter v; free pairs take any
letters). Max non-overlapping adjacent pairs in the run: floor((s+1)/2).
Pair distinctness interacts with prefix pair letters pc/hasv: prefix count 2
satisfies pairs outright; count 1 needs one new pair with a letter != the
existing one (straddle pair fails this only if v == existing letter); count 0
needs two new distinct-letter pairs.

Joint packing constraint: positions shared between straight and pairs. Known
tight packings: 5 free positions suffice unconditionally (aabcc pattern);
4 positions do NOT suffice from scratch (pairs (0,1)+(2,3) consume all
adjacencies leaving no strictly-increasing triple) so s == 4 feasibility
depends on boundary straddle exploitation and prefix state; smaller s needs
correspondingly more prefix/boundary help.

## Implementation contract

The scan loop body evaluates this closed form once per (p,v) check as
arithmetic over: s (= 7-p arithmetic), sb and pair-state maintained
incrementally as the scan descends positions, boundary predicates
straight_at_p / up1_ok / b2cont as arithmetic on v and b2 with the equality
primitive 1/((x-y)^2+1) and forbidden-letter product tests. Target: under 100
expression rows for the check, scan bodies written once, worst-case 138
iterations — every pinned scan (including both part-2 successors) inside the
1024 control cap with no loop-body duplication.

## Completed threshold form (verified in this lane)

`joint_packing_verify.py` completes the skeleton as a minimum-free-position
threshold. Let `sap` mean `v+1` and `v+2` are legal letters, `bcup` mean
`b+1==v` and `v+1` is legal, `hv` mean the one existing pair letter is `v`,
and `h1` mean it is `v+1`. With pair count `pc` capped at two and fixed-prefix
straight bit `sb`:

- `sb=1`: need `0` free positions for `pc=2`, `1+hv` for `pc=1`, `3` for `pc=0`.
- `sb=0, pc=0`: need `5-(sap|bcup)`.
- `sb=0, pc=1`: need `4-(sap|bcup)-bcup*(1-h1)`.
- `sb=0, pc=2`: need `3-2*bcup-sap*(1-bcup)`.

Feasibility is exactly `s >= need` (plus candidate-legality). The `h1` term is
not optional: exhaustive automaton verification shows it distinguishes the
unique tight `s=2, pc=1` boundary packing in which the only new pair is forced
to letter `v+1`. Verification is exhaustive over all 48,692 automaton states
reachable from non-forbidden prefixes of length at most eight and all remaining
lengths 0..5: 292,146 checks, zero mismatches
(`joint_packing_verify.out`).

## Measured transcription blocker (this lane)

The red-first oracle now contains a full scan/completion state machine using
this threshold form, packed forbidden/start-letter bit masks, a 3-bit need
lookup, stream-time forbidden jump, per-row prefix metadata, completion
metadata carry-forward, and base-26 encode. It fits the capture-write plane at
`cw=63/64`, but the measured expression plane is `exprs=316/256` for both part
sources (`dp_compile.out`). The precise blocker is therefore 60 expression rows,
not the control-iteration cap and not the write-row cap. The fallback
per-candidate/bounded-enumeration shape remains unmeasured in this lane.
