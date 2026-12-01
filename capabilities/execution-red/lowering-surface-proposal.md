---
surface: src/lowering.k
status: implemented for vertical 003 and the narrow leading-arm oracle, 2026-12-01; overflow fields still proposed
vertical: 003 — produce(): p |> consume(value: p); leading-arm — fetch-user() / | found user |> inspect(value: user)
oracle: lowering_chain_oracle.k
---

# Proposed `src/lowering.k` surface — execution input for tracer vertical 003

This is the smallest honest lowering surface the oracle `lowering_chain_oracle.k`
was written against, now extended by the narrow leading-arm ownership rows
pinned in `lowering_arm_surface_oracle.k`. It remains structural execution
input only: no evaluator, bridge, outcome routing, or contract validation.
`nodeoverflow` and `argoverflow` remain the proposed schema growth measured
red by `lowering_overflow_oracle.k`.

## Signature

```text
pub tor lower { source: string, mode: i64 } -> <flat schedule record>
```

`source` crosses as immutable provenance reference only — spans in the record
are source-global byte offsets into it, exactly as in `aburo/parse_api`.
`mode` is the itemizer mode (0 partial/session, 1 complete-program).

## Input discipline — no reparsing, ever

Lowering consumes parse-seam evidence: the flat projection rows of
`aburo/parse_api`, including the typed argument-interior and arm-ownership rows
owned by the parse seam. It must never byte-scan source interiors to discover
structure and never invoke the grammar — either one is lowering becoming a
second parser, and both are refused as permanent architecture regardless of
whether output rows happen to match (`concepts/frag-program-representation-must-survive-seams.md`,
tracer 003 seam verdict). The oracle pins output shape only; it does not
implement lowering and does not widen the parse projection beyond the ruled
reference/field-access protocol. The one permitted source-byte read is the
resolution join key: spelling equality over exact parse-projected introduction
and reference spans, which discovers no structure (`concepts/frag-resolution-joins-on-span-spelling.md`).

What lowering must never know: whether any verb exists, capability contracts,
void/non-void result facts, values, bridge references, minted name spellings,
custody, session state. The record below contains no value, no bridge
reference, no minted name, and no dispatch field — their absence from the
schema IS the no-evaluator/no-bridge pin.

## Record shape (flat, parse_api style; -1 is the explicit absent sentinel)

```text
nodecount: i64
nodeitems: [64]i64              owning item row
nodearms: [64]i64               stable arm row owning this node; -1 outside an arm body
nodesteps: [64]i64              chain step order within the item
nodeverbstarts/ends: [64]i64    verb provenance spans
nodecallstarts/ends: [64]i64    call provenance spans
nodealiasstarts/ends: [64]i64   explicit alias introduction span; -1 absent
nodebindingkinds: [64]i64       0 = no explicit runtime binding
                                1 = explicit alias introduction
nodepipes: [64]i64              1 result crosses pipe to successor; 0 terminal
nodeedgefrom: [64]i64           producer schedule row feeding this node; -1 root
argcount: i64
argnodes: [64]i64               owning schedule row
arglabelstarts/ends: [64]i64    named-field label spans
argsepstarts/ends: [64]i64      separator+trivia spans (SPEC §15.0 citations)
argvaluekinds: [64]i64          1 = binding reference, 2 = literal, 3 = field access
argvaluestarts/ends: [64]i64    value-node spans (reference span for kind 1)
argresolveinvocations: [64]i64  schedule row of the introducing invocation; -1 unresolved
argresolvearms: [64]i64         stable arm row whose payload is the introduction; -1 for direct/no arm target
argresolvestarts/ends: [64]i64  introduction span cited by the resolution edge
refusalcount: i64               lowering-originated composition refusals
nodeoverflow: i64               invocation evidence rows clipped by fixed capacity
argoverflow: i64                typed argument evidence rows clipped by fixed capacity
```

`nodeoverflow` and `argoverflow` are representation-completeness evidence, not
user-level error semantics. They make fixed-table clipping machine-inspectable
at the execution-input seam rather than letting a clipped prefix masquerade as a
complete schedule. This proposal deliberately does not rule the row/refusal
disposition of an overflowed input: whether lowering empties the schedule,
preserves representable rows under a downstream typed gate, or gains a separate
lowering refusal class is unresolved user-visible semantics. The minimum is
explicit overflow counts; silently dropping the fact is refused.

Binding kind is structural fact, not contract knowledge: `1` means the source
explicitly introduces a runtime binding; `0` means it does not. Complete-program
mode has no automatic language-visible semantic minting. Bridge result memory
and opaque references still exist downstream for every referenceable result.
Whether an unbound non-void terminal result is admitted or refused is contract/
validation evidence owned downstream; lowering must not know it.

Resolution is the structural edge only: which introduction site the reference
joins. Value resolution, visibility, and custody are runtime/evaluation seams.

## Golden record for `produce(): p |> consume(value: p)`

Carried executable in `lowering_exact_shape_control.k`. Scalars and row 0/1:

```text
nodecount=2  refusalcount=0  argcount=1  nodeoverflow=0  argoverflow=0
row 0: item=0 arm=-1 step=0 verb=0..7 call=0..9 alias=11..12 bindingkind=1 pipes=1 edgefrom=-1
row 1: item=0 arm=-1 step=1 verb=16..23 call=16..33 alias=-1..-1 bindingkind=0 pipes=0 edgefrom=0
arg 0: node=1 label=24..29 sep=29..31 kind=1 value=31..32 resolveinvocation=0 resolvearm=-1 resolve=11..12
```

## Narrow leading-arm normalization

For `fetch-user()` followed by `| found user |> inspect(value: user)`, lowering
carries `nodearms[0]=-1`, `nodearms[1]=0`; normalizes the structural
continuation edge row0→row1 and producer pipe flag from parse scan-order plus
`invocationarms`; and resolves `user@44..48` by span-spelling equality to arm
payload introduction `user@21..25`, emitting `argresolveinvocations[0]=0` and
`argresolvearms[0]=0`. This is connectivity/ownership evidence only. It does
not implement outcome routing, evaluator/bridge semantics, shadowing, or
multi-arm scope rules.

## Refusal behavior pinned by the oracle

`produce() |> consume(value: p)` — the ruled illegal unbound chain — must
yield `refusalcount=1`, `nodecount=0`, `argcount=0`: hidden dataflow may not
execute, and the illegal composition yields no executable schedule for the
item. Whether the producer may still schedule as a bare item is spec-open and
deliberately not pinned by the oracle.
