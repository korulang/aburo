---
surface: src/evaluator.k
status: vertical-003 plain-reference surface implemented exactly as proposed, 2026-12-02; field-access structural-composition extension implemented exactly as proposed, 2026-12-02; outcome-arm routing extension implemented exactly as proposed, 2026-12-02
vertical: 003 — produce(): p |> consume(value: p); field-access slice produce(): p |> consume(value: p.floor)
oracle: evaluator_chain_oracle.k; evaluator_field_access_oracle.k; evaluator_outcome_oracle.k
---

# Proposed `src/evaluator.k` surface — evaluation decision evidence for tracer vertical 003

This is the smallest honest evaluator surface the oracle `evaluator_chain_oracle.k`
is written against, now landed for the plain-reference vertical, plus the
field-access structural-composition extension pinned red by
`evaluator_field_access_oracle.k` and now implemented in `src/evaluator.k`.
It is not a user ruling.

## The critical seam question, answered structurally

**How can a pure-Koru evaluator dynamically dispatch bridge vocabulary without
hard-coding produce/consume or violating no-fallbacks?**

It cannot, and it must not — because dispatch is not the evaluator's job. The
canonical seam map (`capabilities/tracer-verticals/000-canonical-seam-map.md`
seam 6) assigns dispatch, capability contracts, direct/outcome truth, custody,
and external effects to the **bridge/world**. Evaluation owns schedule order,
vocabulary resolution, contract-shape checking, value flow, protocol
treatment, and item-local stopping — decisions, not effects.

The consequence for this surface:

- **Capability identity is a vocabulary row index, not a Koru tor and not a
  hard-coded spelling.** Vocabulary contract rows cross into evaluation as
  execution-context *data* (spellings as text plus field tables). Resolution
  is a spelling join of the verb span — already parse/lowering evidence —
  against those rows, the same join discipline as lowering's reference
  resolution (`concepts/frag-resolution-joins-on-span-spelling.md`).
- **There is no invocation mechanism anywhere in this surface.** The evaluator
  emits dispatch *envelope evidence* (which capability row, which field rows,
  which denotations, which schedule node) and consumes dispatch *receipt
  evidence* (which node answered, which denotation carried). Whoever performs
  the envelope is the bridge; the oracle measures only the decisions.
- Hard-coding `produce`/`consume` is therefore impossible by construction:
  there is no call site where they could be hard-coded. The pure-Koru
  dynamic-invocation problem (runtime registration → capability execution) is
  confined to the bridge membrane, where it is bridge-owned design work
  (Kopium-inherited registration direction) and explicitly out of scope here.

This is not a fallback or a test-double arrangement: the seam map itself
specifies that contracts, receipts, and execution context cross into
evaluation as data. The oracle supplies exactly the rows the seam says cross.

## Signature

```text
pub tor evaluate { source: string, mode: i64,
    captext: string, capcount: i64,
    capnamestarts: [8]i64, capnameends: [8]i64,
    capfieldbase: [8]i64, capfieldcounts: [8]i64,
    capfieldtext: string, fieldnamestarts: [8]i64, fieldnameends: [8]i64,
    receiptcount: i64, receiptnodes: [8]i64, receiptdenotations: [8]i64 }
  -> <flat evaluation record>
```

- `source` crosses as immutable provenance reference. The one source-byte read
  permitted is the resolution join key: comparing exact verb spans against
  capability spellings. That comparison discovers no structure — the verb
  spans are already lowering evidence — it is the resolution join itself.
- The evaluator composes `aburo/lowering:lower` internally for this slice, so
  execution input crosses as lowering's record inside the pipeline. Whether the
  final wiring is evaluator-composes-lowering or host-composes-`lower |> evaluate`
  is decision point D5 below; the decision evidence is identical either way.
- Vocabulary context: `captext` concatenates capability spellings; capability
  row `i` is named `captext[capnamestarts[i]..capnameends[i]]`, takes
  `capfieldcounts[i]` fields starting at global field row `capfieldbase[i]`;
  field row `f` is named `capfieldtext[fieldnamestarts[f]..fieldnameends[f]]`.
  This is contract *shape* evidence only — no types, no outcome branches, no
  custody metadata, none of which the vertical-003 tracer can pin.
- Receipts: `receiptnodes[r]` is the schedule node the receipt answers;
  `receiptdenotations[r]` is the opaque denotation token the dispatch
  delivered. Direct-result receipts only; outcome/effect protocol evidence is
  a later vertical.

## Denotation discipline — opaque passage, never inspection

Denotations are opaque `i64` tokens at this seam. The evaluator carries the
exact token a receipt delivered into the consuming envelope unchanged. The
plain-value/bridge-reference representation ruling (SPEC §10, seam-map open
ruling 3) is deliberately **not** pinned by this oracle: whatever that ruling
becomes, the evaluator's relation to denotations is opaque passage. Contract
*shape* checking in this slice is representation-free: field presence and
field identity only, never value types.

