---
type: belief
id: frag-plane-caps-policy-vs-structural
provenance: measured 2026-12-04 in the wide-planes lane, stage 1
ts: 2026-12-04
tags: [aburo, evaluator, planes, capacity, measurement]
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
