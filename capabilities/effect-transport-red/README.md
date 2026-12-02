# Effect-transport red lane

Artifacts in this directory pin delivery admission/stream closure semantics
for membrane-mediated producer activation before choosing or implementing any
callback/stream or pull/step protocol. No transport is implemented here.

Measured tree: `/Users/larsde/src/aburo-effect-transport`, branch
`effect-transport`, base HEAD `fd7e385ca68fe10decb35d505301830b198ce232`
(main, activation-aware driver row selection). Compiler:
`/Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc` (koruc 0.1.7,
substrate HEAD `25d0e667c5d52e579a08195ecb4931e88336f005`), first in `PATH`.

Files:

- `effect-transport-design.md` — the design artifact: protocol-shape ruling
  (synchronous in-invocation emission with bounded closed-batch admission;
  pull/step ruled out with measured substrate evidence), property-by-property
  oracle definition, membrane/driver/evaluator ownership classification,
  implementation breakdown, integration readiness.
- `effect_transport_oracle.k` — red-first positive oracle: ordered integer
  deliveries then terminal outcome through real membrane transport, no
  closed-batch delivery inputs in the driver surface.
- `effect_transport_empty_oracle.k` — red-first zero-delivery done oracle.
- `suite.k` — programmable regression board.

## Measured red evidence 2026-12-02

Both oracles red at compile time with the identical first error:

```
error[KORU092]: nothing in 'run' accepts a [32]i64 — its unfilled parameters are
'deliverycount' (i64), 'deliverynodes' ([16]i64), 'deliveryeffects' ([16]i64),
'deliveryordinals' ([16]i64), 'deliverydenotations' ([16]i64), 'deliverytags' ([16]i64)
  --> effect_transport_oracle.k:102:1
  (and effect_transport_empty_oracle.k:76)
```

Classification: **missing implementation** — the driver surface still
requires the six explicit closed-batch delivery inputs; no transport-fed
surface, no membrane delivery channel, and no substrate delivery plane
exists. The design document carries the full substrate measurements,
including two facts measured this session that shape implementation:
pure-Koru `.k` files cannot host zig procs at all (PARSE003), and the
ordinal dispatch plane is a synchronous terminal-only fn-ptr with no
delivery channel and no suspension machinery.

## Lane scope

Additive-only lane: nothing outside this directory is modified. Baseline
lane evidence on main at `fd7e385` (measured in the activation-driver
lane): aoc-driver-red 5/5, execution-red 45/45, bridge-seam-red 4/4,
parse-api-red 19/19, root 1/1. Those boards are unaffected here because
this lane adds no edits to `src/` or existing capabilities; they were not
re-run in this worktree.