## Record shape (flat, parse_api/lowering style; -1 is the explicit absent sentinel)

```text
dispatchcount: i64
dispatchnodes: [64]i64        schedule node this envelope executes
dispatchcaps: [64]i64         resolved capability row; resolution never hard-codes
dargcount: i64
dargdispatch: [64]i64         owning dispatch row
dargfieldrows: [64]i64        contract field row the argument binds
dargdenotations: [64]i64      flattened direct-value-flow denotation token carried — never the alias name;
                              -1 on access rows because no selected field value exists at this seam
dargaccessbasedenotations: [64]i64   access rows only: opaque BASE denotation token resolved through
                                     the base reference; -1 on non-access rows
dargaccessfieldstarts/ends: [64]i64  access rows only: exact first-field provenance span;
                                     -1 on non-access rows
dargaccessfieldcounts: [64]i64       access depth; 0 is the explicit not-an-access boundary
bindcount: i64
bindnodes: [64]i64            introducing schedule node
bindnamestarts/ends: [64]i64  alias provenance spans, copied from lowering evidence
binddenotations: [64]i64      token bound to the alias — exactly what the receipt carried
failurecount: i64
failurenodes: [64]i64         schedule node where evaluation stopped the item
failureclasses: [64]i64       1 = unknown/unavailable verb
                              2 = unresolved binding reference
                              (3 = contract-field mismatch — reserved, not pinned here)
```

The schema IS the seam pin: no verb spellings, no values, no contract types,
no bridge references, no world facts. Binding rows copy alias *provenance*
from lowering evidence; what crosses in envelopes is denotation tokens, never
the surface name (`concepts/frag-binding-name-is-not-bridge-reference.md`).

Field-access extension, proposed and implemented: kind-3 argument rows do
not acquire a flattened denotation. Evaluation's honest ceiling is to resolve
the access BASE reference to its opaque token and carry structural composition
explicitly — base token, first-field provenance, depth — while leaving
`dargdenotations` absent (-1). That -1 is not a silent drop only because the
parallel access rows make the composition machine-visible. Depth counts greater
than 1 cross exactly with first-field evidence preserved; tail segments remain
unprojected parse-surface pressure, so the count is the consumer's honesty
gate. This extension implements no field selection, no value-model semantics,
no contract typing, and no bridge behavior.

## Golden record for `produce(): p |> consume(value: p)`

Context: capabilities `produce` (row 0, no fields) and `consume` (row 1, one
field `value` at field row 0); one receipt answering producer node 0 carrying
token 777. Carried executable in `evaluator_exact_shape_control.k`:

```text
dispatchcount=2  dispatchnodes=[0,1]  dispatchcaps=[0,1]
dargcount=1  dargdispatch=[1]  dargfieldrows=[0]  dargdenotations=[777]
bindcount=1  bindnodes=[0]  bindname=11..12  binddenotations=[777]
failurecount=0
```

## Golden structural record for `produce(): p |> consume(value: p.floor)`

Same context. Byte provenance: base reference `p`@31..32, first field
`floor`@33..38, depth 1. The flattened direct-value column stays absent; the
access composition is explicit instead:

```text
dispatchcount=2  dispatchnodes=[0,1]  dispatchcaps=[0,1]
dargcount=1  dargdispatch=[1]  dargfieldrows=[0]
dargdenotations=[-1]
dargaccessbasedenotations=[777]
dargaccessfieldstarts=[33]  dargaccessfieldends=[38]  dargaccessfieldcounts=[1]
bindcount=1  bindnodes=[0]  bindname=11..12  binddenotations=[777]
failurecount=0
```

For the plain-reference boundary `produce(): p |> consume(value: p)`, the same
argument row carries `dargdenotations=[777]` and access rows are explicitly
absent: base -1, field spans -1, count 0.

## Refusal/failure behavior pinned by the oracle

- Unknown verb (`produce(): p |> bogosity(value: p)`, same vocabulary):
  `dispatchcount=1` — the producer still dispatches; `failurecount=1`,
  `failurenodes=[1]`, `failureclasses=[1]`. Item-local stop, evaluation-
  originated, machine-inspectable. Exact public failure names/payloads remain
  SPEC-OPEN (§12); the oracle pins class integers and seam origin only.
- Unresolved reference (`produce(): p |> consume(value: q)`): the reference
  has no introducing invocation in lowering evidence and no denotation in this
  execution context, so the consumer never dispatches:
  `dispatchcount=1`, `failurenodes=[1]`, `failureclasses=[2]`. In complete-
  program mode the §4.4 contract-aware validation pass may refuse such programs
  before execution; evaluation must still fail honestly rather than dispatch,
  because validation presence is mode- and pipeline-dependent. Prior-turn/
  session visibility is runtime/session evidence outside this slice (D3).
