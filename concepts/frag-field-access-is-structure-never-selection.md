---
type: belief
id: frag-field-access-is-structure-never-selection
provenance: field-access execution-input measurement and oracle, 2026-12-02
ts: 2026-12-02
tags: [aburo, lowering, execution-input, field-access, evaluator, architecture]
---

Field access through a binding (`consume(value: p.floor)`, SPEC §10.1) is
structural composition evidence at the execution-input seam, and nothing
more. Measured against the landed lowering: the typed kind (3), the
whole-path provenance span, and the base reference resolution edge already
cross because the resolution join consumes the parse-projected base reference
span inside the access — the join never sees the path. What execution input
must additionally carry is exactly the access structure itself: first field
segment provenance and the access depth count. Selecting the field VALUE out
of the base denotation is never lowering's or the structural evaluator's
fact: it is value-model/bridge semantics, and no honest pin may invent it.

The depth count is the honesty gate, not decoration. Parse evidence projects
only the first field segment span plus the total count; per-segment spans
for depth-2+ tails are unprojected parse-surface pressure. An execution
input carrying count>1 tells its consumer that the carried per-segment
evidence is incomplete, so the consumer can refuse or defer rather than
silently evaluate a prefix. A count column that exists is what makes partial
evidence honest; without it partial and complete evidence are
indistinguishable.

The measured anti-pin is the silent pass-through. The evaluator dispatches a
field-access argument with denotation -1 and zero failures — evidence
indistinguishable from an unpinned non-reference value, dropping structure
lowering already carries (the resolved base) and the entire access. Honest
consumption without a value-model ruling has a precise ceiling: resolve the
base denotation and carry the access as opaque structural composition (base
token plus exact field spans plus depth). That ceiling is structural and
pinnable; anything above it is selection and waits on the SPEC §10
value-model ruling.

Evolved 2026-12-02 (schema landed): the pinned columns closed exactly as
classified. `argfieldstarts`/`argfieldends`/`argfieldcounts` now cross
lowering by carrying the parse-projected rows unchanged under the same
row-placement and overflow write-gating as the sibling argument columns —
no parse-surface change, no reprojection logic, and no oracle weakening was
needed, confirming that the gap was a pure schema absence rather than
behavior wrongness anywhere in the seam. The depth-count honesty gate is
now live execution input: depth-1 rows carry count 1 with exact first-field
provenance, depth-2 rows carry count 2 with the first segment only, and
plain references carry count 0 with absent (-1) field spans. What remains
open is unchanged in shape: the evaluator's structural-ceiling consumption
(base resolution plus opaque access composition) is now implementable but
unimplemented — the -1 silent pass-through is no longer schema-blocked, it
is simply unwritten evaluator behavior; per-segment depth-2+ tail projection
stays parse-surface pressure; selection stays SPEC-OPEN.

Evolved 2026-12-02 (evaluator ceiling pinned red): the evaluator-side oracle
now pins exactly the structural ceiling and nothing above it. The proposed
decision-record extension carries four parallel rows: access-base denotation
token, first-field start/end provenance, and depth count. Access rows keep
the flattened direct-value denotation absent (-1) because no selected value
exists at this seam; that absence is honest only because the composition rows
are explicit. Plain references keep flattened denotation flow and carry count
0 with absent access rows, so the recognition boundary is machine-visible.
An unresolved access base is evaluation failure class 2, the same base-
reference resolution failure as a plain reference. Measured before pinning,
the landed evaluator dispatched `consume(value: p.floor)` with
`dargdenotations[0] = -1` and zero failures while carrying no access rows —
the silent pass-through itself. The first oracle red is compile-time absence
of the extended output schema (`dargaccessbasedenotations`,
`dargaccessfieldstarts`, `dargaccessfieldends`, `dargaccessfieldcounts`),
classified as an evaluator API-design/structural-composition surface gap, not
a lowering or parse gap: the seam control measures the complete lowering
input green, and the substrate control proves the extended record shape
expressible in pure Koru. The oracle body was validated against a canned
source-shape-discriminating stub: all eight assertions PASS on golden records.
No field selection, value-model semantics, contract typing, bridge behavior,
or evaluator implementation was added.

Evolved 2026-12-02 (evaluator structural ceiling landed): the compile-time
surface gap closed exactly as classified. `src/evaluator.k` now emits the
four parallel decision rows — access-base denotation, first-field start/end,
and depth count — beside the unchanged flattened direct-value column. Kind-3
access arguments resolve their BASE reference through the same introduction-
row/binding-denotation join as plain references, carry lowering's first-field
spans and depth count unchanged, and keep flattened `dargdenotations` absent
(-1); plain references keep direct denotation flow with access base/spans
absent and count 0. An unresolved access base now enters the same class-2
evaluation failure path as an unresolved plain reference and stops its item
through the existing item-local mechanism. The unweakened oracle measures all
eight assertions green. Nothing about this close licenses selection: the
implementation carries opaque composition evidence only, with no denotation
inspection, field-value selection, contract typing, value-model semantics,
or bridge behavior. Depth-2+ tail segments remain unprojected parse-surface
pressure; the count remains the honesty gate.

