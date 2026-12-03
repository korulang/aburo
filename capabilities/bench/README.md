# Aburo parser/driver benchmark harness

Tree pinned at lane creation: Aburo main `534222a`; harness commits sit on the local `bench-harness` worktree branch.

## Invocation

```sh
cd capabilities/bench
python3 run_bench.py          # 3 process runs, append bench-log.jsonl, rewrite baseline-summary.json
python3 run_bench.py 5 --rebuild
```

`run_bench.py` puts `/Users/larsde/src/koru-membrane-substrate/zig-out/bin` first in `PATH` and builds `stream_driver_bench.k` with `koruc build ... -OReleaseFast` only when the binary is absent or `--rebuild` is passed. `koruc` compile time is harness build cost and is **not** parser performance. The parser, lowering, evaluator, and driver loop measured here execute inside the compiled native probe at runtime.

## Measurement shape

The probe uses `std/time:now`, the substrate's monotonic `std.time.Instant`-backed nanosecond clock. It emits JSON lines with:

- `parse_ns` — direct `aburo/parse_api:parse` runtime.
- `lower_inclusive_ns` — direct `aburo/lowering:lower` runtime; this public surface re-parses internally, so the runner's `lower_increment_ns` is a derived approximation, not an isolated implementation clock.
- `driver_total_inclusive_ns` — complete `aburo/driver:run`: parse+lower plus repeated evaluator dispatch decisions, membrane invocation, admission, and receipt feedback. There is no standalone evaluator timing because the public evaluator surface cannot represent the driver's contract-derived streaming context without duplicating driver internals. The honest evaluator cost in this baseline is inside `driver_total_inclusive_ns`.

The workload is the existing streaming driver probe shape replicated at 10, 21, and 31 deliveries. Each scale runs the same Aburo source shape; the host fixture changes only the number of resource-boundary `line` deliveries. Scale 31 is the largest fully correct fit in the current fixed 64-row invocation/receipt evidence tables (`2*31+2 == 64`). A scale-200 driver measurement would be a capacity-overflow measurement, not a correct execution baseline.

## Correctness gate

A timing row is valid only with `correct: 1`. The probe recursively checks every generation's consume/count invocation and receipt rows: exact capability/node identity, generation key, and exact payload. It also checks producer and terminal endpoint receipts (`900`), completion, parse/lowering counts, and zero evaluator/driver failure rows. The runner refuses to write a summary if any row fails. A fast wrong answer is diagnostic noise, never a baseline.