- Unresolved access base (`produce(): p |> consume(value: q.floor)`) is the
  same evaluation-owned failure class 2: the base reference is the resolvable
  unit, and without its denotation there is no honest structural composition
  to carry. This is not field selection and not a contract/value verdict.

## Decision points named, not pinned

- **D1 — denotation representation.** Opaque `i64` token here. The real value
  model is SPEC-OPEN (§10). The oracle pins passage identity only; the pin
  survives any representation ruling that keeps evaluator non-inspection.
- **D2 — outcome/effect protocol evidence.** Direct results only. Branch
  firing, arm selection, unhandled-branch stopping, and yield-only effects
  require the effect-delivery vertical (AoC tracer sequence step 2) and are
  absent from this schema rather than invented.
- **D3 — prior-turn/session binding environment.** Not an input in this slice.
  Chain-local introduction-to-reference flow only; cross-item and prior-turn
  visibility are runtime/session evidence the seam map leaves open.
- **D4 — result disposition refinement.** Whether an unbound non-void terminal
  result (the consumer here) is admitted or refused is contract/validation
  knowledge (SPEC §3.1 OPEN, §4.4). The evaluator forwards structural
  disposition; the oracle pins nothing about terminal-result admission.
- **D5 — wiring.** Evaluator-composes-lowering in this proposal versus
  host-composes-`lower |> evaluate`. Decision evidence is invariant; the
  composition root is host architecture (SPEC C-079) and not pinned here.
- **D6 — envelope performance.** Whether production wiring has the evaluator
  call the membrane synchronously or return envelopes to a driving host is a
  host-composition question. The decision content pinned by the oracle is
  identical either way; nothing in the record shape depends on it.
- **D7 — resolution precedence.** Language constructs versus user-defined
  verbs versus ambient bridge vocabulary (seam-map open ruling 1). The tracer
  uses bridge-only verbs, so precedence never fires and is not pinned.
- **D8 — failure vocabulary.** Class integers are a proposal encoding. Public
  names, payloads, and rendering are SPEC-OPEN (§12).

## Measured upstream Koru constraint (oracle harness only)

Composite literals in tor-argument position are broken in the current Koru
emitter, measured this session (2026-12-02): an array literal in argument
position panics the emitter with `ArrayLiteralMissingType`; a record literal
in argument position emits zig that fails to compile; an anonymous record type
does not unify across module boundaries even when structurally identical. The
oracle therefore constructs array inputs in return position of helper tors and
passes bindings — canonical Koru, no surface consequence — but the emitter
limitation is upstream Koru gap evidence, reported for the toolchain, not
routed around semantically.


## Outcome-arm routing extension pressured red by `evaluator_outcome_oracle.k`

The C-009 two-arm vertical pressures the first outcome-protocol extension:

```text
fetch-user()
| found user |> inspect(value: user)
| missing hole |> report(value: hole)
```

The oracle does **not** pin outcome spelling joins, pattern matching, contract
typing/coverage validation, resource validation, receipt representation, value
model, bridge invocation, custody, or semantic minting. It pressures only the
smallest routing evidence that can be represented abstractly at the evaluator
seam:

```text
receiptoutcomes: [8]i64       parallel to receiptnodes/receiptdenotations;
                              abstract fired-outcome identity, -1 for direct rows
armoutcomes: [32]i64          structural contract/routing rows indexed by
                              lowering arm row; abstract outcome identity per arm

outcomecount: i64
outcomenodes: [64]i64         producer schedule node whose outcome receipt routed
outcomeidentities: [64]i64    abstract fired outcome identity
outcomearms: [64]i64          matched lowering arm row, -1 when unmatched
outcomedenotations: [64]i64   opaque payload denotation token, passage only
```

`armoutcomes` deliberately abstracts whoever joins outcome spellings/contracts
to lowered arm rows; that producer is contract-aware validation or another
execution-context projection outside this lane. The reversed-arm probe varies
the rows with source order so `outcome identity == arm ordinal` is measured as
wrong. Routing itself remains evaluator-owned decision evidence: exactly the
matching arm body dispatches, nonmatching sibling bodies neither dispatch nor
leak failures, payload references resolve to the selected receipt's opaque
denotation through lowering's existing producer+arm resolution edge, and a
failure in the selected arm remains item-local while a sibling item continues.

Measured red at pinning: compile-time evaluator API-design gap /
outcome-routing schema gap. `src/evaluator.k` rejects both new inputs with
`error[PARSE006]: unknown parameter 'receiptoutcomes'` and `unknown parameter
'armoutcomes'`; its output schema likewise has no outcome decision columns.
Lowering sufficiency and substrate expressibility are control-green in
`evaluator_outcome_lowering_control.k` and
`evaluator_outcome_shape_control.k`. Harness validation used a temporary
source-length/outcome-row-discriminating canned stub (not an implementation):
all seven oracle assertions PASS against golden records, and mutating the
found arm dispatch target row 1→2 turns exactly EVAL-OUT-001 RED.
