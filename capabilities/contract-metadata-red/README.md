# Contract-metadata red lane

Artifacts in this directory pin the orthogonal seam that should derive evaluator
`armoutcomes` and `armeffects` from registered scope/contract evidence instead
of hand-written parallel tables. No AoC puzzle logic, membrane transport,
text/value model, custody, or bridge-reference semantics is in scope.

Measured tree: `/Users/larsde/src/aburo-aoc-probe`, branch `aoc-probe`, base
HEAD `80021f6a63a623e5d3891b2fde9d721857b38030`. Compiler:
`/Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc` (koruc 0.1.7
family), first in `PATH`.

## Measured manifest shape 2026-12-02

The `.kz` host fixture `terminal_probe.kz` registers one direct tor and one
outcome-carrying tor. Its served direct/outcome manifest JSON has this shape
(eliding only unchanged scalar wrapper fields):

```json
{"events":[
  {"name":"direct","args":[{"name":"input","type":"i64","optional":false,"phantom":null}],
   "branches":[{"name":"ok","optional":false,"fields":[{"name":"__type_ref","type":"i64","optional":false}]}]},
  {"name":"measure","args":[{"name":"input","type":"i64","optional":false,"phantom":null}],
   "branches":[
     {"name":"small","optional":false,"fields":[]},
     {"name":"large","optional":false,"fields":[{"name":"__type_ref","type":"i64","optional":false}]}
   ]}
]}
```

The payloadless branch carries an empty field list; the load-bearing shape is
simpler: branch rows carry only `name`, `optional`, and `fields`. They do not carry terminal/effect kind, a capability-local
terminal outcome ordinal, resume shape, or a contract-owned effect identity.
In the substrate itself this is visible at:

- `koru_std/runtime.manifest-record.kz:53-58` — `ManifestBranch` has only
  `name`, `fields`, and `is_optional`.
- `koru_std/runtime.manifest.kz:61-78` — JSON emission writes only those
  fields.
- `koru_std/runtime.branchex.kz:51-77` — extraction iterates `ed.branches`
  and drops each Koru `Branch.kind`, flattening terminal `|` and effect `!`
  rows into one array.

Array position is therefore not evidence for terminal outcome ordinals. It is
coincidentally usable in a terminal-only contract, but the same flat array is
used for effect branches, so using position would invent ordinals exactly
where terminal and effect rows are mixed.

## Effectful registered-tor evidence

`effect_probe.kz` is a real host-probe emission fixture: `ticks` emits `tick`
zero or more times and terminates `done`. Importing it in
`effect_metadata_oracle.k` currently fails before execution. Both registry
dispatch planes emit a call shaped like:

```zig
__koru_Handler.handler(try __koru_buildInput(...))
```

while the generated effect-capable handler is:

```zig
pub fn handler(__koru_event_input: @This().Input, comptime __H: type) @This().Output
```

The backend errors twice with `expected 2 argument(s), found 1` at generated
`output_emitted.zig` call sites. The generated registry rows still show the
metadata hazard before failing: `tick` and `done` are adjacent flattened
`branches` entries with no kind discriminator.

So there are two precise substrate gaps, in order:

1. registered effectful tors do not compile through the ordinal registry
   because the registry planes do not supply the generated effect-handler
   type parameter;
2. even if that compile gap is fixed, scope manifests do not expose enough
   branch evidence to derive terminal outcome ordinals or effect identities
   without inventing a parallel interpretation.

## Red-first board 2026-12-02

`capabilities/contract-metadata-red`: **1/3 passed**, the expected red pin.

- `manifest_shape_control.k` green — the currently served flat branch shape
  is real and parseable, so the oracle red is not JSON plumbing failure.
- `terminal_metadata_oracle.k` semantically red with stdout
  `RED CMTERM-001 terminal outcome metadata absent`; schema-directed JSON
  parsing refuses the oracle's minimum evidence shape because branch rows have
  no kind/outcome-ordinal evidence.
- `effect_metadata_oracle.k` compile-time red with the two generated
  `expected 2 argument(s), found 1` registry dispatch errors described above.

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
membrane/emission planes use, and registered effectful tors must compile
through ordinal registration. Once that exists, the narrow Aburo slice can
derive integer-only fixed rows and loudly refuse unsupported contracts.
