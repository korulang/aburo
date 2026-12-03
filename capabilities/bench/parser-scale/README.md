# Aburo parser-scale benchmark

Tree pinned at lane creation: Aburo main `1f5d4f4`; harness and results sit on
the local `parser-scale-bench` worktree branch.

Same harness family as the stream-driver bench one directory up — correctness
gate before numbers, machine-readable JSONL, min-estimator across process
runs, koruc compile time excluded as harness build cost. The difference is the
scaling dimension: the stream bench scales delivery count against constant
source; this bench scales **source complexity** against the itemizer/parser/
lowering front end.

## Invocation

```sh
cd capabilities/bench/parser-scale
python3 generate_parser_scale.py     # regenerate probe + expectations + sources
python3 run_parser_scale_bench.py    # 3 process runs, append parser-scale-log.jsonl
python3 run_parser_scale_bench.py 5 --rebuild
```

`generate_parser_scale.py` is the committed generator. It programmatically
emits Aburo source programs of scaling size — no hand-written fixtures — the
Koru probe with those sources embedded as literals, and the exact expectation
table. `parser_scale_bench.k`, `parser_scale_expectations.json`, and
`parser_scale_sources.json` are generated and committed for inspectability;
edit the generator, never the outputs.

## Workloads

Three families x scales 4/16/64 (chain_items additionally 256):

- **chain_items** — N independent sibling chain items, each a two-step
  invocation chain `produce-nI(): p |> consume-nI(value: p)` on one line.
  Stresses the item table (16 rows), invocation table (64 rows), per-line
  scanning.
- **handler_arms** — one root invocation carrying N outcome arm lines, each
  arm body one invocation. Stresses the arm table (32 rows) and arm attachment.
- **capture_blocks** — N capture/captured block pairs. Stresses the capture
  table (32 rows), seed/write tables (64 rows), the capture second pass.

Scales are chosen to cross every fixed-table boundary: at scale 64 every
family is past at least one capacity; chain_items scale 256 sits at 512
invocations against a 64-row table.

## Correctness gate

A timing row is valid only when every evidence field exact-matches the
generator's expectation: verdict, item/invocation/arm/capture/seed/write
counts, all overflow counters, lowering refusal count, and byte-exact span
spot-checks (item 0/15 spans, invocation rows 0/7/31/63 call+verb spans, arm
0/31 starts, capture name spans). Row 63 is the capacity-edge invocation row;
at scale 64/256 it must carry exact evidence for the 64th invocation while the
count runs honestly past the table. The runner refuses to write a summary if
any row mismatches; a fast wrong parse is noise, never a baseline. The gate
has teeth in practice: during harness construction it caught two expectation
defects (newline-inclusive item-end span guess; an imposed parse/lowering
count-semantics equality the oracle deliberately leaves unpinned).

The lowering count check is the **completeness invariant**
`nodecount + nodeoverflow == invocationcount` rather than equality with the
parse total: the LOWER-OVF oracle deliberately leaves the overflow-case count
disposition unpinned, so the gate pins exactly the honesty property — every
invocation accounted for, overflow explicit — plus the exact overflow count.

## Measured results (min ns of 3 process runs, ReleaseFast, tree 1f5d4f4)

Correctness: **exact at every scale in every family**. Counts run honest past
all table boundaries (chain256: invocationcount 512 with invocationoverflow
448; itemoverflow 240 against the 16-row item table; handler64: armcount 64
with armoverflow 32; capture64: capcount 64 against 32 rows), span spot-checks
byte-exact including capacity-edge rows, zero lowering refusals, verdict 0
everywhere. **No silent truncation found anywhere.** Overflow is counted, never
dropped — the loud-honest outcome.

Phase timings (min ns):

| workload | scale | itemize | parse | lower incl. | lower incr. (derived) |
|---|---|---|---|---|---|
| chain_items | 4 (8 inv) | 2,792 | 123,584 | 197,875 | 66,542 |
| chain_items | 16 (32 inv) | 10,750 | 488,625 | 1,014,166 | 516,041 |
| chain_items | 64 (128 inv) | 39,542 | 1,956,750 | 13,304,625 | 11,347,875 |
| chain_items | 256 (512 inv) | 157,583 | 7,674,000 | 212,314,917 | 204,440,417 |
| handler_arms | 4 | 17,208 | 167,208 | 208,166 | 40,958 |
| handler_arms | 16 | 12,042 | 517,250 | 859,084 | 269,334 |
| handler_arms | 64 | 38,000 | 1,989,250 | 6,908,041 | 4,736,250 |
| capture_blocks | 4 | 15,833 | 187,958 | 232,042 | 42,416 |
| capture_blocks | 16 | 14,542 | 665,042 | 939,750 | 232,000 |
| capture_blocks | 64 | 56,917 | 2,808,584 | 3,867,834 | 1,012,001 |

`lower_increment` is derived (`lower_inclusive - parse`); `lower` re-parses
internally, so it approximates the lowering-only cost. `parse_increment` is
derivable but noise-dominated at small scales; scale-4 rows carry warmup noise
the min estimator only partly dampens (a process-warmup row is emitted and
discarded before measurement).

## What breaks first at scale: structural findings

1. **Lowering is superlinear — the headline.** Lowering increment ratios per
   4x scale in chain_items: 7.8x, 22x, 18x — quadratic or worse, against
   linear parse and itemize. Cause read in `src/lowering.k` main loop: an
   unconditional all-pairs scan nesting `for(0..argumentcount)` inside
   `for(0..invocationcount)` with `resolve-walk` invoked per pair — cost grows
   with the product of the two honest totals, quadratic in program size for
   argument-carrying sources. Capture_blocks (zero invocations) scales
   linearly (ratios 5.5x, 4.4x), isolating the quadratic term to the
   invocation/argument join. At 512 invocations lowering is 27x the parse cost
   of the same source and widening. Recorded as
   `concepts/frag-lowering-argument-scan-is-all-pairs-quadratic.md`.
2. **Parse is linear but constant-heavy.** ~4.0x per 4x scale in every family
   — linear in lines/bytes — but roughly 50x the itemize cost per line
   (chain64: 1.96ms parse vs 40us itemize for 64 lines). The strict-grammar
   oracle runs multiple `std/parser:parse` grammar parses per line
   (classify-line, shape-code, scan-arm, nested-invocation, capline-kind).
3. **Itemize is linear and cheap** throughout (0.6us/line at scale 256).
4. **Count-semantics asymmetry, not a defect.** Parse `invocationcount` is the
   honest logical total past capacity; lowering `nodecount` clamps at the
   64-row table with the remainder in `nodeoverflow`. The completeness
   invariant `nodecount + nodeoverflow == invocationcount` holds exactly at
   every scale. The LOWER-OVF oracle deliberately leaves this disposition
   unpinned; nothing is silent, but a consumer reading `nodecount` alone
   cannot distinguish exactly-64 from 512 invocations without checking
   `nodeoverflow`.
5. **Itemizer treats capture/captured block heads as items.** capture_blocks
   measures itemcount 2 per block pair (128 items at scale 64, itemoverflow
   112). Not contradiction evidence — block heads need item ownership for
   seed/write rows — but it is observed behavior worth knowing when reading
   item evidence for structural blocks.

## Disk hygiene

The worktree's `.zig-cache` is removed between iterations (`rm -rf .zig-cache`
before rebuilds); the backend-binary cache hit makes rebuilds ~25s when the
linked closure is unchanged.
