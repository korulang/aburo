# AoC Day 1 native lane — L00 sample-scale transport

`sample_scale_transport_oracle.k` is the L00 oracle. A target-native `.kz`
host producer emits the checked-in public Dusty Shed sample's 21 integer
lines in order, then `done 900`. The membrane carries that
invocation-enclosed batch, the driver admits it, and the evaluator mints
generations 0 through 20 for the canonical two-invocation consume/count
effect arm before routing the terminal outcome.

This is a fixed-width sample-scale tracer under the lane-order Q9 ruling.
It proves transport for exactly the public 21-line sample shape; it is not a
paged-streaming, incremental-admission, cancellation, custody, file-input,
frequency-arithmetic, or unbounded-producer claim.

## Fixed widths

| surface | width before L00 | width after L00 | sample requirement | overflow behavior |
|---|---:|---:|---:|---|
| Koru invocation-local delivery collection | 16 | 32 | 21 | host panic at capacity |
| `std/runtime:invoke-ordinal` delivery projection | 16 | 32 | 21 | host panic over 32 |
| Aburo membrane/admission/evaluator delivery rows | 16 | 32 | 21 | driver admission class 6 over 32 |
| Driver invocation/receipt/failure evidence rows | 8 | 64 | 44 invocations/receipts | driver class 2 at receipt capacity |
| Evaluator activation/instance evidence rows | 64 | 64 | 44 instances | schedule-capacity failure evidence, no scan truncation |

The 64-row receipt width is deliberately one row per instance in the existing
64-row evaluator schedule: receipt width is no longer an artificial bottleneck
inside the ruled schedule. The 32-row delivery width is the next fixed width
covering the 21-line sample. Neither width is a claim that every combination
of widths forms a legal program; schedule and admission failures remain
explicit evidence.

## Red-first measurements

The first pinned oracle was compiled against the pre-widening consumer
surface and failed at compile time where the oracle required `[64]i64`
receipt evidence but `src/driver.k` still returned `[8]i64` rows. After the
consumer rows were widened, the first runtime measurement failed inside the
substrate with `ordinal effect delivery capacity overflow`: the registered
host collector still had a 16-row capacity even though the invoke-ordinal
projection had been widened. After both substrate constants moved to 32, the
driver completed but reported only 34 invocations — 16 generation pairs plus
producer/terminal — because the evaluator's conceptual activation×node pair
scan was itself clamped at pair index 63 even though the canonical sample
needs only 44 instance rows. Unclamping that scan control, while retaining
the 64-row row-store boundary and adding explicit schedule-capacity failure
evidence, exposed the real remaining behavior without widening instance
storage.

Final oracle evidence: `PASS L00-001`, `PASS L00-002`, and `PASS L00-003`
for 21 ordered deliveries, 42 generation invocations, 44 exact composite
receipts, terminal completion after all activations, and no capacity
failure.

## Boundary overflow measurements

The permanent boundary oracles were measure-first against this lane. Their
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
  driver's cumulative admission width at 34 rows. The pinned positive oracle
  evidence is exactly two invocations, then driver admission failure class 6
  at node 1 with activation key -1. The first batch's 17 unmatched rows are
  evaluator correlation class 4 evidence; the program does not complete and
  no third invocation occurs.
- The canonical consume/count topology fed 32 deliveries would require 66
  invocation/receipt rows if dispatched positively. The pinned evidence is
  evaluator schedule-capacity failure class 5 at producer node 0 after
  exactly the producer invocation/receipt: no handler dispatch, no driver
  failure, no completion, and no silent receipt drop. Driver receipt class 2
  remains seam defense, but is unreachable in this ruled topology unless
  evaluator schedule evidence is corrupt, because receipts are one row per
  instance under the same 64-row schedule width.

## Running

From this directory, with the widened Koru substrate compiler first in
`PATH`:

```sh
koruc suite.k test
```

The oracle imports `../effect-fixtures/input_lines_21.kz`. That fixture is
target-native because initial effect production is a host/resource verb
surface in this slice; no pure-`.k` emission spelling is pinned here.
