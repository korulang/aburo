---
artifact: aoc2015-day17-native-blocked-analysis
status: resolved-measured-stream-control-plane
created: 2026-12-04
lane: .lanes/aoc2015-day17 (branch lane/aoc2015-day17, based on main c5ff9c0)
---

# AoC 2015 Day 17 native lane — precise blocker evidence

## Reference contract measured this session

`koru/tests/regression/810_AOC_2015/810_171_day17_part1/input.k` and
`810_172_day17_part2/input.k` were read before design. Both use the same
five-line statement corpus:

```text
20
15
10
5
5
```

At target 25 part 1 `expected.txt` and `actual.txt` pin `4`; part 2 pins `3`.
The minimum cardinality is 2 containers, and exactly 3 minimum-cardinality
subsets exist. Lane copies are byte-identical to the references, sha256
`38d2b00fbe6308487f76b134360ae49939b0f7e41488962ed069588f16a31856`, 5 lines /
13 bytes each. These are statement-scale oracles, not the personalized
target-150 puzzle input; no personalized input/answer pair exists in the
reference assets. The real-input bitmask shape is also outside the measured
1024-iteration control slice if n=20 (`2^20*20` flattened bit steps), so the
honest vertical target here is the pinned statement corpus (`2^5*5 = 160`).

## Membrane and oracle built

`container_ints_part1.kz` / `container_ints_part2.kz` own only file reading,
positive-decimal validation, tagged positional transport (`-1` then capacity),
source-order delivery, and loud input failure classes. The Aburo source in
`l22_day17_end_to_end_oracle.k` owns store insertion, computed mask count
(`1 << st.ingested`), flattened mask/bit indexing, shift/bit selection,
subset-sum accumulation, exact-target counting, and branchless
minimum-cardinality/best-count tracking. `print-int` owns only decimal output.

The oracle is red-first and was not greened by expectation edits. Variants
measured in this lane all stopped at the same control-plane seam before any
puzzle output: direct untagged cells, tagged pair cells, fixed-width tuple
cells, constant versus computed flattened-loop bound, capture-field order, and
the pinned switch-default control spelling.

## Measured blocker

Final direct oracle stdout, exit 0:

```text
RED L22-001 c=0 p=0 ef=0 ec=0 df=1 dc=1 da=-1 in0=0 ic0=0 inv=1 nodes=5 exprs=67 refs=0 arms=10 cw=13 fc=2 v0=263,283 v1=324,330 v2=681,687 v3=1348,1357 v4=1388,1397
RED L22-002 c=0 p=0 ef=0 ec=0 df=1 dc=1 da=-1 in0=0 ic0=0 inv=1 nodes=5 exprs=112 refs=0 arms=10 cw=22 fc=2 v0=379,399 v1=440,446 v2=797,803 v3=2000,2009 v4=2040,2049
```

Node span `v0=263,283` (part 1; `379,399` part 2) is exactly the producer
invocation `container-ints-part1/2` in the embedded Aburo source. Thus the
stream driver admits/invokes the producer once (`inv=1`, `in0=0`, `ic0=0`) and
then stops on driver class 1: duplicate activationless dispatch of that same
producer node (`drivern0=0`, `da=-1`). Parse is green (`p=0`), lowering has no
refusals (`refs=0`), expression rows fit, and there is no evaluator failure
(`ef=0`). This is not a bitmask arithmetic red and not input parsing; it is
the streaming control-plane duplicate-producer seam.

Controls in this same lane are green, exit 0. Day 14:

```text
1120
PASS L20-001 native-reindeer-distance-part1 complete-no-failure
689
PASS L20-002 native-reindeer-points-part2 complete-no-failure
```

Day 1 L14:

```text
186276
PASS L14-001 native-file-lines-frequency-top-three-print complete no-eval-or-driver-failure
```

No compiler, evaluator, driver, or Koru source was edited.

## Resolution measured 2026-12-04

Two separate seams were measured apart. First, the duplicate activationless
producer dispatch was program-shape evidence, not a driver defect: the final
loop print continuation was flattened to column zero, where the arm parser
honestly classifies `|` as a protocol outcome arm (kind 0). Control-owned
`done` continuations are member arms and must be indented; deeper indentation
denotes control membership. Indenting the final continuation to the same shape
as the green day14 control removed the duplicate producer schedule with
pristine driver/evaluator sources.

Second, with ownership spelled correctly the oracle reached the nested loop
and printed 0. State evidence isolated the fault to insertion field ownership:
`cups.liters` read back ordinal-valued data. `merge-write-rows` used the
insertion field's written ordinal as the store field slot. That is correct
only when insertion order accidentally matches declaration order (as day14's
control does); day17 writes `ordinal` before `liters` while the store declares
`liters` first. The lowering now resolves each insertion field name against
the target store's declared field rows and carries that declared slot into the
unified write table.

Measured oracle stdout after the repair:

```text
4
PASS L22-001 native-container-bitmask-part1 complete-no-failure
3
PASS L22-002 native-container-minimum-part2 complete-no-failure
```
