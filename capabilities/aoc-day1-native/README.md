# AoC Day 1 native lane — L00 sample-scale transport

`sample_scale_transport_oracle.k` is the L00 oracle. A target-native `.kz`
host producer emits the checked-in public Dusty Shed sample's 21 integer
lines in order, then `done 900`. The membrane carries those deliveries into
the compiler-owned streaming admission projection, the driver admits each one
in order, and the evaluator mints generations 0 through 20 for the canonical
two-invocation consume/count effect arm before routing the terminal outcome.

This is a fixed-width sample-scale tracer under the lane-order Q9 ruling and
the ST03 streaming architecture. It proves ordered streaming transport for
exactly the public 21-line sample shape; it is not a paged-streaming,
cancellation, custody, file-input, frequency-arithmetic, or unbounded-producer
claim.

## Fixed widths after ST03

| surface | width | sample requirement | overflow behavior |
|---|---:|---:|---|
| Koru invocation-local delivery collection | 32 | 21 | host panic at capacity |
| `std/runtime:invoke-ordinal` delivery projection | 32 | 21 | host panic over 32 |
| streaming admission window | 1 delivery per callback | 1 per emission | malformed ordinal/kind is driver admission failure evidence |
| evaluator live instance schedule | 64 rows | 4 rows for one canonical generation | evaluator schedule-capacity failure class 5 |
| streaming activation/receipt working context | 64 rows | bounded by the live schedule | evaluator class 5 precedes independent working-context overflow in legal streaming shapes |
| streaming invocation/receipt evidence arrays | 64 physical rows | rolling tracer evidence | logical counts may exceed 64; ST40 pins count 82 and this is not schedule overflow |

The ST03 rolling design retires the old cumulative closed-batch schedule
premise. Completed generations are compacted instead of accumulated across the
whole input. The current key-base discipline retains the newest completed
generation while admitting the next one, so the peak live schedule contains
the static rows plus at most two generation copies. For the canonical
producer+terminal topology there are two static rows. A 31-node effect-arm
body exactly fits at peak (`2 + 2*31 = 64`); a 32-node body crosses the fixed
boundary on its second admission (`2 + 2*32 = 66`) and must fail loudly.

## Red-first measurements

The first pinned oracle was compiled against the pre-widening consumer
surface and failed at compile time where the oracle required `[64]i64`
receipt evidence but `src/driver.k` still returned `[8]i64` rows. After the
consumer rows were widened, the first runtime measurement failed inside the
substrate with `ordinal effect delivery capacity overflow`: the registered
host collector still had a 16-row capacity even though the invoke-ordinal
projection had been widened. After both substrate constants moved to 32, the
then-closed-batch driver completed but reported only 34 invocations — 16
generation pairs plus producer/terminal — because the evaluator's conceptual
activation×node pair scan was itself clamped at pair index 63 even though the
canonical sample needs only 44 instance rows. Unclamping that scan control,
while retaining the 64-row row-store boundary and adding explicit
schedule-capacity failure evidence, exposed the real remaining behavior
without widening instance storage.

Final oracle evidence: `PASS L00-001`, `PASS L00-002`, and `PASS L00-003`
for 21 ordered deliveries, 42 generation invocations, 44 exact composite
receipts, terminal completion after all activations, and no capacity failure.

## Boundary overflow measurements

The permanent boundary oracles are measure-first against this lane. Their
pinned shapes are deliberately distinct:

- A single producing invocation emitting 33 line deliveries never reaches
  driver admission. The substrate aborts the process while recording the
  33rd emission; measured stderr begins `thread … panic: ordinal effect
  delivery capacity overflow` and the measured macOS exit status was 134.
  That is the substrate emission invariant firing loudly, not truncation.
  The current regression-runner surface scores positive exit-zero runs and
  compile-time negatives only, so this runtime-panic half is pinned here as
  measured evidence rather than weakened into a false positive oracle.
- Two sibling invocations of one producer capability emitting 17 deliveries
  each stay inside the substrate's per-invocation width but cross the
  driver's closed-batch cumulative admission width at 34 rows. The pinned
  positive oracle evidence is exactly two invocations, then driver admission
  failure class 6 at node 1 with activation key -1. The first batch's 17
  unmatched rows are evaluator correlation class 4 evidence; the program does
  not complete and no third invocation occurs. That oracle's topology has no
  effect arm, so it remains a closed-batch control surface rather than the
  streaming path.
- `receipt_schedule_overflow_oracle.k` now pins the streaming live-instance
  boundary directly. Width 31 is the exact-fit control: two deliveries, 64
  total invocations/receipts including producer and terminal, no failure, and
  completion. Width 32 is the first overflowing shape: generation 0 completes
  as a valid prefix, the second admission requires 66 live instance rows, and
  evaluation refuses with class 5 at the producer row before any
  generation-1 handler dispatch. There is no completion, no driver failure,
  no partial crossing generation, and no silent evidence drop.

The pre-streaming receipt-schedule oracle fed the canonical two-node
consume/count arm 32 deliveries and expected the cumulative 66-row schedule
to fail before dispatch. That closed-batch cumulative premise is retired by
the ST03 streaming ruling in
`capabilities/effect-transport-red/streaming-transport-design.md`: admissions
are stream-cursor steps, completed generations retire, and invocation/receipt
counts are rolling evidence rather than a cumulative schedule. The intent of
that oracle — capacity overflow fails loud, never truncates — survives at the
live-instance boundary above.

The old scenario is not preserved as a closed-batch positive case because it
is unreachable there by construction: `aburo/driver:run` uses closed-batch
`driver-loop` only for programs with no effect arms, while the original
overflow scenario is effect-armed. Rewriting it as an effect-free program
would pin a different topology, not the original scenario.

## Running

From this directory, with the widened Koru substrate compiler first in
`PATH`:

```sh
koruc suite.k test
```

The oracle imports `../effect-fixtures/input_lines_21.kz`. That fixture is
target-native because initial effect production is a host/resource verb
surface in this slice; no pure-`.k` emission spelling is pinned here.
