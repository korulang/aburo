# Day 11 scan bisect state — current lane `.lanes/day11-scan-bisect`

Oracle file edited in-lane: `capabilities/aoc-day11-native/l21_day11_end_to_end_oracle.k`.
Two real oracle-source atomic-block defects were fixed in BOTH embedded part sources:
1. `c.hit`/`c.diff` and dependent `c.ptrans` were split into separate chained captured blocks in ingestion and scan.
2. `c.bcup` was moved one block after `c.up1`.
Oracle still emits `8 0 8 8 PASS` for both parts, so these fixes are necessary but insufficient. Do not revert them without evidence.

Ideal Python simulation of scan algorithm using evaluator semantics (logical right shift) gives part1 rows:
`abcdffaa` = 334140716 and `ghjaabcc` = 50460204602. Thus core scan arithmetic shape is viable.
Important evaluator semantics: `>>` is logical, switches execute only FIRST true guard per iteration. Action arms lacking `st.phase == 2` repeat stale accept after completion, but writes target same valid final row and mainly waste work.

Probe evidence (all compile rc0):
- `probe_smallctl_day11.k`: simple nested done→for→switch state machine outputs `-2 2 17 0 0 PASS`; nested control/guard ownership works.
- `probe_chainctl_day11.k`: same with 9 chained capture blocks outputs `-2 2 17 0 0 PASS`; long chains do not break following guard scope.
- `probe_ingestctl_day11.k`: full ingestion + simple state machine outputs `-2 2 37 0 0 PASS`; ingestion/mutation volume does not inherently stall loop control.
- `probe_highordctl_day11.k`: capture field `act` at ordinal 56 still progresses (`-2 2 37 0 0 PASS`); high capture ordinals work in control.
- `probe_indexwrite_day11.k`: after full ingestion, dynamic indexed stored write `pd[c.idx].d: c.v` with idx5/v9 followed by constant+dynamic indexed reads prints `9 9 9`; indexed store writes/reads basically work.
- `probe_bitarith_day11.k`: direct arithmetic witness prints `0 0 4336 0 0 1 0`; `(4336>>0)&3=0`, shifts/xor equality primitives correct.
- `probe_calc_day11.k` (first calc probe caveat: phase9 does NOT suppress action guards, so evidence may be later iteration): packed metadata `10099000000030108` decoded slots psb/ppc/pfl/ebv/hit/diff/ptrans/npc/nfl = `1/0/99/0/0/0/3/1/8`. Before ptrans atomic fix this showed ptrans wrong; after source fix this probe is stale and should not be treated as current.
- `probe_postscan_pack_day11.k` using bit-packed final loop writes prints `0 8`, same bad output shape; not decisive because terminal print/loop index seam was later isolated.
- `probe_loopindex_day11.k` decisive current seam: scan REMOVED, full ingestion retained, final `for(0..16)` sums `pd[i].d` into e0/e1. Expected sums 28 (`abcdefgh`) and 22 (`ghjaaaaa` after forbidden-letter ingestion). Actual `0 12 PASS`. Therefore loop-payload indexed store read or loop-payload guard/binding in this nested structure is broken independent of scan.
- Constant indexed print probe `probe_constcells_day11.k` printed no numerics at all, only PASS: indexed store expressions in print arguments are not a useful witness surface.

Important evaluator/lower facts already read:
- `exec-control-switch` evaluator.k:1962+: first true guard only.
- `exec-control-loop` evaluator.k:2017+: payload passed as bind2 exact source span; iterations ascending.
- `eval-expr-bound` evaluator.k:~660+: leafkind1 binding resolved by exact span equality; leafkind4 indexed store read evaluates index expr and bounds-checks livecount.
- `expr-indexed-leaf` parse_api.k:694-705 parses index expression with `p.kids[1].kids[1]`; grammar in itemizer.k:181-189 has exprpath alternatives root+exprindex+exprpathrest.
- Static write plane limit is 64; oracle baseline cw=63/64. Probes must reuse existing write rows or pack into one write.
- Terminal print scalar values can be unreliable/misleading; prefer control behavior/copyout evidence. Direct prints in small probes appeared coherent but should not be overtrusted.

Next highest-value steps:
1. Build minimal loop-payload probe matrix distinguishing (a) payload guard partition, (b) payload arithmetic in index, (c) nested done→for payload binding. Ideally no full scan, compile small. Examples: after ingestion, loop `for(0..16)` accumulate literal 1 into e0/e1 by guard `[i<8]`; expected 8/8. Then accumulate `i` low bits or use `pd[i].d` expected 28/22. This separates guard vs indexed read.
2. Inspect lowering rows for guardlefts/right and exprleaf spans/indexexprs for `pd[i].d`; likely need a lowering probe. Suspect payload span mismatch or wrong exprindex child/base offset.
3. Once evaluator root fixed honestly at `src/`, validate oracle. Also consider adding `st.phase == 2` to scan action guards as an oracle program correctness fix (prevents terminal stale-accept repeat) — this is not a workaround, but measure first/after root fix.
4. Part2 embedded source differs intentionally: phase terminal divisor `(st.w + 1) / 4` vs part1 `/2`; do not "fix" as a typo without understanding double-successor design.
5. Validate controls L14/day24/day21, commit lane with World Model/Membrane sections. Compile using `/tmp/substrate-clean/zig-out/bin/koruc` directly and clean generated artifacts each time.

## 2026-12-05 continuation — mutation-evidence overflow isolated

New probes compiled rc=0 with `/tmp/substrate-clean/zig-out/bin/koruc`:

- `probe_loopmatrix_day11.k` one-field store, nested done→for payload/indexed-read matrix, stdout verbatim `8 8 28 92 28 76 PASS LOOPMATRIX`. Payload guards, payload arithmetic, and indexed store reads are correct in this shape.
- `probe_stridecopy_day11.k` four-field store post-ingestion copyout, stdout verbatim `2 0 1 7 6 13 16 PASS STRIDECOPY`. Multi-field insertion itself lands correct strided rows (`pd[0]=0,pd[1]=1,pd[7]=7,pd[8]=6,pd[15]=13,pd.count=16`).
- `probe_loopstride_copyout_day11.k` same four-field store followed by the same final loop plus a copyout loop, stdout verbatim `8 16 84 368 140 456 PASS STRIDELOOPCOPYOUT` where expected is `8 8 28 92 28 76`. Thus the failure is not insertion layout and not the terminal print surface; it is entering the loop after four-field ingestion.

Precise evaluator pressure: four-field ingestion emits 4 mutations per inserted row × 16 rows = 64 insertion mutations, plus line-boundary capture mutations. `src/evaluator.k` `apply-block` clamps mutation evidence with `cap64(n: mutationcount)` and has no loud overflow refusal. Once ingestion fills the 64-row mutation evidence plane, later write evidence overwrites row 63; mutation-applied/dedupe evidence is then corrupt and bounded-loop writes are repeatedly applied instead of being generation-scoped. The one-field matrix (16 insertion mutations) is green; the four-field matrix (64 insertion mutations before control writes) is red. This is an evaluator root defect/overflow discipline defect, not an oracle program defect. Per lane constraint, `src/evaluator.k` was not edited because the heap-planes lane owns it.

Oracle program defects already fixed in the oracle file remain valid: split dependent `hit/diff` → `ptrans` into separate atomic captured blocks and moved `bcup` after `up1` in both embedded sources. No oracle weakening; acceptance remains all four original pins.