Evolved 2026-12-01 (deep projection pinned red): the complete parse-evidence
schema for depth-2+ access is now pinned by
`parse-api-red/deep_field_access_rows.k`, without inventing value semantics.
The minimal flat projection is a normalized scan-ordered segment table:
`argumentfieldsegmentcount`, `argumentfieldsegmentarguments` (owner argument
row), `argumentfieldsegmentordinals` (zero-based ordinal within one access),
`argumentfieldsegmentstarts`/`argumentfieldsegmentends`, and
`argumentfieldsegmentoverflow`. Fixed per-depth columns would invent a depth
limit the grammar does not have; heterogeneous nested arrays are not the
measured parse-API substrate. Dot spans are not additional required columns
because access grammar admits no whitespace: each dot is exactly the byte
before its field segment and remains recoverable from immutable source plus
segment provenance. The existing first-field/count columns can remain as
compatibility/checksum evidence, but ordinal 0 is the authoritative first
segment. The first red is compile-time absence of these fields, classified
as a parse API-design/flat segment-projection schema gap; the strict grammar
already recognizes recursive tail segments, and the Koru substrate already
proves scalar plus fixed `[64]i64` parallel tables expressible.

Evolved 2026-12-02 (deep parse projection landed): the pinned parse-schema
gap closed without weakening the oracle. `src/parse_api.k` now carries the
logical `argumentfieldsegmentcount`/`argumentfieldsegmentoverflow` scalars and
the normalized `[64]i64` rows for owner argument, zero-based ordinal, and
source-global segment start/end. Rows are appended in argument scan order;
ordinal zero is the same first segment preserved in the compatibility columns,
recursive ordinals complete the access tail, plain references contribute zero
segments, and row 64+ is counted as overflow rather than silently clamped. The
implementation remains parse evidence only: acceptance still comes from the
strict grammatical line/tree, while segment spans are bounded re-slices inside
an already-accepted whitespace-free `argaccess` value span. No lowering or
evaluator carriage, selection, value semantics, contract typing, custody, or
bridge behavior was added. The unweakened boards measure parse-api-red 16/16,
execution-red 26/26, and root 1/1. Downstream normalized-segment carriage is
now separable pressure rather than schema-blocked pressure, but remains
unimplemented here.

Evolved 2026-12-02 (downstream carriage pinned red, not implemented): once
the parse input table existed, the formerly conditional downstream shape
became separable pressure and is now pinned by
`capabilities/execution-red/deep_field_access_lowering_oracle.k` and
`capabilities/execution-red/deep_field_access_evaluator_oracle.k`. Lowering
is pinned to carry `argfieldsegmentcount`, owner
`argfieldsegmentarguments`, `argfieldsegmentordinals`,
`argfieldsegmentstarts`/`ends`, and `argfieldsegmentoverflow`, with owners
rekeyed from parse argument rows to lowering argument rows when refusal
compaction drops earlier arguments. Evaluation is pinned to carry the same
structural evidence as `dargaccesssegment*` rows beside the opaque base
token, with owners rekeyed to dispatch-argument rows when failure/decision
compaction drops earlier arguments. Count remains logical completeness
evidence and overflow counts unrepresentable rows; clamping to a
complete-looking 64/0 is explicitly wrong. Measured first red is compile-time
schema absence in both surfaces: `argfieldsegmentcount` missing from
`lower_event.Output` and `dargaccesssegmentcount` missing from
`evaluate_event.Output`, classified respectively as lowering and evaluator
API-design/normalized segment-carriage schema gaps. Attribution controls are
green: parse input exists with discriminating owner rows and explicit 65/1
overflow evidence, and both scalar-plus-fixed-`[64]i64` substrate shapes
compile. Discriminating canned stubs validated both oracle harnesses. This
evolution adds no field selection, value semantics, contract typing, custody,
invocation, or bridge behavior; membrane consumption remains downstream of
decision evidence. The combination of segment overflow with owner-dropping
compaction is deliberately unpinned because the oracle inputs separate those
two capacity behaviors.

Evolved 2026-12-02 (downstream normalized carriage landed): the two pinned
schema gaps closed without weakening either oracle. Lowering now carries the
normalized segment table as execution input while compaction rekeys surviving
owners from parse argument rows to lowering argument rows; rows owned by
refused arguments do not cross. Evaluation carries the same structural table
as dispatch-decision evidence while failure/decision compaction rekeys
surviving owners to dispatch-argument rows. Ordinals and exact source-global
spans are preserved, logical count and overflow remain explicit completeness
evidence, and the flattened access denotation remains absent because no
selected field value exists at these seams. This close confirms the belief in
both directions: composition structure must cross far enough for downstream
decision evidence to refuse or defer honestly, and carrying that structure
still does not license selection. The deliberately unpinned overflow-plus-
compaction combination remains open pressure rather than hidden correctness;
all other value-model, contract, custody, invocation, bridge, and membrane
questions remain downstream.

The belief would be wrong if a contract-carrying vertical measures that
field selection is bridge-dispatch behavior rather than value-model
semantics, or if punctuation recoverability arguments fail for depth-1 dot
positions (currently structurally determined by the carried reference and
field spans, so dots are deliberately not execution input).
