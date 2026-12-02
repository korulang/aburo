# Contract-metadata red lane

Artifacts in this directory pin the orthogonal seam that should derive evaluator
`armoutcomes` and `armeffects` from registered scope/contract evidence instead
of hand-written parallel tables. No AoC puzzle logic, membrane transport,
text/value model, custody, or bridge-reference semantics is in scope.

Measured Aburo tree: `/Users/larsde/src/aburo-aoc-probe`, branch `aoc-probe`,
base HEAD `80021f6a63a623e5d3891b2fde9d721857b38030` (lane evidence commit
`b38c161` then this correction). Compiler evidence below is current-tree
`/Users/larsde/src/koru-membrane-substrate` branch `membrane-substrate` at
`11e2701498c7e68309df4d5cb3c0f66032aec7e7`, with
`/Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc` first in `PATH`.
The substrate advanced while this lane was being measured: initial red-before
evidence at `25d0e667c5d52e579a08195ecb4931e88336f005` additionally hit an
ordinal-registry effect-handler compile failure; `a4026b617` fixed that plane,
and current red is the sharper manifest-evidence absence below.

## Measured manifest shape 2026-12-02

The `.kz` host fixtures register direct, terminal-outcome, and host-effect
capabilities. Relevant slices of current served JSON, measured by executing the fixtures
rather than reading prose (empty scalar/array wrapper fields elided), are:

```json
{"events":[
  {"name":"direct","home":"terminal_probe","args":[{"name":"input","type":"i64","optional":false,"phantom":null}],
   "branches":[{"name":"ok","optional":false,"fields":[{"name":"__type_ref","type":"i64","optional":false}]}]},
  {"name":"measure","home":"terminal_probe","args":[{"name":"input","type":"i64","optional":false,"phantom":null}],
   "branches":[
     {"name":"small","optional":false,"fields":[]},
     {"name":"large","optional":false,"fields":[{"name":"__type_ref","type":"i64","optional":false}]}
   ]}
]}
```

and for the effectful host probe:

```json
{"events":[
  {"name":"ticks","home":"effect_probe","args":[{"name":"count","type":"i64","optional":false,"phantom":null}],
   "branches":[
     {"name":"tick","optional":false,"fields":[{"name":"__type_ref","type":"i64","optional":false}]},
     {"name":"done","optional":false,"fields":[{"name":"__type_ref","type":"i64","optional":false}]}
   ]}
]}
```

The load-bearing shape is exact: branch rows carry only `name`, `optional`,
and `fields`. They do not carry terminal/effect kind, a capability-local
terminal outcome ordinal, resume shape, or a contract-owned effect identity.
`tick` and `done` are indistinguishable flat rows even though one is an effect
and one is the terminal outcome.

In the substrate this is visible at:

- `koru_std/runtime.specs.kz:14-18` — the registry-facing `BranchSpec` has
  only `name`, `fields`, and `is_optional`.
- `koru_std/runtime.manifest-record.kz:53-58` — `ManifestBranch` has the same
  three fields and no kind/identity evidence.
- `koru_std/runtime.manifest.kz:61-78` — JSON emission writes only those
  fields.
- `koru_std/runtime.branchex.kz:53-79` — extraction can observe Koru
  `Branch.kind` and resume shape internally, but the registry/manifest records
  and serializer drop both.
- `koru_std/runtime.kz:272-282` — typed receipts do operationally carry a
  capability-local outcome ordinal.
- `koru_std/runtime.kz:327-363` — effect collectors do operationally mint
  dense contract-local effect ordinals for declared effect branches.

The last two facts make the gap precise rather than conceptual: the substrate
has both identity planes operationally, but does not expose the branch-kind
join needed to map either one onto manifest branch rows.

Array position is therefore not evidence for terminal outcome ordinals. It is
coincidentally usable in a terminal-only contract, but the same flat array is
used for effect branches, so using position would invent ordinals exactly
where terminal and effect rows are mixed.

## Registered effectful-tor evidence

`effect_probe.kz` is a real host-probe emission fixture: `ticks` emits `tick`
zero or more times and terminates `done`. At the first pin, substrate HEAD
`25d0e667c5d52e579a08195ecb4931e88336f005` did not compile registered
effectful tors through ordinal registration: both registry dispatch planes
called the generated effect-capable handler with only the input while its
signature also required the effect-handler type parameter. That red evidence
is preserved in commit `b38c161`.

Current substrate `a4026b617`/`11e270149` carries effect deliveries through
typed ordinal dispatch and this fixture now compiles and runs. The remaining
gap is narrower and precise: its runnable manifest still flattens `tick` and
`done` without kind or identity metadata.

## Red-first board

Initial board, measured before the substrate dispatch fix: **1/3 passed**.

- `manifest_shape_control.k` green — the currently served flat branch shape
  is real and parseable, so oracle red is not JSON plumbing failure.
- `terminal_metadata_oracle.k` semantically red with stdout
  `RED CMTERM-001 terminal outcome metadata absent`.
- `effect_metadata_oracle.k` compile-time red at the registry effect-handler
  boundary.

Current board after `a4026b617`/`11e270149`: still **1/3 passed**, with both
oracles semantic red rather than compile red:

- `terminal_metadata_oracle.k`: `RED CMTERM-001 terminal outcome metadata absent`.
- `effect_metadata_oracle.k`: `RED CMEFF-001 effect identity metadata absent`.

`kind`, `outcomeOrdinal`, and `effectIdentity` inside the oracle schemas are
probe-local names for missing facts, not proposed final public spellings.
The pin is the absence of the facts, not those identifiers.

## Integration consequence

No Aburo-side implementation was added. Implementing derivation from today's
manifest would require treating flat branch-array positions as outcome
ordinals and inventing effect identities, both explicitly outside the ruled
seam. Integration readiness is therefore blocked on Koru substrate contract
evidence: registered scope manifests must carry branch kind plus the same
capability-local terminal ordinal and contract-owned effect identity the
membrane/emission planes use. Once that exists, the narrow Aburo slice can
derive integer-only fixed rows and loudly refuse unsupported contracts.
