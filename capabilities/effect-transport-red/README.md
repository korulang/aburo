# Effect-transport lane

Artifacts in this directory pin and now exercise delivery admission/stream
closure semantics for membrane-mediated producer activation: synchronous
in-invocation emission with bounded closed-batch admission. Pull/step remains
ruled out for this vertical.

Measured implementation tree: `/Users/larsde/src/aburo-effect-transport`,
branch `effect-transport`, base HEAD
`80021f6 pin membrane effect-transport oracle and protocol design red-first`.
Compiler: `/Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc`,
substrate HEAD `11e270149 bump mounted ABI for effect delivery receipts`,
first in `PATH`.

Files:

- `effect-transport-design.md` — protocol-shape ruling, oracle definition,
  ownership classification, implementation addendum, integration readiness.
- `effect_transport_oracle.k` — positive oracle: two ordered integer
  deliveries emitted by the `.kz` host producer fixture, then terminal outcome
  through real membrane transport; no closed-batch delivery inputs in the
  driver surface.
- `effect_transport_empty_oracle.k` — zero-delivery done oracle.
- `../effect-fixtures/input_lines.kz` — host producer fixture emitting
  line(701), line(702), then done(900). Pure-`.k` emission spelling is not
  implemented or relied on.
- `suite.k` — programmable regression board.

## Red-before evidence 2026-12-02

Both oracles were red at compile time with the identical first error:

```
error[KORU092]: nothing in 'run' accepts a [32]i64 — its unfilled parameters are
'deliverycount' (i64), 'deliverynodes' ([16]i64), 'deliveryeffects' ([16]i64),
'deliveryordinals' ([16]i64), 'deliverydenotations' ([16]i64), 'deliverytags' ([16]i64)
  --> effect_transport_oracle.k:102:1
  (and effect_transport_empty_oracle.k:76)
```

Classification then: **missing implementation**. The landed vertical removes
those six execution-context inputs from `aburo/driver:run`; deliveries are
membrane transport output admitted by the driver.

## Identity ruling

The first slice rules that the substrate's capability-local dense effect
ordinal is the contract identity carried in hand-fed `armeffects` rows. The
single-effect vertical cannot discriminate a nontrivial abstract-identity
mapping; the future contract-validation lane owns that join. Only arbitrary
hand-fed identity `42` rows changed to capability-local `0`. Transport,
ordering, payload, correlation, and terminal assertions are unchanged.

## Lane scope and controls

The implementation touches `src/membrane.k`, `src/driver.k`, this lane, the
shared host fixture, and existing driver oracles whose explicit empty-batch
inputs had to migrate. The evaluator-level closed-batch control remains in
execution-red; the driver activation oracle now pressures activation semantics
through real transport.
