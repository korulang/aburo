// Aburo evaluator — pure Koru dispatch-decision evidence over lowering
// execution input. The evaluator NEVER invokes a capability: dispatch,
// contracts, custody, and effects are bridge-owned
// (capabilities/tracer-verticals/000-canonical-seam-map.md seam 6), so there
// is no invocation mechanism anywhere in this module. Capability identity is
// a vocabulary row index resolved by spelling join of the exact verb span —
// already lowering evidence — against contract rows that cross in as
// execution-context data. There is no site here where a verb could be
// hard-coded; the absence of any invocation primitive is the no-fallbacks
// pin (concepts/frag-evaluator-resolves-never-invokes).
//
// Denotations are opaque i64 tokens at this seam: the exact token a receipt
// delivered is carried into the consuming envelope unchanged and
// uninspected. The value-model ruling (SPEC §10) is deliberately not pinned;
// whatever it becomes, the evaluator's relation to denotations is opaque
// passage. Receipts and vocabulary rows are execution-context data, not test
// doubles — the seam map says runtime/session and bridge supply them.
//
// Input discipline: every structural fact is reprojected from
// aburo/lowering rows. Source bytes are read only inside exact provenance
// spans that are already parse/lowering evidence: verb/label spans as
// resolution join keys and closed argint spans as literal values. No byte is
// read outside those spans; no structure is discovered here.
//
// Item-local stopping: a failed item stops scheduling; sibling items are
// unaffected. Failure classes: 1 unknown/unavailable verb, 2 unresolved
// binding reference (no introducing invocation in lowering evidence or no
// denotation in this execution context), 3 contract-field mismatch (reserved
// upstream; implemented here as the honest refusal, not pinned by the
// vertical-003 oracle).
//
// Kind-3 field-access arguments are structural composition only: the access
// BASE reference resolves to its introducing binding denotation by exactly
// the plain-reference path, parallel access rows carry that opaque base token
// plus lowering's first-field provenance and depth unchanged, and the
// flattened direct-value denotation stays -1 because no selected field value
// exists at this seam. An unresolved access base is the same class-2 failure
// as an unresolved plain reference. Plain references keep flattened
// denotation flow with access rows absent/count 0. No field selection,
// denotation inspection, contract typing, or bridge behavior occurs here.
//
// Documented projection limitation, inherited from lowering: the parse
// projection carries at most one typed argument row per invocation, so the
// argument join here is a moving cursor in scan order. Multi-argument
// pressure is parse-surface work, not silent correctness. Non-reference non-literal
// argument values carry denotation -1: their value-model representation is
// SPEC-OPEN (§10) and unpinned. Kind-2 argint literals evaluate to inline
// plain-int denotations and membrane tag 1. Prior-turn/session binding visibility is
// runtime/session evidence outside this slice; references without a
// chain-local introducing denotation fail honestly with class 2 rather than
// dispatching.
//
// Activation columns are explicit absence keys in the current static
// scheduler: dispatch, binding, and failure rows write generation -1 because
// every instance this evaluator can represent is activationless. This is key
// shape preparation only; no delivery input, activation minting, or repeated
// activation semantics exists here yet.
//
// mode is threaded into lowering unchanged; evaluation behavior here does
// not yet diverge by mode because the oracle pins only mode-0 evidence.

import aburo/lowering

tor cap8v { n: i64 } -> i64
cap8v = switch()
| [n < 0] -> 0
| [n > 7] -> 7
| default -> n

tor cap16 { n: i64 } -> i64
cap16 = switch()
| [n < 0] -> 0
| [n > 15] -> 15
| default -> n

tor cap64 { n: i64 } -> i64
cap64 = switch()
| [n < 0] -> 0
| [n > 63] -> 63
| default -> n

tor cap128 { n: i64 } -> i64
cap128 = switch()
| [n < 0] -> 0
| [n > 127] -> 127
| default -> n

tor at128 { t: [128]i64, i: i64 } -> i64
at128 -> t[@as(usize, @intCast(i))]

tor capc { n: i64 } -> i64
capc = switch()
| [n < 0] -> 0
| [n > 4095] -> 4095
| default -> n

tor at64 { t: [64]i64, i: i64 } -> i64
at64 -> t[@as(usize, @intCast(i))]

tor atc { t: [4096]i64, i: i64 } -> i64
atc -> t[@as(usize, @intCast(i))]

tor cape { n: i64 } -> i64
cape = switch()
| [n < 0] -> 0
| [n > 511] -> 511
| default -> n

tor ate { t: [512]i64, i: i64 } -> i64
ate -> t[@as(usize, @intCast(i))]

tor setcc { xs: [4096]i64, index: i64, value: i64 } -> [4096]i64
setcc = capture { xs, index, value }
    ! as a |> captured { xs[@as(usize, @intCast(a.index))]: a.value }
    | captured r -> r.xs

tor zeroc { } -> [4096]i64
zeroc -> [4096]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor at16 { t: [16]i64, i: i64 } -> i64
at16 -> t[@as(usize, @intCast(i))]

tor cap32d { n: i64 } -> i64
cap32d = switch()
| [n < 0] -> 0
| [n > 31] -> 31
| default -> n

tor at32d { t: [32]i64, i: i64 } -> i64
at32d -> t[@as(usize, @intCast(i))]

tor at32 { t: [32]i64, i: i64 } -> i64
at32 -> t[@as(usize, @intCast(i))]

tor at8 { t: [8]i64, i: i64 } -> i64
at8 -> t[@as(usize, @intCast(i))]

// Spelling equality of two exact evidence spans in DIFFERENT texts: the verb
// or label span lives in source, the capability or field spelling lives in
// the context text. Both spans are already parse/lowering or contract-shape
// evidence; the comparison is the resolution join key, never interior
// scanning.
tor cross-equal { a: string, b: string, astart: i64, aend: i64, bstart: i64, bend: i64 } -> i64
cross-equal = switch()
| [astart < 0 or bstart < 0] -> 0
| [aend - astart != bend - bstart] -> 0
| [astart >= aend] -> 1
| [a[@intCast(astart)] != b[@intCast(bstart)]] -> 0
| default |> cross-equal(a, b, astart: astart + 1, aend, bstart: bstart + 1, bend): r -> r

// Capability resolution: walk the vocabulary rows and join the exact verb
// spelling. Returns the capability row index or -1. No verb spelling appears
// in this module — resolution is the join and nothing else.
tor cap-resolve { source: string, captext: string, vstart: i64, vend: i64, c: i64, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64 } -> i64
cap-resolve = switch()
| [c >= capcount or c >= 8] -> -1
| default |> at8(t: capnamestarts, i: c): ns
    |> at8(t: capnameends, i: c): ne
    |> cross-equal(a: source, b: captext, astart: vstart, aend: vend, bstart: ns, bend: ne): eq
    |> if(eq == 1)
        | then -> c
        | else |> cap-resolve(source, captext, vstart, vend, c: c + 1, capcount, capnamestarts, capnameends): r -> r

// Contract-field resolution: join the argument label spelling against the
// resolved capability's field rows. Returns the global contract field row or
// -1. Shape evidence only — no types, no outcome branches, no custody.
tor field-resolve { source: string, capfieldtext: string, lstart: i64, lend: i64, base: i64, count: i64, f: i64, fieldnamestarts: [8]i64, fieldnameends: [8]i64 } -> i64
field-resolve = switch()
| [f >= count or base + f >= 8] -> -1
| default |> at8(t: fieldnamestarts, i: base + f): fs
    |> at8(t: fieldnameends, i: base + f): fe
    |> cross-equal(a: source, b: capfieldtext, astart: lstart, aend: lend, bstart: fs, bend: fe): eq
    |> if(eq == 1)
        | then -> base + f
        | else |> field-resolve(source, capfieldtext, lstart, lend, base, count, f: f + 1, fieldnamestarts, fieldnameends): r -> r

// Receipt join: the first receipt row answering this activation instance —
// the composite key (schedule node, activation generation) — carries the
// opaque denotation the dispatch delivered. -1 means no receipt answered in
// this execution context. There is no fallback to a static-node-only row:
// absence of the generation-keyed row is unresolved evidence.
tor receipt-for { node: i64, key: i64, r: i64, receiptcount: i64, receiptnodes: [64]i64, receiptactivations: [64]i64, receiptdenotations: [64]i64 } -> i64
receipt-for = switch()
| [r >= receiptcount or r >= 64] -> -1
| default |> at64(t: receiptnodes, i: r): rn
    |> at64(t: receiptactivations, i: r): ra
    |> at64(t: receiptdenotations, i: r): rd
    |> if(rn == node and ra == key)
        | then -> rd
        | else |> receipt-for(node, key, r: r + 1, receiptcount, receiptnodes, receiptactivations, receiptdenotations): x -> x

// Receipt outcome join parallel to receipt-for: the first receipt row
// answering this schedule node carries the abstract fired-outcome identity.
tor receipt-outcome-for { node: i64, key: i64, r: i64, receiptcount: i64, receiptnodes: [64]i64, receiptactivations: [64]i64, receiptoutcomes: [64]i64 } -> i64
receipt-outcome-for = switch()
| [r >= receiptcount or r >= 64] -> -1
| default |> at64(t: receiptnodes, i: r): rn
    |> at64(t: receiptactivations, i: r): ra
    |> at64(t: receiptoutcomes, i: r): ro
    |> if(rn == node and ra == key)
        | then -> ro
        | else |> receipt-outcome-for(node, key, r: r + 1, receiptcount, receiptnodes, receiptactivations, receiptoutcomes): x -> x

// Structural outcome routing join: armoutcomes is indexed by lowering arm
// row, so the fired identity is looked up by value and never equated with an
// arm ordinal. Duplicate identities and coverage algebra are outside this
// lane; the first structural row carrying the identity is the only join this
// oracle pressures.
tor arm-for-outcome { identity: i64, row: i64, armoutcomes: [32]i64 } -> i64
arm-for-outcome = switch()
| [identity < 0 or row >= 32] -> -1
| default |> at32(t: armoutcomes, i: row): oid
    |> if(oid == identity)
        | then -> row
        | else |> arm-for-outcome(identity, row: row + 1, armoutcomes): x -> x

tor outcome-fit { nodearm: i64, outcome: i64, dispfit: i64 } -> i64
outcome-fit = switch()
| [nodearm == -1 and outcome != -1 and dispfit == 1] -> 1
| default -> 0

// Binding lookup by introducing schedule node over the accumulator rows
// written so far. Because references resolve to preceding introductions only
// (lowering edge discipline), the row exists before any consumer reads it.
tor bind-for { node: i64, key: i64, b: i64, bindcount: i64, bindnodes: [64]i64, bindactivations: [64]i64, binddenotations: [64]i64 } -> i64
bind-for = switch()
| [b >= bindcount or b >= 64] -> -1
| default |> at64(t: bindnodes, i: b): bn
    |> at64(t: bindactivations, i: b): ba
    |> at64(t: binddenotations, i: b): bd
    |> if(bn == node and ba == key)
        | then -> bd
        | else |> bind-for(node, key, b: b + 1, bindcount, bindnodes, bindactivations, binddenotations): r -> r

// Argument rows are scan-ordered by owning schedule node. Ownership-aware
// carriage consumes every contiguous row owned by the current node; the scan
// cursor is only the starting edge of that owned run, never a one-row join.
tor inv-hit { inv: i64, ri: i64 } -> i64
inv-hit = switch()
| [inv == ri] -> 1
| default -> 0

tor pass64 { n: i64 } -> i64
pass64 -> n

// Runtime-typed fit arithmetic: if-expressions with two comptime-int
// branches cannot materialize inside runtime loop control flow, so every
// emission fit here is a tor-call row or arithmetic over runtime rows.
tor eq-fit { a: i64, b: i64 } -> i64
eq-fit = switch()
| [a == b] -> 1
| default -> 0

tor pos-fit { m: i64 } -> i64
pos-fit = switch()
| [m >= 0] -> 1
| default -> 0

tor static-inst-fit { narm: i64, nkind: i64 } -> i64
static-inst-fit = switch()
| [narm == -1] -> 1
| [nkind != 1] -> 1
| default -> 0

tor any-positive { n: i64 } -> i64
any-positive = switch()
| [n > 0] -> 1
| default -> 0

tor missing-field-row { fieldmissing: i64 } -> i64
missing-field-row = switch()
| [fieldmissing == 1] -> -1
| default -> 0

tor arg-hit-at { nodes: [64]i64, argcount: i64, index: i64, ri: i64 } -> i64
arg-hit-at = switch()
| [index < 0 or index >= argcount or index >= 64] -> 0
| default |> cap64(n: index): acur
    |> at64(t: nodes, i: acur): inv
    |> inv-hit(inv, ri): v -> v

// Per-row argument checking for one schedule node. The walk starts at the
// node's contiguous ownership run and stops at the first foreign owner. It is
// aggregation only: every reference/access base and every contract-field
// spelling join is checked independently, while the node-level failure class
// remains the existing class-2/class-3 evidence.
tor combine-arg-check { fieldrow: i64, unres: i64, restcount: i64, restunres: i64, restmissing: i64 } -> { count: i64, unres: i64, fieldmissing: i64 }
combine-arg-check = switch()
| [fieldrow == -1] -> { count: 1 + restcount, unres: unres + restunres - unres * restunres, fieldmissing: 1 }
| default -> { count: 1 + restcount, unres: unres + restunres - unres * restunres, fieldmissing: restmissing }

tor node-arg-check-row { source: string, capfieldtext: string, nodes: [64]i64, argcount: i64, index: i64, ri: i64, owner: i64, caprowclamp: i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, fieldnamestarts: [8]i64, fieldnameends: [8]i64, valkinds: [64]i64, resolveinvocations: [64]i64, resolvearms: [64]i64, labelstarts: [64]i64, labelends: [64]i64, bindcount: i64, bindnodes: [64]i64, bindactivations: [64]i64, binddenotations: [64]i64, receiptcount: i64, receiptnodes: [64]i64, receiptactivations: [64]i64, receiptdenotations: [64]i64, currentgen: i64, nodearms: [64]i64, armkinds: [32]i64, activationcount: i64, activationkeys: [64]i64, activationdenotations: [64]i64, valuestarts: [64]i64, valueends: [64]i64, exprcount: i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64, cells: [4096]i64, cellbases: [32]i64, seeded: [32]i64, storecounts: [32]i64, staterootcount: i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64 } -> { count: i64, unres: i64, fieldmissing: i64 }
node-arg-check-row = switch()
| [owner != ri] -> { count: 0, unres: 0, fieldmissing: 0 }
| default |> cap64(n: index): acur
    |> at64(t: valkinds, i: acur): valkind
    |> at64(t: resolveinvocations, i: acur): resinv
    |> at64(t: resolvearms, i: acur): resarm
    |> resolution-gen(resinv, currentgen, nodearms, armkinds): reskey
    |> payload-denot(resarm, armkinds, currentgen, activationcount, activationkeys, activationdenotations, resinv, receiptcount, receiptnodes, receiptactivations, receiptdenotations): payloaddenot
    |> bind-for(node: resinv, key: reskey, b: 0, bindcount, bindnodes, bindactivations, binddenotations): binddenot
    |> resolved-denot(resarm, payloaddenot, binddenot): introdenot
    |> at64(t: valuestarts, i: acur): valstart
    |> at64(t: valueends, i: acur): valend
    |> exprrow-span-walk(row: 0, start: valstart, end: valend, exprcount, exprleafkinds, exprleafstarts, exprleafends): statexprrow
    |> eval-expr(row: statexprrow, depth: 0, source, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs): statearg
    |> pass64(n: if(valkind == 1 and introdenot == -1) 1 else 0): refunres
    |> pass64(n: if(valkind == 3 and (statexprrow < 0 or statearg.fail != 0)) 1 else 0): stateunres
    |> pass64(n: refunres + stateunres - refunres * stateunres): unres
    |> at64(t: labelstarts, i: acur): labstart
    |> at64(t: labelends, i: acur): labend
    |> at8(t: capfieldbase, i: caprowclamp): fbase
    |> at8(t: capfieldcounts, i: caprowclamp): fcount
    |> field-resolve(source, capfieldtext, lstart: labstart, lend: labend, base: fbase, count: fcount, f: 0, fieldnamestarts, fieldnameends): fieldrow
    |> node-arg-check(source, capfieldtext, nodes, argcount, index: index + 1, ri, caprowclamp, capfieldbase, capfieldcounts, fieldnamestarts, fieldnameends, valkinds, resolveinvocations, resolvearms, labelstarts, labelends, bindcount, bindnodes, bindactivations, binddenotations, receiptcount, receiptnodes, receiptactivations, receiptdenotations, currentgen, nodearms, armkinds, activationcount, activationkeys, activationdenotations, valuestarts, valueends, exprcount, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts): rest |> combine-arg-check(fieldrow, unres, restcount: rest.count, restunres: rest.unres, restmissing: rest.fieldmissing): out -> out

// Per-row argument checking for one schedule node. The walk starts at the
// node's contiguous ownership run and stops at the first foreign owner.
tor node-arg-check { source: string, capfieldtext: string, nodes: [64]i64, argcount: i64, index: i64, ri: i64, caprowclamp: i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, fieldnamestarts: [8]i64, fieldnameends: [8]i64, valkinds: [64]i64, resolveinvocations: [64]i64, resolvearms: [64]i64, labelstarts: [64]i64, labelends: [64]i64, bindcount: i64, bindnodes: [64]i64, bindactivations: [64]i64, binddenotations: [64]i64, receiptcount: i64, receiptnodes: [64]i64, receiptactivations: [64]i64, receiptdenotations: [64]i64, currentgen: i64, nodearms: [64]i64, armkinds: [32]i64, activationcount: i64, activationkeys: [64]i64, activationdenotations: [64]i64, valuestarts: [64]i64, valueends: [64]i64, exprcount: i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64, cells: [4096]i64, cellbases: [32]i64, seeded: [32]i64, storecounts: [32]i64, staterootcount: i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64 } -> { count: i64, unres: i64, fieldmissing: i64 }
node-arg-check = switch()
| [index < 0 or index >= argcount or index >= 64] -> { count: 0, unres: 0, fieldmissing: 0 }
| default |> cap64(n: index): acur
    |> at64(t: nodes, i: acur): owner
    |> node-arg-check-row(source, capfieldtext, nodes, argcount, index, ri, owner, caprowclamp, capfieldbase, capfieldcounts, fieldnamestarts, fieldnameends, valkinds, resolveinvocations, resolvearms, labelstarts, labelends, bindcount, bindnodes, bindactivations, binddenotations, receiptcount, receiptnodes, receiptactivations, receiptdenotations, currentgen, nodearms, armkinds, activationcount, activationkeys, activationdenotations, valuestarts, valueends, exprcount, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts): r -> r

// Exact-span join from a dotted argument value to its projected state-read
// expression leaf. Capture reads stay kind 3 after resolution; indexed store
// reads are kind 4 and `.count` container metadata is reclassified to kind 5,
// so the join accepts all three leaf kinds. Equality of byte spans is the
// resolution edge; no spelling reinterpretation happens here.
tor exprrow-span-walk { row: i64, start: i64, end: i64, exprcount: i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64 } -> i64
exprrow-span-walk = switch()
| [row >= exprcount or row >= 512] -> -1
| default |> cape(n: row): rc
    |> ate(t: exprleafkinds, i: rc): lk
    |> ate(t: exprleafstarts, i: rc): ls
    |> ate(t: exprleafends, i: rc): le
    |> if((lk == 3 or lk == 4 or lk == 5) and ls == start and le == end)
        | then -> row
        | else |> exprrow-span-walk(row: row + 1, start, end, exprcount, exprleafkinds, exprleafstarts, exprleafends): r -> r

// Reference arguments carry the denotation of the binding they resolve to.
// Kind-2 plain-integer literals are the one closed inline value slice: their
// denotation is the exact digit-span value interpreted below. Other
// non-reference values still carry -1 because their representation is open.
tor value-denot { valkind: i64, binddenot: i64, literal: i64 } -> i64
value-denot = switch()
| [valkind == 1] -> binddenot
| [valkind == 2] -> literal
| default -> -1

// Membrane tag carriage for the narrow value plane. Only a source literal is
// known by evaluation itself to be plain-int; receipt-backed references stay
// untagged/unknown here because receipt kind evidence does not cross this
// evaluator signature yet. 0 is explicit absence of a known membrane tag.
tor membrane-kind { valkind: i64 } -> i64
membrane-kind = switch()
| [valkind == 2] -> 1
| default -> 0

// Interpret the exact already-projected argint span as a non-negative i64.
// This is literal evaluation, not structure discovery: both endpoints are
// lowering evidence and no byte outside them is read. Negative literals,
// arithmetic, separators, floats, text, and overflow refactoring are outside
// this lane.
tor digit-value-walk { source: string, end: i64, i: i64, acc: i64 } -> i64
digit-value-walk = switch()
| [i < 0 or i >= end] -> acc
| default |> digit-value-walk(source, end, i: i + 1, acc: acc * 10 + (@as(i64, source[@intCast(i)]) - 48)): r -> r

// Signed integer literal denotation. The expression lexer admits a leading
// minus as part of the literal leaf; the digit walker itself is unsigned, so
// the sign is applied exactly once here rather than being read as a digit.
tor signed-digit-value { source: string, end: i64, i: i64 } -> i64
signed-digit-value = switch()
| [i >= 0 and i < end and source[@intCast(i)] == 45] |> digit-value-walk(source, end, i: i + 1, acc: 0): v
    |> pass64(n: 0 - v): out -> out
| default |> digit-value-walk(source, end, i, acc: 0): v -> v

tor literal-int { source: string, valkind: i64, start: i64, end: i64 } -> i64
literal-int = switch()
| [valkind == 2 and start >= 0] |> signed-digit-value(source, end, i: start): v -> v
| default -> -1

tor unres-val { valkind: i64, binddenot: i64 } -> i64
unres-val = switch()
| [(valkind == 1 or valkind == 3) and binddenot == -1] -> 1
| default -> 0

// Arm-payload resolution edges carry producer invocation plus structural arm
// row. Their denotation is the opaque receipt payload token of that producer;
// explicit invocation aliases continue through bind rows. This is passage
// only: no payload spelling, value representation, or outcome pattern is
// interpreted here.
tor resolved-denot { resarm: i64, payloaddenot: i64, binddenot: i64 } -> i64
resolved-denot = switch()
| [resarm != -1] -> payloaddenot
| default -> binddenot

// Access rows are structural composition evidence only. Kind 3 resolves its
// BASE reference through exactly the same binding-denotation edge as a plain
// reference; the selected field value is never represented. Non-access rows
// carry explicit absence: base/field spans -1 and depth 0.
tor access-base-denot { valkind: i64, binddenot: i64 } -> i64
access-base-denot = switch()
| [valkind == 3] -> binddenot
| default -> -1

tor access-field-span { valkind: i64, span: i64 } -> i64
access-field-span = switch()
| [valkind == 3] -> span
| default -> -1

tor access-field-count { valkind: i64, count: i64 } -> i64
access-field-count = switch()
| [valkind == 3] -> count
| default -> 0

// Normalized deep-access segment carriage. Evaluation performs a second,
// independently meaningful compaction: lowering argument rows belong to the
// schedule, while dispatch-argument rows exist only for arguments on nodes
// that actually dispatch. Segment owners therefore cannot be copied from
// lowering. This helper joins rows by their exact lowering argument owner and
// rewrites only that owner to the compacted dispatch-argument row.
tor segment-output-fit { row: i64 } -> i64
segment-output-fit = switch()
| [row >= 0 and row < 64] -> 1
| default -> 0

tor copy-access-segments { owner: i64, sourceowner: i64, enabled: i64, sourcecount: i64, count: i64, overflow: i64, sourcearguments: [64]i64, sourceordinals: [64]i64, sourcestarts: [64]i64, sourceends: [64]i64, arguments: [64]i64, ordinals: [64]i64, starts: [64]i64, ends: [64]i64 } -> { count: i64, overflow: i64, arguments: [64]i64, ordinals: [64]i64, starts: [64]i64, ends: [64]i64 }
copy-access-segments = capture { count, overflow, arguments, ordinals, starts, ends }
    ! as a |> for(0..@as(usize, @intCast(sourcecount)))
        ! each ui |> cap64(n: a.count): row
            |> cap64(n: @as(i64, @intCast(ui))): sourcerow
            |> at64(t: sourcearguments, i: sourcerow): segmentowner
            |> segment-output-fit(row: a.count): outputfit
            |> at64(t: sourceordinals, i: sourcerow): ordinal
            |> at64(t: sourcestarts, i: sourcerow): start
            |> at64(t: sourceends, i: sourcerow): end
            |> captured {
                count: a.count + (if(segmentowner == sourceowner) enabled else 0),
                overflow: a.overflow + (if(segmentowner == sourceowner) enabled * (1 - outputfit) else 0),
                arguments[@as(usize, @intCast(row))]: a.arguments[@as(usize, @intCast(row))] * (1 - (if(segmentowner == sourceowner) enabled * outputfit else 0)) + owner * (if(segmentowner == sourceowner) enabled * outputfit else 0),
                ordinals[@as(usize, @intCast(row))]: a.ordinals[@as(usize, @intCast(row))] * (1 - (if(segmentowner == sourceowner) enabled * outputfit else 0)) + ordinal * (if(segmentowner == sourceowner) enabled * outputfit else 0),
                starts[@as(usize, @intCast(row))]: a.starts[@as(usize, @intCast(row))] * (1 - (if(segmentowner == sourceowner) enabled * outputfit else 0)) + start * (if(segmentowner == sourceowner) enabled * outputfit else 0),
                ends[@as(usize, @intCast(row))]: a.ends[@as(usize, @intCast(row))] * (1 - (if(segmentowner == sourceowner) enabled * outputfit else 0)) + end * (if(segmentowner == sourceowner) enabled * outputfit else 0)
            }
    | captured r -> { r.count, r.overflow, r.arguments, r.ordinals, r.starts, r.ends }


// ── Mutable-state and arithmetic slice (design:
// capabilities/execution-red/evaluator-state-arithmetic-design.md) ──
// Arithmetic joins the i64 denotation plane as inline plain-int values.
// Overflow is loud failure class 7, never wrapping: every operator is
// evaluated behind a comparison guard so no wrapping arithmetic ever
// executes (the backend is a safety-checked Debug build — a wrapped
// intermediate would panic, not evidence). Division is truncating host
// semantics; division by zero is its own class 8. Operator identities are
// lane-internal abstract integers: 1 add, 2 sub, 3 mul, 4 div, 5 rem,
// 6 shl, 7 shr, 8 bitand, 9 bitxor, 10 bitor.
// Remainder follows the dividend's sign (host @rem, the C-parity choice),
// so a == (a / b) * b + a % b holds for every nonzero b; a zero divisor
// is class 8 in either operator, never silent. Bitwise operators are i64
// two's-complement bit operations, not arithmetic overflow surfaces. Shifts
// admit amounts 0..63 only; every other amount is loud failure class 13
// before the host shift or narrowing cast executes. `>>` is logical right
// shift over the 64-bit representation (the u64 bitcast), not Zig signed
// arithmetic right shift; `<<` is bit movement, so bits shifted out are
// gone and shifting into the sign bit is representation, never class 7.
tor arith-add { a: i64, b: i64 } -> { value: i64, fail: i64 }
arith-add = switch()
| [b > 0 and a > 9223372036854775807 - b] -> { value: 0, fail: 7 }
| [b < 0 and a < -9223372036854775807 - 1 - b] -> { value: 0, fail: 7 }
| default -> { value: a + b, fail: 0 }

tor arith-sub { a: i64, b: i64 } -> { value: i64, fail: i64 }
arith-sub = switch()
| [b < 0 and a > 9223372036854775807 + b] -> { value: 0, fail: 7 }
| [b > 0 and a < -9223372036854775807 - 1 + b] -> { value: 0, fail: 7 }
| default -> { value: a - b, fail: 0 }

// MIN times anything but 1 overflows; MIN times 1 is MIN itself.
tor arith-mulmin { a: i64, b: i64 } -> { value: i64, fail: i64 }
arith-mulmin = switch()
| [a == 1 or b == 1] -> { value: -9223372036854775807 - 1, fail: 0 }
| default -> { value: 0, fail: 7 }

tor arith-mulgen { a: i64, b: i64 } -> { value: i64, fail: i64 }
arith-mulgen = switch()
| [a > 0 and b > 0 and a > @divTrunc(9223372036854775807, b)] -> { value: 0, fail: 7 }
| [a > 0 and b < 0 and b < @divTrunc(-9223372036854775807 - 1, a)] -> { value: 0, fail: 7 }
| [a < 0 and b > 0 and a < @divTrunc(-9223372036854775807 - 1, b)] -> { value: 0, fail: 7 }
| [a < 0 and b < 0 and a < @divTrunc(9223372036854775807, b)] -> { value: 0, fail: 7 }
| default -> { value: a * b, fail: 0 }

tor arith-mul { a: i64, b: i64 } -> { value: i64, fail: i64 }
arith-mul = if(a == 0 or b == 0)
    | then -> { value: 0, fail: 0 }
    | else |> if(a == -9223372036854775807 - 1 or b == -9223372036854775807 - 1)
        | then |> arith-mulmin(a, b): r -> r
        | else |> arith-mulgen(a, b): r -> r

tor arith-div { a: i64, b: i64 } -> { value: i64, fail: i64 }
arith-div = switch()
| [b == 0] -> { value: 0, fail: 8 }
| [a == -9223372036854775807 - 1 and b == -1] -> { value: 0, fail: 7 }
| default -> { value: @divTrunc(a, b), fail: 0 }

// Remainder with the dividend's sign, host @rem parity. MIN rem -1 is
// exactly 0 — no overflow exists in remainder by -1 — but the host
// operation would trap on that corner in a safety-checked build, so the
// corner is answered before the operator ever executes.
tor arith-rem { a: i64, b: i64 } -> { value: i64, fail: i64 }
arith-rem = switch()
| [b == 0] -> { value: 0, fail: 8 }
| [a == -9223372036854775807 - 1 and b == -1] -> { value: 0, fail: 0 }
| default -> { value: @rem(a, b), fail: 0 }

// Two's-complement bit composition. Zig measured on the host toolchain:
// 12 & 10 == 8, 12 ^ 10 == 6, 12 | 10 == 14; signed right shift is
// arithmetic, while the u64 bitcast right shift is logical. These operators
// cannot overflow because they do not promise integer arithmetic — they
// promise bit movement/composition over the representation.
tor arith-bitand { a: i64, b: i64 } -> { value: i64, fail: i64 }
arith-bitand -> { value: a & b, fail: 0 }

tor arith-bitxor { a: i64, b: i64 } -> { value: i64, fail: i64 }
arith-bitxor -> { value: a ^ b, fail: 0 }

tor arith-bitor { a: i64, b: i64 } -> { value: i64, fail: i64 }
arith-bitor -> { value: a | b, fail: 0 }

// Zig's runtime shift amount type for i64 is u6, so amounts 64 and above
// cannot even be represented for the host shift; negative amounts are no
// shift at all. Both are loud class 13 before @intCast executes. Normal
// Zig `<<` is bit movement (measured: 1 << 63 is MIN), not @shlExact.
tor arith-shl { a: i64, b: i64 } -> { value: i64, fail: i64 }
arith-shl = switch()
| [b < 0 or b >= 64] -> { value: 0, fail: 13 }
| default -> { value: a << @as(u6, @intCast(b)), fail: 0 }

// Logical right shift over the two's-complement representation. Zig signed
// `>>` is arithmetic (measured: -8 >> 1 is -4); MD5/circuit bit work needs
// the zero-filling representation shift, so shift the u64 bitcast and
// bitcast the result back to i64. This is Zig semantics honestly named,
// not a simulated width.
tor arith-shr { a: i64, b: i64 } -> { value: i64, fail: i64 }
arith-shr = switch()
| [b < 0 or b >= 64] -> { value: 0, fail: 13 }
| default -> { value: @as(i64, @bitCast(@as(u64, @bitCast(a)) >> @as(u6, @intCast(b)))), fail: 0 }

tor arith-op { op: i64, a: i64, b: i64 } -> { value: i64, fail: i64 }
arith-op = if(op == 1)
    | then |> arith-add(a, b): r -> r
    | else |> if(op == 2)
        | then |> arith-sub(a, b): r -> r
        | else |> if(op == 3)
            | then |> arith-mul(a, b): r -> r
            | else |> if(op == 4)
                | then |> arith-div(a, b): r -> r
                | else |> if(op == 5)
                    | then |> arith-rem(a, b): r -> r
                    | else |> if(op == 6)
                        | then |> arith-shl(a, b): r -> r
                        | else |> if(op == 7)
                            | then |> arith-shr(a, b): r -> r
                            | else |> if(op == 8)
                                | then |> arith-bitand(a, b): r -> r
                                | else |> if(op == 9)
                                    | then |> arith-bitxor(a, b): r -> r
                                    | else |> if(op == 10)
                                        | then |> arith-bitor(a, b): r -> r
                                        | else -> { value: 0, fail: 6 }

tor set32c { xs: [32]i64, index: i64, value: i64 } -> [32]i64
set32c = capture { xs, index, value }
    ! as a |> captured { xs[@as(usize, @intCast(a.index))]: a.value }
    | captured r -> r.xs

tor set8c { xs: [8]i64, index: i64, value: i64 } -> [8]i64
set8c = capture { xs, index, value }
    ! as a |> captured { xs[@as(usize, @intCast(a.index))]: a.value }
    | captured r -> r.xs

tor zero8x { } -> [8]i64
zero8x -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

// Flat cell-table bases per state root: capture roots occupy fieldcount
// slots, store roots capacity*fieldcount slots. Implementation mechanics of
// the design's cellvalues row — the ownership ruling is what is pinned.
tor cellbase-walk { r: i64, acc: i64, staterootcount: i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, bases: [32]i64 } -> [32]i64
cellbase-walk = switch()
| [r >= staterootcount or r >= 32] -> bases
| default |> cap32(n: r): rc
    |> at32(t: staterootkinds, i: rc): kind
    |> at32(t: storecapacities, i: rc): cap
    |> at32(t: staterootfieldcounts, i: rc): fc
    |> pass64(n: if(kind == 2) cap * fc else fc): slots
    |> set32c(xs: bases, index: r, value: acc): bases2
    |> cellbase-walk(r: r + 1, acc: acc + slots, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, bases: bases2): out -> out

// Recursive expression walker over the explicit expr rows. Produces the i64
// denotation or the first failure class, left operand first. Leaf kinds:
// 2 literal (exact span digit interpretation), 3 capture-field read,
// 4 store-index read, 5 store count. Anything else — including the kind-1
// binding-reference shape this slice does not carry — is operand-legibility
// failure class 6: arithmetic may only consume known plain-int evidence.
// Reads of unseeded roots are class 11, never zero/default synthesis.
tor eval-expr { row: i64, depth: i64, source: string, cells: [4096]i64, cellbases: [32]i64, seeded: [32]i64, storecounts: [32]i64, staterootcount: i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64 } -> { value: i64, fail: i64 }
eval-expr = cape(n: row): rc
    |> ate(t: exprleafkinds, i: rc): lk
    |> ate(t: expropers, i: rc): op
    |> ate(t: exprleafstarts, i: rc): lstart
    |> ate(t: exprleafends, i: rc): lend
    |> ate(t: exprleafroots, i: rc): lroot
    |> ate(t: exprleafslots, i: rc): lslot
    |> ate(t: exprleafindexexprs, i: rc): lidx
    |> ate(t: exprlefts, i: rc): leftrow
    |> ate(t: exprrights, i: rc): rightrow
    |> cap32(n: lroot): rootc
    |> at32(t: seeded, i: rootc): isseeded
    |> at32(t: cellbases, i: rootc): base
    |> at32(t: storecounts, i: rootc): livecount
    |> at32(t: staterootfieldcounts, i: rootc): rowfields
    |> if(row < 0 or row >= 512)
        | then -> { value: 0, fail: 6 }
        | else |> if(depth > 32)
            | then -> { value: 0, fail: 12 }
            | else |> if(lk == 2)
                | then |> signed-digit-value(source, end: lend, i: lstart): v
                    |> pass64(n: v): vv -> { value: vv, fail: 0 }
                | else |> if(lk == 3)
                    | then |> capc(n: base + lslot): slotc
                        |> atc(t: cells, i: slotc): cellv
                        |> if(lroot < 0 or lroot >= staterootcount or isseeded == 0)
                            | then -> { value: 0, fail: 11 }
                            | else -> { value: cellv, fail: 0 }
                    | else |> if(lk == 5)
                        | then |> pass64(n: if(lroot < 0 or lroot >= staterootcount or isseeded == 0) 1 else 0): badroot5
                                |> if(badroot5 == 1)
                                    | then -> { value: 0, fail: 11 }
                                    | else -> { value: livecount, fail: 0 }
                        | else |> if(lk == 4)
                            | then |> eval-expr(row: lidx, depth: depth + 1, source, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs): idxev
                                |> capc(n: base + idxev.value * rowfields + lslot): islotc
                                |> atc(t: cells, i: islotc): iv
                                |> if(idxev.fail != 0)
                                    | then -> { value: 0, idxev.fail }
                                    | else |> if(lroot < 0 or lroot >= staterootcount or isseeded == 0)
                                        | then -> { value: 0, fail: 11 }
                                        | else |> if(idxev.value < 0 or idxev.value >= livecount)
                                            | then -> { value: 0, fail: 10 }
                                            | else -> { value: iv, fail: 0 }
                            | else |> if(lk == 0 and op >= 1 and op <= 10)
                                | then |> eval-expr(row: leftrow, depth: depth + 1, source, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs): lev
                                    |> if(lev.fail != 0)
                                        | then -> { value: 0, lev.fail }
                                        | else |> eval-expr(row: rightrow, depth: depth + 1, source, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs): rev
                                            |> if(rev.fail != 0)
                                                | then -> { value: 0, rev.fail }
                                                | else |> arith-op(op, a: lev.value, b: rev.value): rr -> rr
                                | else -> { value: 0, fail: 6 }

// Exact equality of two source-global spans. Used only for binding-identity
// resolution; both spans are lowering evidence, never freshly discovered text.
tor span-span-equal { source: string, astart: i64, aend: i64, bstart: i64, bend: i64 } -> i64
span-span-equal = switch()
| [astart < 0 or bstart < 0 or aend - astart != bend - bstart] -> 0
| default |> span-span-walk(source, astart, bstart, i: 0, len: aend - astart): r -> r

tor span-span-walk { source: string, astart: i64, bstart: i64, i: i64, len: i64 } -> i64
span-span-walk = switch()
| [i >= len] -> 1
| [source[@intCast(astart + i)] != source[@intCast(bstart + i)]] -> 0
| default |> span-span-walk(source, astart, bstart, i: i + 1, len): r -> r

// Binding-aware expression evaluation for evaluator-owned control instances.
// It is the same expression semantics as eval-expr, plus exactly two lexical
// payload bindings supplied by the enclosing control expansion. Binding rows
// are not state roots and never mutate; leafkind 1 resolves only by exact
// source-span identity. Absence of a matching binding remains class 6.
tor eval-expr-bound { row: i64, depth: i64, source: string, cells: [4096]i64, cellbases: [32]i64, seeded: [32]i64, storecounts: [32]i64, staterootcount: i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64, bind1start: i64, bind1end: i64, bind1value: i64, bind2start: i64, bind2end: i64, bind2value: i64 } -> { value: i64, fail: i64 }
eval-expr-bound = cape(n: row): rc
    |> ate(t: exprleafkinds, i: rc): lk
    |> ate(t: expropers, i: rc): op
    |> ate(t: exprleafstarts, i: rc): lstart
    |> ate(t: exprleafends, i: rc): lend
    |> ate(t: exprleafroots, i: rc): lroot
    |> ate(t: exprleafslots, i: rc): lslot
    |> ate(t: exprleafindexexprs, i: rc): lidx
    |> ate(t: exprlefts, i: rc): leftrow
    |> ate(t: exprrights, i: rc): rightrow
    |> cap32(n: lroot): rootc
    |> at32(t: seeded, i: rootc): isseeded
    |> at32(t: cellbases, i: rootc): base
    |> at32(t: storecounts, i: rootc): livecount
    |> at32(t: staterootfieldcounts, i: rootc): rowfields
    |> span-span-equal(source, astart: lstart, aend: lend, bstart: bind1start, bend: bind1end): bind1hit
    |> span-span-equal(source, astart: lstart, aend: lend, bstart: bind2start, bend: bind2end): bind2hit
    |> if(row < 0 or row >= 512)
        | then -> { value: 0, fail: 6 }
        | else |> if(depth > 32)
            | then -> { value: 0, fail: 12 }
            | else |> if(lk == 2)
                | then |> signed-digit-value(source, end: lend, i: lstart): v
                    |> pass64(n: v): vv -> { value: vv, fail: 0 }
                | else |> if(lk == 1)
                    | then |> if(bind1hit == 1)
                        | then -> { value: bind1value, fail: 0 }
                        | else |> if(bind2hit == 1)
                            | then -> { value: bind2value, fail: 0 }
                            | else -> { value: 0, fail: 6 }
                    | else |> if(lk == 3)
                        | then |> capc(n: base + lslot): slotc
                            |> atc(t: cells, i: slotc): cellv
                            |> if(lroot < 0 or lroot >= staterootcount or isseeded == 0)
                                | then -> { value: 0, fail: 11 }
                                | else -> { value: cellv, fail: 0 }
                        | else |> if(lk == 5)
                            | then |> pass64(n: if(lroot < 0 or lroot >= staterootcount or isseeded == 0) 1 else 0): badroot5
                                |> if(badroot5 == 1)
                                    | then -> { value: 0, fail: 11 }
                                    | else -> { value: livecount, fail: 0 }
                            | else |> if(lk == 4)
                                | then |> eval-expr-bound(row: lidx, depth: depth + 1, source, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, bind1start, bind1end, bind1value, bind2start, bind2end, bind2value): idxev
                                    |> capc(n: base + idxev.value * rowfields + lslot): islotc
                                    |> atc(t: cells, i: islotc): iv
                                    |> if(idxev.fail != 0)
                                        | then -> { value: 0, idxev.fail }
                                        | else |> if(lroot < 0 or lroot >= staterootcount or isseeded == 0)
                                            | then -> { value: 0, fail: 11 }
                                            | else |> if(idxev.value < 0 or idxev.value >= livecount)
                                                | then -> { value: 0, fail: 10 }
                                                | else -> { value: iv, fail: 0 }
                                | else |> if(lk == 0 and op >= 1 and op <= 10)
                                    | then |> eval-expr-bound(row: leftrow, depth: depth + 1, source, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, bind1start, bind1end, bind1value, bind2start, bind2end, bind2value): lev
                                        |> if(lev.fail != 0)
                                            | then -> { value: 0, lev.fail }
                                            | else |> eval-expr-bound(row: rightrow, depth: depth + 1, source, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, bind1start, bind1end, bind1value, bind2start, bind2end, bind2value): rev
                                                |> if(rev.fail != 0)
                                                    | then -> { value: 0, rev.fail }
                                                    | else |> arith-op(op, a: lev.value, b: rev.value): rr -> rr
                                    | else -> { value: 0, fail: 6 }

// Count insertion writes targeting one root already staged in this block —
// insertion row targets are dense in written order inside the block.
tor count-prior-inserts { j: i64, position: i64, root: i64, stageroots: [8]i64, stageinserts: [8]i64, acc: i64 } -> i64
count-prior-inserts = switch()
| [j >= position or j >= 8] -> acc
| default |> cap8v(n: j): jc
    |> at8(t: stageroots, i: jc): sr
    |> at8(t: stageinserts, i: jc): si
    |> pass64(n: if(sr == root and si == 1) 1 else 0): insm
    |> count-prior-inserts(j: j + 1, position, root, stageroots, stageinserts, acc: acc + insm): r -> r

// Outcome route readiness. producerarmplus stores matched arm row + 1 on the
// producer schedule row, so zero is explicit no-route evidence and arm row 0
// remains representable. An arm-chain head reads that producer evidence; an
// in-arm continuation inherits readiness from its preceding arm-body node.
tor edge-arm-at { rows: [64]i64, edge: i64 } -> i64
edge-arm-at = switch()
| [edge < 0] -> -2
| default |> cap64(n: edge): ec
    |> at64(t: rows, i: ec): v -> v

tor edge-selected-at { rows: [64]i64, edge: i64 } -> i64
edge-selected-at = switch()
| [edge < 0] -> 0
| default |> cap64(n: edge): ec
    |> at64(t: rows, i: ec): v -> v

tor route-arm { nodearm: i64, armkind: i64, edgefrom: i64, edgearm: i64, edgeselected: i64, producerarmplus: i64 } -> i64
route-arm = switch()
| [nodearm == -1] -> 1
| [armkind == 1] -> 1
| [edgefrom < 0] -> 0
| [edgearm == -1 and producerarmplus == nodearm + 1] -> 1
| [edgearm == nodearm and edgeselected == 1] -> 1
| default -> 0

// Failure precedence: an unknown verb cannot even shape-check its fields, so
// class 1 precedes reference and field failures. A node whose item already
// stopped emits nothing. routefit is part of both gates: a nonmatching arm
// body neither dispatches nor exposes even a latent failure.
tor fail-class { caprow: i64, hasarg: i64, unres: i64, fieldrow: i64 } -> i64
fail-class = switch()
| [caprow == -1] -> 1
| [hasarg == 1 and unres == 1] -> 2
| [hasarg == 1 and fieldrow == -1] -> 3
| default -> 0

tor fail-eff { failclass: i64, itemfailed: i64, routefit: i64 } -> i64
fail-eff = switch()
| [failclass != 0 and itemfailed == 0 and routefit == 1] -> 1
| default -> 0

tor disp-fit { failclass: i64, itemfailed: i64, routefit: i64 } -> i64
disp-fit = switch()
| [failclass == 0 and itemfailed == 0 and routefit == 1] -> 1
| default -> 0

tor bind-fit { dispfit: i64, bkind: i64, rdenot: i64 } -> i64
bind-fit = switch()
| [dispfit == 1 and bkind == 1 and rdenot != -1] -> 1
| default -> 0

tor darg-fit { dispfit: i64, hasarg: i64 } -> i64
darg-fit = switch()
| [dispfit == 1 and hasarg == 1] -> 1
| default -> 0


tor cap32 { n: i64 } -> i64
cap32 = switch()
| [n < 0] -> 0
| [n > 31] -> 31
| default -> n

// Scan bound for instance rows: rows beyond the fixed 64-row table are
// never written, so the scan never reads them. The count itself stays
// truthful fixed-width evidence, matching the existing row discipline.
tor scanbound64 { n: i64 } -> i64
scanbound64 = switch()
| [n < 0] -> 0
| [n > 64] -> 64
| default -> n

// Fixed-width schedule capacity evidence. Count scalars remain truthful;
// row writes are disabled once the 64-row instance table is full, and the
// overflow is surfaced as a failure rather than clamped into successful
// dispatch evidence.
tor within64 { n: i64 } -> i64
within64 = switch()
| [n >= 0 and n < 64] -> 1
| default -> 0

tor over64 { n: i64 } -> i64
over64 = switch()
| [n > 64] -> 1
| default -> 0

tor over32 { n: i64 } -> i64
over32 = switch()
| [n < 0 or n > 32] -> 1
| default -> 0

tor either-fail { a: i64, b: i64 } -> i64
either-fail = switch()
| [a == 1 or b == 1] -> 1
| default -> 0

tor zero64 { } -> [64]i64
zero64 -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

// Activation-generation absence rows: pre-seeded failure rows (delivery
// correlation mismatch, unsupported topology) are keyed -1 because no
// activation was legitimately minted for them.

tor zero32x { } -> [32]i64
zero32x -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor neg64 { } -> [64]i64
neg64 -> [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor set64c { xs: [64]i64, index: i64, value: i64 } -> [64]i64
set64c = capture { xs, index, value }
    ! as a |> captured { xs[@as(usize, @intCast(a.index))]: a.value }
    | captured r -> r.xs

// Arm kind lookup with explicit absence for armless rows. Lowering owns arm
// kinds: 1 is an effect arm, 0 a terminal outcome arm.
tor armkind-at { rows: [32]i64, arm: i64 } -> i64
armkind-at = switch()
| [arm < 0] -> -1
| default |> cap32(n: arm): ac
    |> at32(t: rows, i: ac): v -> v

// Arm-head test: the first body node of an arm is the arm-owned node whose
// continuation edge leaves the arm — it points at the armless producer node.
tor arm-head-hit { na: i64, arm: i64, ef: i64, nodearms: [64]i64 } -> i64
arm-head-hit = switch()
| [na != arm] -> 0
| [ef < 0] -> 1
| default |> cap64(n: ef): efc
    |> at64(t: nodearms, i: efc): efa
    |> if(efa != arm)
        | then -> 1
        | else -> 0

tor arm-head-node { arm: i64, n: i64, nodecount: i64, nodearms: [64]i64, nodeedgefrom: [64]i64 } -> i64
arm-head-node = switch()
| [arm < 0 or n >= nodecount or n >= 64] -> -1
| default |> cap64(n): nc
    |> at64(t: nodearms, i: nc): na
    |> at64(t: nodeedgefrom, i: nc): ef
    |> arm-head-hit(na, arm, ef, nodearms): hit
    |> if(hit == 1)
        | then -> n
        | else |> arm-head-node(arm, n: n + 1, nodecount, nodearms, nodeedgefrom): r -> r

// Producer static node of one lowering arm row, derived from lowering rows
// only: the arm head's continuation edge target. Never reparsed from source.
tor arm-producer { arm: i64, nodecount: i64, nodearms: [64]i64, nodeedgefrom: [64]i64 } -> i64
arm-producer = arm-head-node(arm, n: 0, nodecount, nodearms, nodeedgefrom): h
    |> if(h >= 0)
        | then |> cap64(n: h): hc
            |> at64(t: nodeedgefrom, i: hc): p -> p
        | else -> -1

// Composite delivery match: one lowering arm row matches a delivery only on
// the pair (producer static node, abstract effect identity). Effect identity
// alone is never sufficient.
tor arm-match-at { node: i64, eff: i64, m: i64, armcount: i64, armeffects: [32]i64, nodecount: i64, nodearms: [64]i64, nodeedgefrom: [64]i64, armitems: [32]i64, nodeitems: [64]i64 } -> i64
arm-match-at = switch()
| [eff < 0 or m >= armcount or m >= 32] -> -1
| default |> cap32(n: m): mc
    |> at32(t: armeffects, i: mc): ae
    |> arm-producer-full(arm: m, nodecount, nodearms, nodeedgefrom, armitems, nodeitems): prod
    |> if(ae == eff and prod == node)
        | then -> m
        | else |> arm-match-at(node, eff, m: m + 1, armcount, armeffects, nodecount, nodearms, nodeedgefrom, armitems, nodeitems): r -> r

// Activation payload join: the activation row carrying this generation key
// holds the exact opaque delivery payload denotation for that activation.
tor activation-denotation-for { key: i64, i: i64, activationcount: i64, activationkeys: [64]i64, activationdenotations: [64]i64 } -> i64
activation-denotation-for = switch()
| [key < 0 or i >= activationcount or i >= 64] -> -1
| default |> cap64(n: i): ic
    |> at64(t: activationkeys, i: ic): ak
    |> at64(t: activationdenotations, i: ic): ad
    |> if(ak == key)
        | then -> ad
        | else |> activation-denotation-for(key, i: i + 1, activationcount, activationkeys, activationdenotations): r -> r

// Generation key of one resolution edge: an introducing invocation inside an
// effect arm resolves only against the consuming instance's own generation;
// every other introduction is activationless static evidence keyed -1.
tor resolution-gen { resinv: i64, currentgen: i64, nodearms: [64]i64, armkinds: [32]i64 } -> i64
resolution-gen = switch()
| [resinv < 0] -> -1
| default |> cap64(n: resinv): rc
    |> at64(t: nodearms, i: rc): rarm
    |> armkind-at(rows: armkinds, arm: rarm): rkind
    |> if(rkind == 1)
        | then -> currentgen
        | else -> -1

// Arm-payload resolution split by arm kind: inside an effect arm the payload
// is the current activation's delivery payload; inside a terminal outcome
// arm it is the producer terminal receipt keyed activationless.
tor payload-denot { resarm: i64, armkinds: [32]i64, currentgen: i64, activationcount: i64, activationkeys: [64]i64, activationdenotations: [64]i64, resinv: i64, receiptcount: i64, receiptnodes: [64]i64, receiptactivations: [64]i64, receiptdenotations: [64]i64 } -> i64
payload-denot = armkind-at(rows: armkinds, arm: resarm): rk
    |> if(rk == 1)
        | then |> activation-denotation-for(key: currentgen, i: 0, activationcount, activationkeys, activationdenotations): p -> p
        | else |> receipt-for(node: resinv, key: -1, r: 0, receiptcount, receiptnodes, receiptactivations, receiptdenotations): p -> p

// Instance row lookup: the pair (static node, generation) is unique in the
// instance schedule, so the first hit is the only instance.
tor instance-row-for { node: i64, gen: i64, i: i64, instancecount: i64, instancenodes: [64]i64, instanceactivations: [64]i64 } -> i64
instance-row-for = switch()
| [node < 0 or i >= instancecount or i >= 64] -> -1
| default |> cap64(n: i): ic
    |> at64(t: instancenodes, i: ic): inn
    |> at64(t: instanceactivations, i: ic): ia
    |> if(inn == node and ia == gen)
        | then -> i
        | else |> instance-row-for(node, gen, i: i + 1, instancecount, instancenodes, instanceactivations): r -> r

// Continuation edges inside one arm share the instance generation; every
// edge leaving the arm targets activationless static work keyed -1.
tor edge-gen-for { edgearm: i64, nodearm: i64, gen: i64 } -> i64
edge-gen-for = switch()
| [nodearm != -1 and edgearm == nodearm] -> gen
| default -> -1

// Lowering argument rows are scan-ordered by owning static node in
// contiguous runs. The instance scan re-reads the same static rows once per
// activation generation, so the owned-run starting edge is derived per
// instance rather than consumed by a moving cursor.
tor arg-base-for { ri: i64, i: i64, argcount: i64, argnodes: [64]i64 } -> i64
arg-base-for = switch()
| [i >= argcount or i >= 64] -> 0
| default |> cap64(n: i): ic
    |> at64(t: argnodes, i: ic): owner
    |> if(owner == ri)
        | then -> i
        | else |> arg-base-for(ri, i: i + 1, argcount, argnodes): r -> r

// Delivery matching and generation minting. Deliveries are scanned in input
// row order — transport order — never reordered by producer ordinal. Each
// matched delivery mints the next dense evaluator-local generation key and
// emits one activation row preserving producer node, effect identity,
// ordinal, payload denotation, and tag unchanged. An unmatched delivery does
// not disappear: it emits activation-correlation failure evidence (class 4,
// lane-internal integer encoding, not final SPEC vocabulary) keyed -1
// because no activation was legitimately minted. Correlation failures are
// input/protocol mismatch evidence only; they do not poison any item.
tor match-deliveries { deliverycount: i64, deliverynodes: [32]i64, deliveryeffects: [32]i64, deliveryordinals: [32]i64, deliverydenotations: [32]i64, deliverytags: [32]i64, armeffects: [32]i64, armcount: i64, nodecount: i64, nodearms: [64]i64, nodeedgefrom: [64]i64, armitems: [32]i64, nodeitems: [64]i64, keybase: i64, startcount: i64, startnodes: [64]i64, starteffects: [64]i64, startordinals: [64]i64, startkeys: [64]i64, startarms: [64]i64, startdenotations: [64]i64, starttags: [64]i64 } -> { activationcount: i64, activationnodes: [64]i64, activationeffects: [64]i64, activationordinals: [64]i64, activationkeys: [64]i64, activationarms: [64]i64, activationdenotations: [64]i64, activationtags: [64]i64, correlcount: i64, correlnodes: [64]i64, correlclasses: [64]i64, firstarm: i64, multiarm: i64 }
match-deliveries = zero64(): z0
    |> capture { activationcount: startcount, activationnodes: startnodes, activationeffects: starteffects, activationordinals: startordinals, activationkeys: startkeys, activationarms: startarms, activationdenotations: startdenotations, activationtags: starttags, correlcount: 0[i64], correlnodes: z0, correlclasses: z0, firstarm: -1[i64], multiarm: 0[i64] }
    ! as a |> for(0..@as(usize, @intCast(deliverycount)))
        ! each du |> cap32d(n: @as(i64, @intCast(du))): drow
            |> at32d(t: deliverynodes, i: drow): dnode
            |> at32d(t: deliveryeffects, i: drow): deff
            |> at32d(t: deliveryordinals, i: drow): dord
            |> at32d(t: deliverydenotations, i: drow): dden
            |> at32d(t: deliverytags, i: drow): dtag
            |> arm-match-at(node: dnode, eff: deff, m: 0, armcount, armeffects, nodecount, nodearms, nodeedgefrom, armitems, nodeitems): matcharm
            |> pos-fit(m: matcharm): matchfit
            |> cap64(n: a.activationcount): arow
            |> cap64(n: a.correlcount): crow
            |> captured {
                activationcount: a.activationcount + matchfit,
                activationnodes[@as(usize, @intCast(arow))]: a.activationnodes[@as(usize, @intCast(arow))] * (1 - matchfit) + dnode * matchfit,
                activationeffects[@as(usize, @intCast(arow))]: a.activationeffects[@as(usize, @intCast(arow))] * (1 - matchfit) + deff * matchfit,
                activationordinals[@as(usize, @intCast(arow))]: a.activationordinals[@as(usize, @intCast(arow))] * (1 - matchfit) + dord * matchfit,
                activationkeys[@as(usize, @intCast(arow))]: a.activationkeys[@as(usize, @intCast(arow))] * (1 - matchfit) + (keybase + a.activationcount - startcount) * matchfit,
                activationarms[@as(usize, @intCast(arow))]: a.activationarms[@as(usize, @intCast(arow))] * (1 - matchfit) + matcharm * matchfit,
                activationdenotations[@as(usize, @intCast(arow))]: a.activationdenotations[@as(usize, @intCast(arow))] * (1 - matchfit) + dden * matchfit,
                activationtags[@as(usize, @intCast(arow))]: a.activationtags[@as(usize, @intCast(arow))] * (1 - matchfit) + dtag * matchfit,
                correlcount: a.correlcount + (1 - matchfit),
                correlnodes[@as(usize, @intCast(crow))]: a.correlnodes[@as(usize, @intCast(crow))] * matchfit + dnode * (1 - matchfit),
                correlclasses[@as(usize, @intCast(crow))]: a.correlclasses[@as(usize, @intCast(crow))] * matchfit + 4 * (1 - matchfit),
                firstarm: if(a.firstarm == -1 and matcharm >= 0) matcharm else a.firstarm,
                multiarm: if(matcharm >= 0 and a.firstarm != -1 and matcharm != a.firstarm) 1 else a.multiarm
            }
    | captured r -> { r.activationcount, r.activationnodes, r.activationeffects, r.activationordinals, r.activationkeys, r.activationarms, r.activationdenotations, r.activationtags, r.correlcount, r.correlnodes, r.correlclasses, r.firstarm, r.multiarm }

// Terminal-order topology half: a terminal outcome arm fed by the same
// producer whose static body position precedes the matched effect arm body
// would make in-place expansion violate the causal protocol rule that
// deliveries precede the terminal outcome. Ordering there is not derivable.
tor terminal-before-arm { targetprod: i64, targethead: i64, t: i64, armcount: i64, armkinds: [32]i64, nodecount: i64, nodearms: [64]i64, nodeedgefrom: [64]i64, armitems: [32]i64, nodeitems: [64]i64 } -> i64
terminal-before-arm = switch()
| [t >= armcount or t >= 32] -> 0
| default |> cap32(n: t): tc
    |> at32(t: armkinds, i: tc): tkind
    |> arm-producer-full(arm: t, nodecount, nodearms, nodeedgefrom, armitems, nodeitems): tprod
    |> arm-head-node(arm: t, n: 0, nodecount, nodearms, nodeedgefrom): thead
    |> if(tkind == 0 and tprod == targetprod and thead != -1 and thead < targethead)
        | then -> 1
        | else |> terminal-before-arm(targetprod, targethead, t: t + 1, armcount, armkinds, nodecount, nodearms, nodeedgefrom, armitems, nodeitems): r -> r

// Unsupported-ordering topology evidence, lane-internal class 5. Under the
// ruled option-3 surface the evaluator supports the canonical
// single-producer vertical: all matched activations share one effect arm,
// and no same-producer terminal body statically precedes the matched effect
// arm body. Matched activations spanning distinct arms — one producer or
// many — have no derivable ordering and loud-fail rather than guessing.
tor topology-fail { multiarm: i64, firstarm: i64, armcount: i64, armkinds: [32]i64, nodecount: i64, nodearms: [64]i64, nodeedgefrom: [64]i64, armitems: [32]i64, nodeitems: [64]i64 } -> i64
topology-fail = switch()
| [multiarm == 1] -> 1
| [firstarm < 0] -> 0
| default |> arm-producer(arm: firstarm, nodecount, nodearms, nodeedgefrom): prod
    |> arm-head-node(arm: firstarm, n: 0, nodecount, nodearms, nodeedgefrom): head
    |> terminal-before-arm(targetprod: prod, targethead: head, t: 0, armcount, armkinds, nodecount, nodearms, nodeedgefrom, armitems, nodeitems): v -> v

// Instance schedule builder. Static lowering rows expand into (node,
// generation) instances in evaluator-owned dispatch-decision order:
// activationless static and terminal nodes yield one (node, -1) instance in
// static schedule position; the head of a matched effect arm expands in
// place into generation groups, each generation emitting the whole arm body
// in static order before the next generation begins. Nonmatching effect
// arms yield no instances — neither dispatch nor latent failure evidence.
// An unsupported topology yields an empty schedule: the class-5 failure row
// is the whole honest evaluation record for that input.
tor expand-instances { nodecount: i64, nodearms: [64]i64, nodeedgefrom: [64]i64, armkinds: [32]i64, activationcount: i64, activationarms: [64]i64, activationkeys: [64]i64, topologyfail: i64 } -> { instancecount: i64, instancenodes: [64]i64, instanceactivations: [64]i64 }
expand-instances = zero64(): z0
    |> pass64(n: activationcount * nodecount): paircount
    |> capture { instancecount: 0[i64], instancenodes: z0, instanceactivations: z0 }
    ! as a |> for(0..@as(usize, @intCast(nodecount)))
        ! each nu |> cap64(n: @as(i64, @intCast(nu))): n
            |> at64(t: nodearms, i: n): narm
            |> armkind-at(rows: armkinds, arm: narm): nkind
            |> at64(t: nodeedgefrom, i: n): nef
            |> arm-head-hit(na: narm, arm: narm, ef: nef, nodearms): headhit
            |> static-inst-fit(narm, nkind): sfit0
            |> pass64(n: sfit0 * (1 - topologyfail)): sfit
            |> eq-fit(a: nkind, b: 1): kindfit
            |> cap64(n: a.instancecount): srow
            |> within64(n: a.instancecount): swin
            |> pass64(n: sfit * swin): swrite
            |> captured {
                instancecount: a.instancecount + sfit,
                instancenodes[@as(usize, @intCast(srow))]: a.instancenodes[@as(usize, @intCast(srow))] * (1 - swrite) + n * swrite,
                instanceactivations[@as(usize, @intCast(srow))]: a.instanceactivations[@as(usize, @intCast(srow))] * (1 - swrite) + -1 * swrite
            }
            |> for(0..@as(usize, @intCast(paircount)))
                ! each pu |> pass64(n: @as(i64, @intCast(pu))): pair
                    |> pass64(n: @divTrunc(pair, nodecount)): airaw
                    |> cap64(n: airaw): ai
                    |> pass64(n: @mod(pair, nodecount)): miraw
                    |> cap64(n: miraw): mi
                    |> at64(t: activationarms, i: ai): aarm
                    |> at64(t: activationkeys, i: ai): akey
                    |> at64(t: nodearms, i: mi): marm
                    |> eq-fit(a: aarm, b: narm): armfit
                    |> eq-fit(a: marm, b: narm): memfit
                    |> pass64(n: headhit * (1 - topologyfail) * kindfit * armfit * memfit): efit
                    |> cap64(n: a.instancecount): erow
                    |> within64(n: a.instancecount): ewin
                    |> pass64(n: efit * ewin): ewrite
                    |> captured {
                        instancecount: a.instancecount + efit,
                        instancenodes[@as(usize, @intCast(erow))]: a.instancenodes[@as(usize, @intCast(erow))] * (1 - ewrite) + mi * ewrite,
                        instanceactivations[@as(usize, @intCast(erow))]: a.instanceactivations[@as(usize, @intCast(erow))] * (1 - ewrite) + akey * ewrite
                    }
    | captured r -> { r.instancecount, r.instancenodes, r.instanceactivations }

tor zero-eval { } -> { dispatchnodes: [64]i64, dispatchcaps: [64]i64, dargdispatch: [64]i64, dargfieldrows: [64]i64, dargdenotations: [64]i64, dargaccessbasedenotations: [64]i64, dargaccessfieldstarts: [64]i64, dargaccessfieldends: [64]i64, dargaccessfieldcounts: [64]i64, bindnodes: [64]i64, bindnamestarts: [64]i64, bindnameends: [64]i64, binddenotations: [64]i64, failurenodes: [64]i64, failureclasses: [64]i64, faileditems: [16]i64 }
zero-eval -> { dispatchnodes: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dispatchcaps: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargdispatch: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargfieldrows: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargdenotations: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargaccessbasedenotations: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargaccessfieldstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargaccessfieldends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dargaccessfieldcounts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, bindnodes: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, bindnamestarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, bindnameends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, binddenotations: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, failurenodes: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, failureclasses: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, faileditems: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 } }



// First write-table row owned by one static schedule node at or after row w,
// or -1. Write rows arrive ordered so one node's rows are contiguous and one
// block's rows are contiguous inside the run — the same contiguous-ownership
// discipline the argument rows already carry.
tor find-node-write { w: i64, ri: i64, writecount: i64, writenodes: [64]i64 } -> i64
find-node-write = switch()
| [w >= writecount or w >= 64] -> -1
| default |> cap64(n: w): wc
    |> at64(t: writenodes, i: wc): owner
    |> if(owner == ri)
        | then -> w
        | else |> find-node-write(w: w + 1, ri, writecount, writenodes): r -> r

// Read phase of one update block: stage every RHS value and every write
// target against the incoming cell state — the pre-update snapshot. Nothing
// applies here, so the incoming state IS the snapshot by construction. A
// failure in any operand evaluation, target computation, capacity check, or
// budget check means zero writes from this block apply (atomicity). Bounds:
// indexed write targets at or above live count are class 10; insertion at
// count == capacity is class 9; write targets of unseeded roots are class 11;
// cell-table and staging capacity exhaustion is class 12.
tor read-block { w: i64, block: i64, ri: i64, position: i64, fail: i64, stagevalues: [8]i64, stagetargets: [8]i64, stageinserts: [8]i64, stageroots: [8]i64, stageordinals: [8]i64, stagerowidx: [8]i64, writecount: i64, writenodes: [64]i64, writeordinals: [64]i64, writeroots: [64]i64, writepathkinds: [64]i64, writepathslots: [64]i64, writeindexexprs: [64]i64, writerhsexprs: [64]i64, writeblocks: [64]i64, source: string, cells: [4096]i64, cellbases: [32]i64, seeded: [32]i64, storecounts: [32]i64, staterootcount: i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64, bind1start: i64, bind1end: i64, bind1value: i64, bind2start: i64, bind2end: i64, bind2value: i64 } -> { endrow: i64, count: i64, fail: i64, stagevalues: [8]i64, stagetargets: [8]i64, stageinserts: [8]i64, stageroots: [8]i64, stageordinals: [8]i64, stagerowidx: [8]i64 }
read-block = cap64(n: w): wc
    |> at64(t: writenodes, i: wc): owner
    |> at64(t: writeblocks, i: wc): wblock
    |> if(w >= writecount or w >= 64 or position >= 8 or fail != 0 or owner != ri or wblock != block)
        | then -> { endrow: w, count: position, fail, stagevalues, stagetargets, stageinserts, stageroots, stageordinals, stagerowidx }
        | else |> at64(t: writeroots, i: wc): wroot
            |> at64(t: writepathkinds, i: wc): wpk
            |> at64(t: writepathslots, i: wc): wslot
            |> at64(t: writeindexexprs, i: wc): widx
            |> at64(t: writerhsexprs, i: wc): wrhs
            |> at64(t: writeordinals, i: wc): word
            |> cap32(n: wroot): rootc
            |> at32(t: seeded, i: rootc): isseeded
            |> at32(t: cellbases, i: rootc): base
            |> at32(t: storecounts, i: rootc): livecount
            |> at32(t: storecapacities, i: rootc): capacity
            |> at32(t: staterootfieldcounts, i: rootc): rowfields
            |> eval-expr-bound(row: widx, depth: 0, source, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, bind1start, bind1end, bind1value, bind2start, bind2end, bind2value): idxev0
            |> pass64(n: if(widx < 0) 0 else idxev0.fail): idxfail
            |> pass64(n: idxev0.value): idxval
            |> eval-expr-bound(row: wrhs, depth: 0, source, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, bind1start, bind1end, bind1value, bind2start, bind2end, bind2value): rhsev
            // One insertion block is one atomic row insertion in this slice —
            // merge-write-rows re-bases every insertion into its own block id,
            // so no block ever carries more than one inserted row. Every field
            // write of the block therefore targets the same row: the live
            // count itself. Counting prior insert write ROWS was wrong — it
            // scattered the fields of one row across consecutive rows.
            |> pass64(n: livecount): insrow
            |> pass64(n: if(wpk == 3) insrow else idxval): targetrow
            |> pass64(n: base + targetrow * rowfields + wslot): rawtarget
            |> pass64(n: if(wpk == 1) base + wslot else rawtarget): target
            |> pass64(n: if(wroot < 0 or wroot >= staterootcount or isseeded == 0) 11 else 0): seedfail
            |> pass64(n: if(seedfail == 0 and wpk == 2 and (targetrow < 0 or targetrow >= livecount)) 10 else 0): idxboundfail
            |> pass64(n: if(seedfail == 0 and wpk == 3 and insrow >= capacity) 9 else 0): capfail
            |> pass64(n: if(seedfail == 0 and idxboundfail == 0 and capfail == 0 and (target < 0 or target >= 4096)) 12 else 0): budgetfail
            |> pass64(n: if(rhsev.fail != 0) rhsev.fail else idxfail): exprfail
            |> pass64(n: if(exprfail != 0) exprfail else seedfail): f1
            |> pass64(n: if(f1 != 0) f1 else idxboundfail): f2
            |> pass64(n: if(f2 != 0) f2 else capfail): f3
            |> pass64(n: if(f3 != 0) f3 else budgetfail): writefail
            |> set8c(xs: stagevalues, index: position, rhsev.value): sv2
            |> set8c(xs: stagetargets, index: position, value: target): st2
            |> set8c(xs: stageinserts, index: position, value: if(wpk == 3) 1 else 0): si2
            |> set8c(xs: stageroots, index: position, value: wroot): sr2
            |> set8c(xs: stageordinals, index: position, value: word): so2
            |> set8c(xs: stagerowidx, index: position, value: targetrow): sridx2
            |> read-block(w: w + 1, block, ri, position: position + 1, fail: writefail, stagevalues: sv2, stagetargets: st2, stageinserts: si2, stageroots: sr2, stageordinals: so2, stagerowidx: sridx2, writecount, writenodes, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, source, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, bind1start, bind1end, bind1value, bind2start, bind2end, bind2value): out -> out

// Cross-round write-application dedupe evidence scan: rows before the
// round-start boundary are prior-round applications of the same static
// write in the same activation generation. Rows appended inside the live
// round never participate — bounded-loop iterations of one activation share
// their (block, ordinal, generation) key honestly within one round.
tor mutation-applied { block: i64, ord: i64, gen: i64, i: i64, start: i64, mutationblocks: [64]i64, mutationordinals: [64]i64, mutationactivations: [64]i64 } -> i64
mutation-applied = switch()
| [i >= start or i >= 64] -> 0
| default |> cap64(n: i): ic
    |> at64(t: mutationblocks, i: ic): b
    |> at64(t: mutationordinals, i: ic): o
    |> at64(t: mutationactivations, i: ic): g
    |> if(b == block and o == ord and g == gen)
        | then -> 1
        | else |> mutation-applied(block, ord, gen, i: i + 1, start, mutationblocks, mutationordinals, mutationactivations): r -> r

// Apply phase: every staged write stores in written ordinal order — order
// cannot affect the outcome because targets and values are already fixed —
// and each applied write emits its mutation evidence row immediately.
// Insertions advance the live count of their store as part of application.
tor apply-block { i: i64, count: i64, ri: i64, gen: i64, block: i64, stagevalues: [8]i64, stagetargets: [8]i64, stageinserts: [8]i64, stageroots: [8]i64, stageordinals: [8]i64, stagerowidx: [8]i64, cells: [4096]i64, storecounts: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, mutationstart: i64 } -> { cells: [4096]i64, storecounts: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64 }
apply-block = switch()
| [i >= count or i >= 8] -> { cells, storecounts, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations }
| default |> cap8v(n: i): ic
    |> at8(t: stagevalues, i: ic): value
    |> at8(t: stagetargets, i: ic): target
    |> at8(t: stageinserts, i: ic): isins
    |> at8(t: stageroots, i: ic): root
    |> at8(t: stageordinals, i: ic): ord
    |> at8(t: stagerowidx, i: ic): rowidx
    |> mutation-applied(block, ord, gen, i: 0, start: mutationstart, mutationblocks, mutationordinals, mutationactivations): already
    |> if(already == 1)
        | then |> apply-block(mutationstart, i: i + 1, count, ri, gen, block, stagevalues, stagetargets, stageinserts, stageroots, stageordinals, stagerowidx, cells, storecounts, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations): out -> out
        | else |> cap64(n: mutationcount): mc
            |> cap32(n: root): rootc
            |> at32(t: storecounts, i: rootc): curcount
            |> pass64(n: rowidx + 1): newcount
            |> setcc(xs: cells, index: target, value): cells2
            |> set32c(xs: storecounts, index: root, value: if(isins == 1 and newcount > curcount) newcount else curcount): counts2
            |> set64c(xs: mutationnodes, index: mc, value: ri): mn2
            |> set64c(xs: mutationactivations, index: mc, value: gen): ma2
            |> set64c(xs: mutationblocks, index: mc, value: block): mb2
            |> set64c(xs: mutationroots, index: mc, value: root): mr2
            |> set64c(xs: mutationordinals, index: mc, value: ord): mo2
            |> set64c(xs: mutationdenotations, index: mc, value): md2
            |> apply-block(mutationstart, i: i + 1, count, ri, gen, block, stagevalues, stagetargets, stageinserts, stageroots, stageordinals, stagerowidx, cells: cells2, storecounts: counts2, mutationcount: mutationcount + 1, mutationnodes: mn2, mutationactivations: ma2, mutationblocks: mb2, mutationroots: mr2, mutationordinals: mo2, mutationdenotations: md2): out -> out

// Block-sequential write execution for one instance: distinct update blocks
// are ordinary sequential program order — block two reads what block one
// wrote. A failed block suppresses every later block of the instance.
tor exec-write-blocks { w: i64, ri: i64, gen: i64, source: string, writecount: i64, writenodes: [64]i64, writeordinals: [64]i64, writeroots: [64]i64, writepathkinds: [64]i64, writepathslots: [64]i64, writeindexexprs: [64]i64, writerhsexprs: [64]i64, writeblocks: [64]i64, cellbases: [32]i64, staterootcount: i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64, cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, fail: i64, mutationstart: i64 } -> { cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, fail: i64 }
exec-write-blocks = find-node-write(w, ri, writecount, writenodes): firstrow
    |> if(firstrow < 0 or fail != 0)
        | then -> { cells, storecounts, seeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations, fail }
        | else |> cap64(n: firstrow): fc
            |> at64(t: writeblocks, i: fc): block
            |> zero8x(): z8
            |> read-block(w: firstrow, block, ri, position: 0, fail: 0, stagevalues: z8, stagetargets: z8, stageinserts: z8, stageroots: z8, stageordinals: z8, stagerowidx: z8, writecount, writenodes, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, source, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, bind1start: -1, bind1end: -1, bind1value: 0, bind2start: -1, bind2end: -1, bind2value: 0): rb
            |> if(rb.fail != 0)
                | then -> { cells, storecounts, seeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations, rb.fail }
                | else |> apply-block(mutationstart, i: 0, rb.count, ri, gen, block, rb.stagevalues, rb.stagetargets, rb.stageinserts, rb.stageroots, rb.stageordinals, rb.stagerowidx, cells, storecounts, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations): ap
                    |> exec-write-blocks(mutationstart, w: rb.endrow, ri, gen, source, writecount, writenodes, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, cellbases, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, ap.cells, ap.storecounts, seeded, ap.mutationcount, ap.mutationnodes, ap.mutationactivations, ap.mutationblocks, ap.mutationroots, ap.mutationordinals, ap.mutationdenotations, fail): out -> out

// State execution of one instance at its scan position: seed any state root
// whose static introduction node this is — the seed is the first mutation
// evidence row for the root, mutationblocks -1 marking introduction — then
// execute this node's update blocks in block order. enablefit 0 suppresses
// everything (the item already failed or the instance is not routed), so
// suppressed instances mutate nothing and expose no latent state failures.
tor state-exec-instance { ri: i64, gen: i64, enablefit: i64, source: string, staterootcount: i64, staterootnodes: [32]i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, staterootseedexprs: [32]i64, writecount: i64, writenodes: [64]i64, writeordinals: [64]i64, writeroots: [64]i64, writepathkinds: [64]i64, writepathslots: [64]i64, writeindexexprs: [64]i64, writerhsexprs: [64]i64, writeblocks: [64]i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64, cellbases: [32]i64, cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, mutationstart: i64 } -> { cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, fail: i64 }
state-exec-instance = capture { cells, storecounts, seeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations, fail: 0[i64] }
    ! as a |> for(0..32)
        ! each ru |> pass64(n: @as(i64, @intCast(ru))): r
            |> cap32(n: r): rc
            |> at32(t: staterootnodes, i: rc): intro
            |> at32(t: staterootkinds, i: rc): kind
            |> at32(t: staterootseedexprs, i: rc): seedexpr
            |> at32(t: a.seeded, i: rc): alreadyseeded
            |> at32(t: cellbases, i: rc): base
            |> pass64(n: if(r < staterootcount and intro == ri and alreadyseeded == 0) 1 else 0): hit
            |> pass64(n: if(a.fail != 0) 1 else 0): hasfail
            |> pass64(n: hit * enablefit * (1 - hasfail)): fit
            |> pass64(n: if(kind == 1) 1 else 0): capfit0
            |> pass64(n: fit * capfit0): capfit
            |> pass64(n: fit * (1 - capfit0)): storefit
            |> eval-expr(row: seedexpr, depth: 0, source, a.cells, cellbases, a.seeded, a.storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs): seedev
            |> pass64(n: if(capfit == 1) seedev.fail else 0): seedfailraw
            |> pass64(n: if(seedfailraw != 0) 1 else 0): seedfailed
            |> pass64(n: capfit * (1 - seedfailed)): writefit
            |> pass64(n: if(a.fail == 0 and capfit == 1) seedev.fail else 0): takefail
            |> pass64(n: if(takefail != 0) 1 else 0): takefit
            |> capc(n: base): slotc
            |> cap64(n: a.mutationcount): mc
            |> captured {
                cells[@as(usize, @intCast(slotc))]: a.cells[@as(usize, @intCast(slotc))] * (1 - writefit) + seedev.value * writefit,
                seeded[@as(usize, @intCast(rc))]: a.seeded[@as(usize, @intCast(rc))] * (1 - writefit - storefit) + writefit + storefit,
                a.storecounts,
                mutationcount: a.mutationcount + writefit,
                mutationnodes[@as(usize, @intCast(mc))]: a.mutationnodes[@as(usize, @intCast(mc))] * (1 - writefit) + ri * writefit,
                mutationactivations[@as(usize, @intCast(mc))]: a.mutationactivations[@as(usize, @intCast(mc))] * (1 - writefit) + gen * writefit,
                mutationblocks[@as(usize, @intCast(mc))]: a.mutationblocks[@as(usize, @intCast(mc))] * (1 - writefit) + -1 * writefit,
                mutationroots[@as(usize, @intCast(mc))]: a.mutationroots[@as(usize, @intCast(mc))] * (1 - writefit) + r * writefit,
                mutationordinals[@as(usize, @intCast(mc))]: a.mutationordinals[@as(usize, @intCast(mc))] * (1 - writefit),
                mutationdenotations[@as(usize, @intCast(mc))]: a.mutationdenotations[@as(usize, @intCast(mc))] * (1 - writefit) + seedev.value * writefit,
                fail: a.fail + takefail - a.fail * takefit
            }
    | captured sr |> exec-write-blocks(mutationstart, w: 0, ri, gen, source, writecount: writecount * enablefit, writenodes, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, cellbases, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, sr.cells, sr.storecounts, sr.seeded, sr.mutationcount, sr.mutationnodes, sr.mutationactivations, sr.mutationblocks, sr.mutationroots, sr.mutationordinals, sr.mutationdenotations, sr.fail): fin -> fin

// Cumulative first matched arm: activation rows are exactly the matched
// deliveries in input order, so the first row's arm is the first matched
// arm and -1 is explicit no-activation evidence.
tor activation-firstarm { activationcount: i64, activationarms: [64]i64 } -> i64
activation-firstarm = switch()
| [activationcount < 1] -> -1
| default |> at64(t: activationarms, i: 0): v -> v

// Multi-arm scan over cumulative activation rows: any row whose arm differs
// from the first matched arm is unsupported-ordering topology evidence.
tor activation-multiarm { firstarm: i64, i: i64, activationcount: i64, activationarms: [64]i64 } -> i64
activation-multiarm = switch()
| [firstarm < 0 or i >= activationcount or i >= 64] -> 0
| default |> cap64(n: i): ic
    |> at64(t: activationarms, i: ic): aarm
    |> if(aarm != firstarm)
        | then -> 1
        | else |> activation-multiarm(firstarm, i: i + 1, activationcount, activationarms): r -> r

// Stream-window ordinal continuity: row i of a delivery window must carry
// exactly ordinal streamwatermark + i — dense, monotonic, no duplicates, no
// reordering, continuous with the stream cursor. Returns the first violating
// row index, or -1 when the window is continuous. The evaluator never
// reorders or repairs transport rows; a violation is refusal evidence, not
// a sort key.
tor window-continuity-at { deliveryordinals: [32]i64, i: i64, deliverycount: i64, streamwatermark: i64 } -> i64
window-continuity-at = switch()
| [i >= deliverycount or i >= 32] -> -1
| default |> cap32d(n: i): ic
    |> at32d(t: deliveryordinals, i: ic): ord
    |> if(ord == streamwatermark + i)
        | then |> window-continuity-at(deliveryordinals, i: i + 1, deliverycount, streamwatermark): r -> r
        | else -> i

tor key-max { a: i64, b: i64 } -> i64
key-max = switch()
| [a > b] -> a
| default -> b

// Generation-key base of one logical stream: one more than the maximum key
// the prior activation rows carry. Because completed generations retire
// earliest, key continuity survives their compaction; row count would not.
// Empty prior evidence yields base 0. Full retirement of every row is ST04
// compaction evidence this slice does not represent.
tor max-prior-key-walk { i: i64, priorcount: i64, keys: [64]i64, acc: i64 } -> i64
max-prior-key-walk = switch()
| [i >= priorcount or i >= 64] -> acc
| default |> cap64(n: i): ic
    |> at64(t: keys, i: ic): k
    |> key-max(a: k, b: acc): m
    |> max-prior-key-walk(i: i + 1, priorcount, keys, acc: m): r -> r

// Run evaluator-owned nested control instances for the live activation
// window, then for a routed terminal outcome. Ordinary arms without an
// arm-bodied for are pure passthroughs; control failure stops later control
// work but never rewrites transport ordering.
tor run-control-instances { source: string, activationcount: i64, activationstart: i64, activationarms: [64]i64, activationkeys: [64]i64, activationdenotations: [64]i64, outcomecount: i64, outcomearms: [64]i64, outcomedenotations: [64]i64, armcount: i64, armitems: [32]i64, armkinds: [32]i64, armstarts: [32]i64, kindstarts: [32]i64, namestarts: [32]i64, nameends: [32]i64, payloadstarts: [32]i64, payloadends: [32]i64, guardcount: i64, guardarms: [32]i64, guardcmpopers: [32]i64, guardlefts: [32]i64, guardrights: [32]i64, forcount: i64, forlinestarts: [16]i64, forloexprs: [16]i64, forhiexprs: [16]i64, writecount: i64, writeordinals: [64]i64, writeroots: [64]i64, writepathkinds: [64]i64, writepathslots: [64]i64, writeindexexprs: [64]i64, writerhsexprs: [64]i64, writeblocks: [64]i64, writenodes: [64]i64, writeitems: [64]i64, writepathstarts: [64]i64, cellbases: [32]i64, staterootcount: i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64, cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, armcontrolparents: [32]i64, mutationstart: i64 } -> { cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, fail: i64, failkey: i64, printarm: i64, printgo: i64 }
run-control-instances = capture { cells, storecounts, seeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations, fail: 0[i64], failkey: -1[i64] }
    ! as a |> for(0..@as(usize, @intCast(activationcount)))
        ! each au |> pass64(n: @as(i64, @intCast(au))): ai
            |> cap64(n: ai): aic
            |> at64(t: activationarms, i: aic): parentarm
            |> at64(t: activationkeys, i: aic): gen
            |> at64(t: activationdenotations, i: aic): payloadvalue
            |> cap32(n: parentarm): pac
            |> at32(t: payloadstarts, i: pac): payloadstart
            |> at32(t: payloadends, i: pac): payloadend
            |> for-row-at-arm(parentarm, row: 0, forcount, forlinestarts, armstarts): forrow
            |> pass64(n: if(ai >= activationstart) 1 else 0): livefit
            |> pass64(n: if(forrow >= 0) 1 else 0): forfit
            |> pass64(n: if(a.fail == 0) 1 else 0): nofail
            |> pass64(n: livefit * forfit * nofail): active
            |> exec-control-loop(mutationstart, enablefit: active, parentarm, forrow, gen, source, armcount, armitems, armkinds, armstarts, kindstarts, namestarts, nameends, payloadstarts, payloadends, guardcount, guardarms, guardcmpopers, guardlefts, guardrights, forcount, forlinestarts, forloexprs, forhiexprs, writecount, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, writenodes, writeitems, writepathstarts, cellbases, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, a.cells, a.storecounts, a.seeded, a.mutationcount, a.mutationnodes, a.mutationactivations, a.mutationblocks, a.mutationroots, a.mutationordinals, a.mutationdenotations, bind1start: payloadstart, bind1end: payloadend, bind1value: payloadvalue, armcontrolparents): cl
            |> pass64(n: if(a.fail == 0 and cl.fail != 0) 1 else 0): newfailfit
            |> take-failure(current: a.fail, newfail: cl.fail): nextfail
            |> pass64(n: if(newfailfit == 1) gen else a.failkey): nextkey
            |> captured {
                cl.cells, cl.storecounts, cl.seeded,
                cl.mutationcount, cl.mutationnodes, cl.mutationactivations, cl.mutationblocks, cl.mutationroots, cl.mutationordinals, cl.mutationdenotations,
                fail: nextfail,
                failkey: nextkey
            }
    | captured acts
        |> cap64(n: 0): zrow
        |> at64(t: outcomearms, i: zrow): termarm
        |> at64(t: outcomedenotations, i: zrow): termvalue
        |> cap32(n: termarm): tac
        |> at32(t: payloadstarts, i: tac): termpayloadstart
        |> at32(t: payloadends, i: tac): termpayloadend
        |> for-row-at-arm(parentarm: termarm, row: 0, forcount, forlinestarts, armstarts): termforrow
        |> pass64(n: if(outcomecount > 0) 1 else 0): outfit
        |> pass64(n: if(termforrow >= 0) 1 else 0): termforfit
        |> pass64(n: if(acts.fail == 0) 1 else 0): termnofail
        |> pass64(n: outfit * termforfit * termnofail): termactive
        |> exec-control-loop(mutationstart, enablefit: termactive, parentarm: termarm, forrow: termforrow, gen: -1, source, armcount, armitems, armkinds, armstarts, kindstarts, namestarts, nameends, payloadstarts, payloadends, guardcount, guardarms, guardcmpopers, guardlefts, guardrights, forcount, forlinestarts, forloexprs, forhiexprs, writecount, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, writenodes, writeitems, writepathstarts, cellbases, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, acts.cells, acts.storecounts, acts.seeded, acts.mutationcount, acts.mutationnodes, acts.mutationactivations, acts.mutationblocks, acts.mutationroots, acts.mutationordinals, acts.mutationdenotations, bind1start: termpayloadstart, bind1end: termpayloadend, bind1value: termvalue, armcontrolparents): termcl
        |> pass64(n: if(acts.fail == 0 and termcl.fail != 0) 1 else 0): termnewfailfit
        |> take-failure(current: acts.fail, newfail: termcl.fail): finalfail
        |> pass64(n: if(termnewfailfit == 1) -1 else acts.failkey): finalkey
        |> pass64(n: if(finalfail == 0) termactive else 0): finalprintgo
        |> pass64(n: termcl.donearm * termactive + -1 * (1 - termactive)): finalprintarm
        |> pass64(n: finalprintgo): pgo -> {
            termcl.cells, termcl.storecounts, termcl.seeded,
            termcl.mutationcount, termcl.mutationnodes, termcl.mutationactivations, termcl.mutationblocks, termcl.mutationroots, termcl.mutationordinals, termcl.mutationdenotations,
            fail: finalfail,
            failkey: finalkey,
            printarm: finalprintarm,
            printgo: pgo
        }

tor node-for-arm { arm: i64, row: i64, nodecount: i64, nodearms: [64]i64 } -> i64
node-for-arm = switch()
| [arm < 0 or row >= nodecount or row >= 64] -> -1
| default |> cap64(n: row): rc
    |> at64(t: nodearms, i: rc): rowarm
    |> if(rowarm == arm)
        | then -> row
        | else |> node-for-arm(arm, row: row + 1, nodecount, nodearms): r -> r

// Append the terminal nested-control print dispatch after control state has
// fully applied. This is not host invocation: it emits exactly the same
// evaluator dispatch/denotation rows the ordinary scan emits, with the print
// instance keyed activationless because terminal control completion is the
// continuation being dispatched.
tor append-control-print { printarm: i64, printgo: i64, controlfail: i64, controlfailkey: i64, source: string, captext: string, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, capfieldtext: string, fieldnamestarts: [8]i64, fieldnameends: [8]i64, nodecount: i64, nodearms: [64]i64, nodeverbstarts: [64]i64, nodeverbends: [64]i64, argcount: i64, argnodes: [64]i64, argvaluekinds: [64]i64, argvaluestarts: [64]i64, argvalueends: [64]i64, arglabelstarts: [64]i64, arglabelends: [64]i64, exprcount: i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64, cells: [4096]i64, cellbases: [32]i64, seeded: [32]i64, storecounts: [32]i64, staterootcount: i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, dispatchcount: i64, dispatchnodes: [64]i64, dispatchcaps: [64]i64, dispatchactivations: [64]i64, dargcount: i64, dargdispatch: [64]i64, dargfieldrows: [64]i64, dargkinds: [64]i64, dargdenotations: [64]i64, dargaccessbasedenotations: [64]i64, dargaccessfieldstarts: [64]i64, dargaccessfieldends: [64]i64, dargaccessfieldcounts: [64]i64, failurecount: i64, failurenodes: [64]i64, failureclasses: [64]i64, failureactivations: [64]i64 } -> { dispatchcount: i64, dispatchnodes: [64]i64, dispatchcaps: [64]i64, dispatchactivations: [64]i64, dargcount: i64, dargdispatch: [64]i64, dargfieldrows: [64]i64, dargkinds: [64]i64, dargdenotations: [64]i64, dargaccessbasedenotations: [64]i64, dargaccessfieldstarts: [64]i64, dargaccessfieldends: [64]i64, dargaccessfieldcounts: [64]i64, failurecount: i64, failurenodes: [64]i64, failureclasses: [64]i64, failureactivations: [64]i64 }
append-control-print = pass64(n: if(controlfail != 0) 1 else 0): cfgo
    |> cap64(n: failurecount): fr0
    |> pass64(n: if(controlfail != 0) controlfailkey else -1): cfkeyval
    |> set64c(xs: failurenodes, index: fr0, value: -1): cfn
    |> set64c(xs: failureclasses, index: fr0, value: controlfail): cfc
    |> set64c(xs: failureactivations, index: fr0, value: cfkeyval): cfa
    |> pass64(n: failurecount + cfgo): cfcount
    |> capture { dispatchcount, dispatchnodes, dispatchcaps, dispatchactivations, dargcount, dargdispatch, dargfieldrows, dargkinds, dargdenotations, dargaccessbasedenotations, dargaccessfieldstarts, dargaccessfieldends, dargaccessfieldcounts, failurecount: cfcount, failurenodes: cfn, failureclasses: cfc, failureactivations: cfa, printargbad: 0[i64], printargfail: 0[i64] }
    ! as a |> for(0..64)
        ! each rowu |> pass64(n: @as(i64, @intCast(rowu))): row
            |> cap64(n: row): rc
            |> at64(t: nodearms, i: rc): rowarm
            |> pass64(n: if(row < nodecount and rowarm == printarm) printgo else 0): rowgo
            |> at64(t: nodeverbstarts, i: rc): vstart
            |> at64(t: nodeverbends, i: rc): vend
            |> cap-resolve(source, captext, vstart, vend, c: 0, capcount, capnamestarts, capnameends): caprow
            |> cap8v(n: caprow): caprowclamp
            |> pass64(n: a.dargcount): dargstart
            |> at8(t: capfieldbase, i: caprowclamp): fbase
            |> at8(t: capfieldcounts, i: caprowclamp): fcount
            |> for(0..@as(usize, @intCast(argcount)))
                ! each ai |> pass64(n: if(@as(i64, @intCast(ai)) == 0) 1 else 0): firstarg
                    |> arg-hit-at(nodes: argnodes, argcount, index: @as(i64, @intCast(ai)), ri: row): rowhit
                    |> cap64(n: @as(i64, @intCast(ai))): acur
                    |> at64(t: argvaluekinds, i: acur): valkind
                    |> at64(t: argvaluestarts, i: acur): valstart
                    |> at64(t: argvalueends, i: acur): valend
                    |> at64(t: arglabelstarts, i: acur): labstart
                    |> at64(t: arglabelends, i: acur): labend
                    |> exprrow-span-walk(row: 0, start: valstart, end: valend, exprcount, exprleafkinds, exprleafstarts, exprleafends): exprrow
                    |> eval-expr-bound(row: exprrow, depth: 0, source, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, bind1start: -1, bind1end: -1, bind1value: 0, bind2start: -1, bind2end: -1, bind2value: 0): valuev
                    |> literal-int(source, valkind, start: valstart, end: valend): literalvalue
                    |> pass64(n: if(valkind == 2) literalvalue else valuev.value): valueout
                    |> pass64(n: if(valkind == 2) 0 else valuev.fail): valuefail
                    |> field-resolve(source, capfieldtext, lstart: labstart, lend: labend, base: fbase, count: fcount, f: 0, fieldnamestarts, fieldnameends): fieldrow
                    |> pass64(n: 3): threev
                    |> pass64(n: if(fieldrow < 0) threev else valuefail): onefail
                    |> pass64(n: if(onefail != 0) 1 else 0): onebadflag
                    |> pass64(n: rowhit * rowgo * onebadflag): onebad
                    |> pass64(n: rowhit * rowgo): writefit
                    |> cap64(n: a.dargcount): da
                    |> captured {
                        printargbad: a.printargbad * (1 - firstarg) + onebad,
                        printargfail: if(firstarg == 1) onefail else if(a.printargbad == 0 and onebad == 1) onefail else a.printargfail,
                        dargcount: a.dargcount + writefit,
                        dargdispatch[@as(usize, @intCast(da))]: a.dargdispatch[@as(usize, @intCast(da))] * (1 - writefit) + a.dispatchcount * writefit,
                        dargfieldrows[@as(usize, @intCast(da))]: a.dargfieldrows[@as(usize, @intCast(da))] * (1 - writefit) + fieldrow * writefit,
                        dargkinds[@as(usize, @intCast(da))]: a.dargkinds[@as(usize, @intCast(da))] * (1 - writefit) + 1 * writefit,
                        dargdenotations[@as(usize, @intCast(da))]: a.dargdenotations[@as(usize, @intCast(da))] * (1 - writefit) + valueout * writefit,
                        dargaccessbasedenotations[@as(usize, @intCast(da))]: a.dargaccessbasedenotations[@as(usize, @intCast(da))] * (1 - writefit) + -1 * writefit,
                        dargaccessfieldstarts[@as(usize, @intCast(da))]: a.dargaccessfieldstarts[@as(usize, @intCast(da))] * (1 - writefit) + -1 * writefit,
                        dargaccessfieldends[@as(usize, @intCast(da))]: a.dargaccessfieldends[@as(usize, @intCast(da))] * (1 - writefit) + -1 * writefit,
                        dargaccessfieldcounts[@as(usize, @intCast(da))]: a.dargaccessfieldcounts[@as(usize, @intCast(da))] * (1 - writefit) + 0 * writefit
                    }
            |> pass64(n: if(caprow < 0) 1 else if(argcount != 0 and a.printargbad != 0) a.printargfail else 0): printfail
            |> pass64(n: if(printfail == 0) 1 else 0): clean
            |> pass64(n: rowgo * clean): dispfit
            |> pass64(n: if(rowgo == 1 and printfail != 0) 1 else 0): failfit
            |> cap64(n: a.dispatchcount): di
            |> cap64(n: a.failurecount): fr
            |> captured {
                dispatchcount: a.dispatchcount + dispfit,
                dispatchnodes[@as(usize, @intCast(di))]: a.dispatchnodes[@as(usize, @intCast(di))] * (1 - dispfit) + row * dispfit,
                dispatchcaps[@as(usize, @intCast(di))]: a.dispatchcaps[@as(usize, @intCast(di))] * (1 - dispfit) + caprow * dispfit,
                dispatchactivations[@as(usize, @intCast(di))]: a.dispatchactivations[@as(usize, @intCast(di))] * (1 - dispfit) + -1 * dispfit,
                dargcount: if(dispfit == 1) a.dargcount else dargstart,
                a.dargdispatch,
                a.dargfieldrows,
                a.dargkinds,
                a.dargdenotations,
                a.dargaccessbasedenotations,
                a.dargaccessfieldstarts,
                a.dargaccessfieldends,
                a.dargaccessfieldcounts,
                failurecount: a.failurecount + failfit,
                failurenodes[@as(usize, @intCast(fr))]: a.failurenodes[@as(usize, @intCast(fr))] * (1 - failfit) + row * failfit,
                failureclasses[@as(usize, @intCast(fr))]: a.failureclasses[@as(usize, @intCast(fr))] * (1 - failfit) + printfail * failfit,
                failureactivations[@as(usize, @intCast(fr))]: a.failureactivations[@as(usize, @intCast(fr))] * (1 - failfit) + -1 * failfit,
                a.printargbad,
                a.printargfail
            }
    | captured r -> { r.dispatchcount, r.dispatchnodes, r.dispatchcaps, r.dispatchactivations, r.dargcount, r.dargdispatch, r.dargfieldrows, r.dargkinds, r.dargdenotations, r.dargaccessbasedenotations, r.dargaccessfieldstarts, r.dargaccessfieldends, r.dargaccessfieldcounts, r.failurecount, r.failurenodes, r.failureclasses, r.failureactivations }

// Evaluate one source turn into the flat dispatch-decision record. The scan
// iterates the instance schedule — (static node, activation generation)
// pairs in evaluator-owned dispatch-decision order — never the static
// lowering rows directly. Evaluation owns matching, generation minting,
// instance expansion/order under the ruled single-producer vertical,
// generation-keyed resolution, dispatch/binding/failure evidence, and
// terminal-outcome routing; it never owns transport, invocation, or effects.
tor evaluate-core { source: string, mode: i64, captext: string, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, capfieldtext: string, fieldnamestarts: [8]i64, fieldnameends: [8]i64, receiptcount: i64, receiptnodes: [64]i64, receiptdenotations: [64]i64, receiptoutcomes: [64]i64, armoutcomes: [32]i64, deliverycount: i64, deliverynodes: [32]i64, deliveryeffects: [32]i64, deliveryordinals: [32]i64, deliverydenotations: [32]i64, deliverytags: [32]i64, armeffects: [32]i64, receiptactivations: [64]i64, keybase: i64, startcount: i64, startnodes: [64]i64, starteffects: [64]i64, startordinals: [64]i64, startkeys: [64]i64, startarms: [64]i64, startdenotations: [64]i64, starttags: [64]i64, continuityfail: i64, staterootcount: i64, staterootnodes: [32]i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, staterootseedexprs: [32]i64, exprcount: i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64, writecount: i64, writenodes: [64]i64, writeordinals: [64]i64, writeroots: [64]i64, writepathkinds: [64]i64, writepathslots: [64]i64, writeindexexprs: [64]i64, writerhsexprs: [64]i64, writeblocks: [64]i64, startcells: [4096]i64, startstorecounts: [32]i64, startseeded: [32]i64, writeitems: [64]i64, writepathstarts: [64]i64, startmutationcount: i64, startmutationnodes: [64]i64, startmutationactivations: [64]i64, startmutationblocks: [64]i64, startmutationroots: [64]i64, startmutationordinals: [64]i64, startmutationdenotations: [64]i64, seedrowcount: i64, seedrowcaptures: [128]i64, seedrowordinals: [128]i64, seedrowexprs: [128]i64 } -> { dispatchcount: i64, dispatchnodes: [64]i64, dispatchcaps: [64]i64, dispatchactivations: [64]i64, activationcount: i64, activationnodes: [64]i64, activationeffects: [64]i64, activationordinals: [64]i64, activationkeys: [64]i64, activationarms: [64]i64, activationdenotations: [64]i64, activationtags: [64]i64, outcomecount: i64, outcomenodes: [64]i64, outcomeidentities: [64]i64, outcomearms: [64]i64, outcomedenotations: [64]i64, dargcount: i64, dargdispatch: [64]i64, dargfieldrows: [64]i64, dargkinds: [64]i64, dargdenotations: [64]i64, dargaccessbasedenotations: [64]i64, dargaccessfieldstarts: [64]i64, dargaccessfieldends: [64]i64, dargaccessfieldcounts: [64]i64, dargaccesssegmentcount: i64, dargaccesssegmentarguments: [64]i64, dargaccesssegmentordinals: [64]i64, dargaccesssegmentstarts: [64]i64, dargaccesssegmentends: [64]i64, dargaccesssegmentoverflow: i64, bindcount: i64, bindnodes: [64]i64, bindnamestarts: [64]i64, bindnameends: [64]i64, binddenotations: [64]i64, bindactivations: [64]i64, failurecount: i64, failurenodes: [64]i64, failureclasses: [64]i64, failureactivations: [64]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64 , cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64 }

evaluate-core = aburo/lowering:lower(source, mode): l
    |> pass64(n: startmutationcount): mutationstart
    |> zero32x(): z32b
    |> cellbase-walk(r: 0, acc: 0, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, bases: z32b): cellbases
    |> pass64(n: deliverycount * (1 - continuityfail)): effectivedeliveries
    |> match-deliveries(deliverycount: effectivedeliveries, deliverynodes, deliveryeffects, deliveryordinals, deliverydenotations, deliverytags, armeffects, l.armcount, l.nodecount, l.nodearms, l.nodeedgefrom, l.armitems, l.nodeitems, keybase, startcount, startnodes, starteffects, startordinals, startkeys, startarms, startdenotations, starttags): m
    |> activation-firstarm(m.activationcount, m.activationarms): firstarm
    |> activation-multiarm(firstarm, i: 0, m.activationcount, m.activationarms): multiarm
    |> arm-producer-full(arm: firstarm, l.nodecount, l.nodearms, l.nodeedgefrom, l.armitems, l.nodeitems): topoproducer
    |> topology-fail(multiarm, firstarm, l.armcount, l.armkinds, l.nodecount, l.nodearms, l.nodeedgefrom, l.armitems, l.nodeitems): topofail
    |> expand-instances(l.nodecount, l.nodearms, l.nodeedgefrom, l.armkinds, m.activationcount, m.activationarms, m.activationkeys, topologyfail: topofail): x
    |> over32(n: deliverycount): deliveryfail
    |> over64(n: x.instancecount): schedulecapfail
    |> either-fail(a: topofail, b: schedulecapfail): orderingfail
    |> either-fail(a: orderingfail, b: deliveryfail): schedulefail0
    |> either-fail(a: schedulefail0, b: continuityfail): schedulefail
    |> seed-static-roots(source, staterootcount, staterootnodes, staterootkinds, storecapacities, staterootfieldcounts, staterootseedexprs, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, startcells, startstorecounts, startseeded, cellbases, startmutationcount, startmutationnodes, startmutationactivations, startmutationblocks, startmutationroots, startmutationordinals, startmutationdenotations, seedrowcount, seedrowcaptures, seedrowordinals, seedrowexprs): seedpass
    |> scanbound64(n: x.instancecount): scanboundraw
    |> pass64(n: scanboundraw * (1 - schedulefail)): scanbound
    |> zero-eval(): z
    |> neg64(): negact
    |> cap64(n: m.correlcount): correlcap
    |> set64c(xs: m.correlnodes, index: correlcap, value: topoproducer): prefailnodes
    |> set64c(xs: m.correlclasses, index: correlcap, value: if(deliveryfail == 1) 4 else 5): prefailclasses
    |> capture { dispatchcount: 0[i64], outcomecount: 0[i64], dargcount: 0[i64], bindcount: 0[i64], failurecount: m.correlcount + schedulefail, dargaccesssegmentcount: 0[i64], dargaccesssegmentoverflow: 0[i64], dargaccesssegmentarguments: z.dargaccessfieldcounts, dargaccesssegmentordinals: z.dargaccessfieldcounts, dargaccesssegmentstarts: z.dargaccessfieldcounts, dargaccesssegmentends: z.dargaccessfieldcounts, outcomenodes: z.dispatchnodes, outcomeidentities: z.dispatchnodes, outcomearms: z.dispatchnodes, outcomedenotations: z.dispatchnodes, nodeselected: z.dispatchnodes, producerarmplus: z.dispatchnodes, z.dispatchnodes, z.dispatchcaps, dispatchactivations: z.dispatchnodes, z.dargdispatch, z.dargfieldrows, dargkinds: z.dargdenotations, z.dargdenotations, z.dargaccessbasedenotations, z.dargaccessfieldstarts, z.dargaccessfieldends, z.dargaccessfieldcounts, z.bindnodes, z.bindnamestarts, z.bindnameends, z.binddenotations, bindactivations: z.dispatchnodes, failurenodes: prefailnodes, failureclasses: prefailclasses, failureactivations: negact, z.faileditems, seedpass.cells, seedpass.storecounts, seedpass.seeded, seedpass.mutationcount, seedpass.mutationnodes, seedpass.mutationactivations, seedpass.mutationblocks, seedpass.mutationroots, seedpass.mutationordinals, seedpass.mutationdenotations }
    ! as a |> for(0..@as(usize, @intCast(scanbound)))
        ! each iu |> cap64(n: @as(i64, @intCast(iu))): ii
            |> at64(t: x.instancenodes, i: ii): ri
            |> at64(t: x.instanceactivations, i: ii): gen
            |> at64(t: l.nodeitems, i: ri): itemraw
            |> cap16(n: itemraw): itemcap
            |> at16(t: a.faileditems, i: itemcap): itemfailed
            |> at64(t: l.nodearms, i: ri): nodearm
            |> armkind-at(rows: l.armkinds, arm: nodearm): nodearmkind
            |> at64(t: l.nodeedgefrom, i: ri): edgefrom
            |> edge-arm-at(rows: l.nodearms, edge: edgefrom): edgearm
            |> edge-gen-for(edgearm, nodearm, gen): edgegen
            |> instance-row-for(node: edgefrom, gen: edgegen, i: 0, x.instancecount, x.instancenodes, x.instanceactivations): edgeinstance
            |> edge-selected-at(rows: a.nodeselected, edge: edgeinstance): edgeselected
            |> edge-selected-at(rows: a.producerarmplus, edge: edgeinstance): producerarmplus
            |> route-arm(nodearm, armkind: nodearmkind, edgefrom, edgearm, edgeselected, producerarmplus): routefit
            |> pass64(n: (1 - itemfailed) * routefit): statefit
            |> state-exec-instance(mutationstart, ri, gen, enablefit: statefit, source, staterootcount, staterootnodes, staterootkinds, storecapacities, staterootfieldcounts, staterootseedexprs, writecount, writenodes, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, cellbases, a.cells, a.storecounts, a.seeded, a.mutationcount, a.mutationnodes, a.mutationactivations, a.mutationblocks, a.mutationroots, a.mutationordinals, a.mutationdenotations): sx
            |> at64(t: l.nodeverbstarts, i: ri): vstart
            |> at64(t: l.nodeverbends, i: ri): vend
            |> cap-resolve(source, captext, vstart, vend, c: 0, capcount, capnamestarts, capnameends): caprow
            |> cap8v(n: caprow): caprowclamp
            |> arg-base-for(ri, i: 0, l.argcount, l.argnodes): argbase
            |> node-arg-check(source, capfieldtext, nodes: l.argnodes, l.argcount, index: argbase, ri, caprowclamp, capfieldbase, capfieldcounts, fieldnamestarts, fieldnameends, valkinds: l.argvaluekinds, resolveinvocations: l.argresolveinvocations, resolvearms: l.argresolvearms, labelstarts: l.arglabelstarts, labelends: l.arglabelends, a.bindcount, a.bindnodes, a.bindactivations, a.binddenotations, receiptcount, receiptnodes, receiptactivations, receiptdenotations, currentgen: gen, l.nodearms, l.armkinds, m.activationcount, m.activationkeys, m.activationdenotations, valuestarts: l.argvaluestarts, valueends: l.argvalueends, exprcount, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, sx.cells, cellbases, sx.seeded, sx.storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts): argcheck
            |> any-positive(n: argcheck.count): hasarg
            |> pass64(n: argcheck.unres): unres
            |> pass64(n: argcheck.fieldmissing): fieldmissing
            |> missing-field-row(fieldmissing): fieldrow
            |> fail-class(caprow, hasarg, unres, fieldrow): failclass0
            |> pass64(n: if(sx.fail != 0) sx.fail else failclass0): failclass
            |> fail-eff(failclass, itemfailed, routefit): fail
            |> disp-fit(failclass, itemfailed, routefit): dispfit
            |> at64(t: l.nodebindingkinds, i: ri): bkind
            |> at64(t: l.nodealiasstarts, i: ri): alstart
            |> at64(t: l.nodealiasends, i: ri): alend
            |> receipt-for(node: ri, key: gen, r: 0, receiptcount, receiptnodes, receiptactivations, receiptdenotations): rdenot
            |> receipt-outcome-for(node: ri, key: gen, r: 0, receiptcount, receiptnodes, receiptactivations, receiptoutcomes): outcomeidentity
            |> arm-for-outcome(identity: outcomeidentity, row: 0, armoutcomes): outcomearm
            |> outcome-fit(nodearm, outcome: outcomeidentity, dispfit): outcomefit
            |> bind-fit(dispfit, bkind, rdenot): bindfit
            |> for(0..@as(usize, @intCast(l.argcount)))
                ! each ai |> arg-hit-at(nodes: l.argnodes, l.argcount, index: argbase + @as(i64, @intCast(ai)), ri): rowhit
                    |> cap64(n: argbase + @as(i64, @intCast(ai))): acur
                    |> at64(t: l.argvaluekinds, i: acur): valkind
                    |> at64(t: l.argresolveinvocations, i: acur): resinv
                    |> at64(t: l.argresolvearms, i: acur): resarm
                    |> resolution-gen(resinv, currentgen: gen, l.nodearms, l.armkinds): reskey
                    |> payload-denot(resarm, l.armkinds, currentgen: gen, m.activationcount, m.activationkeys, m.activationdenotations, resinv, receiptcount, receiptnodes, receiptactivations, receiptdenotations): payloaddenot
                    |> bind-for(node: resinv, key: reskey, b: 0, a.bindcount, a.bindnodes, a.bindactivations, a.binddenotations): binddenot
                    |> resolved-denot(resarm, payloaddenot, binddenot): introdenot
                    |> at64(t: l.argvaluestarts, i: acur): literalstart
                    |> at64(t: l.argvalueends, i: acur): literalend
                    |> literal-int(source, valkind, start: literalstart, end: literalend): literalvalue
                    |> exprrow-span-walk(row: 0, start: literalstart, end: literalend, exprcount, exprleafkinds, exprleafstarts, exprleafends): stateargexprrow
                    |> eval-expr(row: stateargexprrow, depth: 0, source, sx.cells, cellbases, sx.seeded, sx.storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs): stateargval
                    |> value-denot(valkind, binddenot: introdenot, literal: literalvalue): basedenot
                    |> pass64(n: if(valkind == 3) stateargval.value else basedenot): denot
                    |> membrane-kind(valkind): basekind
                    |> pass64(n: if(valkind == 3) 1 else basekind): dkind
                    |> at64(t: l.arglabelstarts, i: acur): labstart
                    |> at64(t: l.arglabelends, i: acur): labend
                    |> at64(t: l.argfieldstarts, i: acur): accessfstart
                    |> at64(t: l.argfieldends, i: acur): accessfend
                    |> at64(t: l.argfieldcounts, i: acur): accessfcount
                    |> access-base-denot(valkind, binddenot: introdenot): accessbase
                    |> access-field-span(valkind, span: accessfstart): accessstartout
                    |> access-field-span(valkind, span: accessfend): accessendout
                    |> access-field-count(valkind, count: accessfcount): accesscountout
                    |> at8(t: capfieldbase, i: caprowclamp): fbase
                    |> at8(t: capfieldcounts, i: caprowclamp): fcount
                    |> field-resolve(source, capfieldtext, lstart: labstart, lend: labend, base: fbase, count: fcount, f: 0, fieldnamestarts, fieldnameends): rowfield
                    |> darg-fit(dispfit, hasarg: rowhit): dargfit
                    |> copy-access-segments(owner: a.dargcount, sourceowner: argbase + @as(i64, @intCast(ai)), enabled: dargfit, sourcecount: l.argfieldsegmentcount, count: a.dargaccesssegmentcount, overflow: a.dargaccesssegmentoverflow, sourcearguments: l.argfieldsegmentarguments, sourceordinals: l.argfieldsegmentordinals, sourcestarts: l.argfieldsegmentstarts, sourceends: l.argfieldsegmentends, arguments: a.dargaccesssegmentarguments, ordinals: a.dargaccesssegmentordinals, starts: a.dargaccesssegmentstarts, ends: a.dargaccesssegmentends): segs
                    |> cap64(n: a.dargcount): da
                    |> captured {
                        dargcount: a.dargcount + dargfit,
                        dargaccesssegmentcount: segs.count,
                        dargaccesssegmentoverflow: segs.overflow,
                        dargaccesssegmentarguments: segs.arguments,
                        dargaccesssegmentordinals: segs.ordinals,
                        dargaccesssegmentstarts: segs.starts,
                        dargaccesssegmentends: segs.ends,
                        dargdispatch[@as(usize, @intCast(da))]: a.dargdispatch[@as(usize, @intCast(da))] * (1 - dargfit) + (a.dispatchcount) * dargfit,
                        dargfieldrows[@as(usize, @intCast(da))]: a.dargfieldrows[@as(usize, @intCast(da))] * (1 - dargfit) + rowfield * dargfit,
                        dargkinds[@as(usize, @intCast(da))]: a.dargkinds[@as(usize, @intCast(da))] * (1 - dargfit) + dkind * dargfit,
                        dargdenotations[@as(usize, @intCast(da))]: a.dargdenotations[@as(usize, @intCast(da))] * (1 - dargfit) + denot * dargfit,
                        dargaccessbasedenotations[@as(usize, @intCast(da))]: a.dargaccessbasedenotations[@as(usize, @intCast(da))] * (1 - dargfit) + accessbase * dargfit,
                        dargaccessfieldstarts[@as(usize, @intCast(da))]: a.dargaccessfieldstarts[@as(usize, @intCast(da))] * (1 - dargfit) + accessstartout * dargfit,
                        dargaccessfieldends[@as(usize, @intCast(da))]: a.dargaccessfieldends[@as(usize, @intCast(da))] * (1 - dargfit) + accessendout * dargfit,
                        dargaccessfieldcounts[@as(usize, @intCast(da))]: a.dargaccessfieldcounts[@as(usize, @intCast(da))] * (1 - dargfit) + accesscountout * dargfit
                    }
            |> cap64(n: a.dispatchcount): di
            |> cap64(n: a.outcomecount): oc
            |> cap64(n: a.bindcount): bi
            |> cap64(n: a.failurecount): fr
            |> captured {
                dispatchcount: a.dispatchcount + dispfit,
                outcomecount: a.outcomecount + outcomefit,
                bindcount: a.bindcount + bindfit,
                failurecount: a.failurecount + fail,
                dispatchnodes[@as(usize, @intCast(di))]: a.dispatchnodes[@as(usize, @intCast(di))] * (1 - dispfit) + ri * dispfit,
                dispatchcaps[@as(usize, @intCast(di))]: a.dispatchcaps[@as(usize, @intCast(di))] * (1 - dispfit) + caprow * dispfit,
                dispatchactivations[@as(usize, @intCast(di))]: a.dispatchactivations[@as(usize, @intCast(di))] * (1 - dispfit) + gen * dispfit,
                outcomenodes[@as(usize, @intCast(oc))]: a.outcomenodes[@as(usize, @intCast(oc))] * (1 - outcomefit) + ri * outcomefit,
                outcomeidentities[@as(usize, @intCast(oc))]: a.outcomeidentities[@as(usize, @intCast(oc))] * (1 - outcomefit) + outcomeidentity * outcomefit,
                outcomearms[@as(usize, @intCast(oc))]: a.outcomearms[@as(usize, @intCast(oc))] * (1 - outcomefit) + outcomearm * outcomefit,
                outcomedenotations[@as(usize, @intCast(oc))]: a.outcomedenotations[@as(usize, @intCast(oc))] * (1 - outcomefit) + rdenot * outcomefit,
                nodeselected[@as(usize, @intCast(ii))]: a.nodeselected[@as(usize, @intCast(ii))] * (1 - routefit) + routefit,
                producerarmplus[@as(usize, @intCast(ii))]: a.producerarmplus[@as(usize, @intCast(ii))] * (1 - outcomefit) + (outcomearm + 1) * outcomefit,
                bindnodes[@as(usize, @intCast(bi))]: a.bindnodes[@as(usize, @intCast(bi))] * (1 - bindfit) + ri * bindfit,
                bindnamestarts[@as(usize, @intCast(bi))]: a.bindnamestarts[@as(usize, @intCast(bi))] * (1 - bindfit) + alstart * bindfit,
                bindnameends[@as(usize, @intCast(bi))]: a.bindnameends[@as(usize, @intCast(bi))] * (1 - bindfit) + alend * bindfit,
                binddenotations[@as(usize, @intCast(bi))]: a.binddenotations[@as(usize, @intCast(bi))] * (1 - bindfit) + rdenot * bindfit,
                bindactivations[@as(usize, @intCast(bi))]: a.bindactivations[@as(usize, @intCast(bi))] * (1 - bindfit) + gen * bindfit,
                failurenodes[@as(usize, @intCast(fr))]: a.failurenodes[@as(usize, @intCast(fr))] * (1 - fail) + ri * fail,
                failureclasses[@as(usize, @intCast(fr))]: a.failureclasses[@as(usize, @intCast(fr))] * (1 - fail) + failclass * fail,
                failureactivations[@as(usize, @intCast(fr))]: a.failureactivations[@as(usize, @intCast(fr))] * (1 - fail) + gen * fail,
                faileditems[@as(usize, @intCast(itemcap))]: a.faileditems[@as(usize, @intCast(itemcap))] * (1 - fail) + fail,
                sx.cells,
                sx.storecounts,
                sx.seeded,
                sx.mutationcount,
                sx.mutationnodes,
                sx.mutationactivations,
                sx.mutationblocks,
                sx.mutationroots,
                sx.mutationordinals,
                sx.mutationdenotations
            }
    | captured r |> arm-write-schedule(mutationstart, source, m.activationcount, activationstart: startcount, m.activationarms, m.activationkeys, m.activationdenotations, r.outcomecount, r.outcomearms, writecount, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, writenodes, writeitems, writepathstarts, l.armcount, l.armitems, l.armkinds, l.armstarts, l.payloadstarts, l.payloadends, cellbases, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, r.cells, r.storecounts, r.seeded, r.mutationcount, r.mutationnodes, r.mutationactivations, r.mutationblocks, r.mutationroots, r.mutationordinals, r.mutationdenotations, r.failurecount, r.failurenodes, r.failureclasses, r.failureactivations): fw
        |> run-control-instances(mutationstart, source, m.activationcount, activationstart: startcount, m.activationarms, m.activationkeys, m.activationdenotations, r.outcomecount, r.outcomearms, r.outcomedenotations, l.armcount, l.armitems, l.armkinds, l.armstarts, l.kindstarts, l.namestarts, l.nameends, l.payloadstarts, l.payloadends, l.guardcount, l.guardarms, l.guardcmpopers, l.guardlefts, l.guardrights, l.forcount, l.forlinestarts, l.forloexprs, l.forhiexprs, writecount, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, writenodes, writeitems, writepathstarts, cellbases, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, fw.cells, fw.storecounts, fw.seeded, fw.mutationcount, fw.mutationnodes, fw.mutationactivations, fw.mutationblocks, fw.mutationroots, fw.mutationordinals, fw.mutationdenotations, l.armcontrolparents): ci
        |> append-control-print(ci.printarm, ci.printgo, controlfail: ci.fail, controlfailkey: ci.failkey, source, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, capfieldtext, fieldnamestarts, fieldnameends, l.nodecount, l.nodearms, l.nodeverbstarts, l.nodeverbends, l.argcount, l.argnodes, l.argvaluekinds, l.argvaluestarts, l.argvalueends, l.arglabelstarts, l.arglabelends, exprcount, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, ci.cells, cellbases, ci.seeded, ci.storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, r.dispatchcount, r.dispatchnodes, r.dispatchcaps, r.dispatchactivations, r.dargcount, r.dargdispatch, r.dargfieldrows, r.dargkinds, r.dargdenotations, r.dargaccessbasedenotations, r.dargaccessfieldstarts, r.dargaccessfieldends, r.dargaccessfieldcounts, fw.failurecount, fw.failurenodes, fw.failureclasses, fw.failureactivations): cp -> { cp.dispatchcount, cp.dispatchnodes, cp.dispatchcaps, cp.dispatchactivations, m.activationcount, m.activationnodes, m.activationeffects, m.activationordinals, m.activationkeys, m.activationarms, m.activationdenotations, m.activationtags, r.outcomecount, r.outcomenodes, r.outcomeidentities, r.outcomearms, r.outcomedenotations, cp.dargcount, cp.dargdispatch, cp.dargfieldrows, cp.dargkinds, cp.dargdenotations, cp.dargaccessbasedenotations, cp.dargaccessfieldstarts, cp.dargaccessfieldends, cp.dargaccessfieldcounts, r.dargaccesssegmentcount, r.dargaccesssegmentarguments, r.dargaccesssegmentordinals, r.dargaccesssegmentstarts, r.dargaccesssegmentends, r.dargaccesssegmentoverflow, r.bindcount, r.bindnodes, r.bindnamestarts, r.bindnameends, r.binddenotations, r.bindactivations, cp.failurecount, cp.failurenodes, cp.failureclasses, cp.failureactivations, ci.mutationcount, ci.mutationnodes, ci.mutationactivations, ci.mutationblocks, ci.mutationroots, ci.mutationordinals, ci.mutationdenotations, ci.cells, ci.storecounts, ci.seeded }


// Closed-batch evaluation: the whole delivery evidence record is admitted as
// one window with generation keys minted dense from zero. This is the control
// surface, not the streaming transport.
pub tor evaluate { source: string, mode: i64, captext: string, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, capfieldtext: string, fieldnamestarts: [8]i64, fieldnameends: [8]i64, receiptcount: i64, receiptnodes: [64]i64, receiptdenotations: [64]i64, receiptoutcomes: [64]i64, armoutcomes: [32]i64, deliverycount: i64, deliverynodes: [32]i64, deliveryeffects: [32]i64, deliveryordinals: [32]i64, deliverydenotations: [32]i64, deliverytags: [32]i64, armeffects: [32]i64, receiptactivations: [64]i64, staterootcount: i64 = 0, staterootnodes: [32]i64 = [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, staterootkinds: [32]i64 = [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, storecapacities: [32]i64 = [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, staterootfieldcounts: [32]i64 = [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, staterootseedexprs: [32]i64 = [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, exprcount: i64 = 0, expropers: [512]i64 = [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, exprlefts: [512]i64 = [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, exprrights: [512]i64 = [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, exprleafkinds: [512]i64 = [512]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, exprleafstarts: [512]i64 = [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, exprleafends: [512]i64 = [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, exprleafroots: [512]i64 = [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, exprleafslots: [512]i64 = [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, exprleafindexexprs: [512]i64 = [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, writecount: i64 = 0, writenodes: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeordinals: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeroots: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writepathkinds: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writepathslots: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeindexexprs: [64]i64 = [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, writerhsexprs: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeblocks: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeitems: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writepathstarts: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, seedrowcount: i64 = 0, seedrowcaptures: [128]i64 = [128]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, seedrowordinals: [128]i64 = [128]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, seedrowexprs: [128]i64 = [128]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 } } -> { dispatchcount: i64, dispatchnodes: [64]i64, dispatchcaps: [64]i64, dispatchactivations: [64]i64, activationcount: i64, activationnodes: [64]i64, activationeffects: [64]i64, activationordinals: [64]i64, activationkeys: [64]i64, activationarms: [64]i64, activationdenotations: [64]i64, activationtags: [64]i64, outcomecount: i64, outcomenodes: [64]i64, outcomeidentities: [64]i64, outcomearms: [64]i64, outcomedenotations: [64]i64, dargcount: i64, dargdispatch: [64]i64, dargfieldrows: [64]i64, dargkinds: [64]i64, dargdenotations: [64]i64, dargaccessbasedenotations: [64]i64, dargaccessfieldstarts: [64]i64, dargaccessfieldends: [64]i64, dargaccessfieldcounts: [64]i64, dargaccesssegmentcount: i64, dargaccesssegmentarguments: [64]i64, dargaccesssegmentordinals: [64]i64, dargaccesssegmentstarts: [64]i64, dargaccesssegmentends: [64]i64, dargaccesssegmentoverflow: i64, bindcount: i64, bindnodes: [64]i64, bindnamestarts: [64]i64, bindnameends: [64]i64, binddenotations: [64]i64, bindactivations: [64]i64, failurecount: i64, failurenodes: [64]i64, failureclasses: [64]i64, failureactivations: [64]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64 , cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64 }

evaluate = zero64(): z0
    |> zero32x(): z32in
    |> zeroc(): zcw
    |> evaluate-core(source, mode, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, capfieldtext, fieldnamestarts, fieldnameends, receiptcount, receiptnodes, receiptdenotations, receiptoutcomes, armoutcomes, deliverycount, deliverynodes, deliveryeffects, deliveryordinals, deliverydenotations, deliverytags, armeffects, receiptactivations, keybase: 0, startcount: 0, startnodes: z0, starteffects: z0, startordinals: z0, startkeys: z0, startarms: z0, startdenotations: z0, starttags: z0, continuityfail: 0, staterootcount, staterootnodes, staterootkinds, storecapacities, staterootfieldcounts, staterootseedexprs, exprcount, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, writecount, writenodes, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, startcells: zcw, startstorecounts: z32in, startseeded: z32in, writeitems, writepathstarts, startmutationcount: 0, startmutationnodes: z0, startmutationactivations: z0, startmutationblocks: z0, startmutationroots: z0, startmutationordinals: z0, startmutationdenotations: z0, seedrowcount, seedrowcaptures, seedrowordinals, seedrowexprs): r -> r

// Stream-cursor evaluation: one delivery window is admitted incrementally
// against the stream watermark and the prior activation evidence of one
// logical producer stream. Ordinal continuity is validated per window — every
// row must carry exactly the ordinal streamwatermark + row index — dense,
// monotonic, no duplicates, no reordering, continuous across window
// boundaries. A violating window is refused whole: exactly one failure row
// (lane-internal class 5, keyed -1, ordering evidence that cannot be
// reconciled), no activation minted, cursor not advanced, no reactivation.
// Generation keys mint from the stream-cursor base — one more than the
// maximum key the prior rows carry — never dense from the new window, so
// prior generations are never reminted. The terminal outcome receipt remains
// the sole stream-closure evidence; watermark advancement is transport-order
// evidence only and never routes closure. Activation rows in the output are
// cumulative: prior rows preserved unchanged followed by this window's
// minted rows.
pub tor evaluate-stream { source: string, mode: i64, captext: string, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, capfieldtext: string, fieldnamestarts: [8]i64, fieldnameends: [8]i64, receiptcount: i64, receiptnodes: [64]i64, receiptdenotations: [64]i64, receiptoutcomes: [64]i64, armoutcomes: [32]i64, prioractivationcount: i64, prioractivationnodes: [64]i64, prioractivationeffects: [64]i64, prioractivationordinals: [64]i64, prioractivationkeys: [64]i64, prioractivationarms: [64]i64, prioractivationdenotations: [64]i64, prioractivationtags: [64]i64, streamwatermark: i64, deliverycount: i64, deliverynodes: [32]i64, deliveryeffects: [32]i64, deliveryordinals: [32]i64, deliverydenotations: [32]i64, deliverytags: [32]i64, armeffects: [32]i64, receiptactivations: [64]i64, staterootcount: i64 = 0, staterootnodes: [32]i64 = [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, staterootkinds: [32]i64 = [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, storecapacities: [32]i64 = [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, staterootfieldcounts: [32]i64 = [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, staterootseedexprs: [32]i64 = [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, exprcount: i64 = 0, expropers: [512]i64 = [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, exprlefts: [512]i64 = [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, exprrights: [512]i64 = [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, exprleafkinds: [512]i64 = [512]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, exprleafstarts: [512]i64 = [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, exprleafends: [512]i64 = [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, exprleafroots: [512]i64 = [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, exprleafslots: [512]i64 = [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, exprleafindexexprs: [512]i64 = [512]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, writecount: i64 = 0, writenodes: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeordinals: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeroots: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writepathkinds: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writepathslots: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeindexexprs: [64]i64 = [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, writerhsexprs: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeblocks: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, priorcells: [4096]i64 = [4096]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, priorstorecounts: [32]i64 = [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, priorseeded: [32]i64 = [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeitems: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writepathstarts: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, startmutationcount: i64 = 0, startmutationnodes: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, startmutationactivations: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, startmutationblocks: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, startmutationroots: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, startmutationordinals: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, startmutationdenotations: [64]i64 = [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, seedrowcount: i64 = 0, seedrowcaptures: [128]i64 = [128]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, seedrowordinals: [128]i64 = [128]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, seedrowexprs: [128]i64 = [128]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 } } -> { dispatchcount: i64, dispatchnodes: [64]i64, dispatchcaps: [64]i64, dispatchactivations: [64]i64, activationcount: i64, activationnodes: [64]i64, activationeffects: [64]i64, activationordinals: [64]i64, activationkeys: [64]i64, activationarms: [64]i64, activationdenotations: [64]i64, activationtags: [64]i64, outcomecount: i64, outcomenodes: [64]i64, outcomeidentities: [64]i64, outcomearms: [64]i64, outcomedenotations: [64]i64, dargcount: i64, dargdispatch: [64]i64, dargfieldrows: [64]i64, dargkinds: [64]i64, dargdenotations: [64]i64, dargaccessbasedenotations: [64]i64, dargaccessfieldstarts: [64]i64, dargaccessfieldends: [64]i64, dargaccessfieldcounts: [64]i64, dargaccesssegmentcount: i64, dargaccesssegmentarguments: [64]i64, dargaccesssegmentordinals: [64]i64, dargaccesssegmentstarts: [64]i64, dargaccesssegmentends: [64]i64, dargaccesssegmentoverflow: i64, bindcount: i64, bindnodes: [64]i64, bindnamestarts: [64]i64, bindnameends: [64]i64, binddenotations: [64]i64, bindactivations: [64]i64, failurecount: i64, failurenodes: [64]i64, failureclasses: [64]i64, failureactivations: [64]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, streamwatermark: i64, nextgeneration: i64 , cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64 }

evaluate-stream = window-continuity-at(deliveryordinals, i: 0, deliverycount, streamwatermark): viol
    |> pos-fit(m: viol): continuityfail
    |> pass64(n: 1 - continuityfail): admit
    |> max-prior-key-walk(i: 0, priorcount: prioractivationcount, keys: prioractivationkeys, acc: -1): maxkey
    |> pass64(n: maxkey + 1): keybase
    |> evaluate-core(source, mode, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, capfieldtext, fieldnamestarts, fieldnameends, receiptcount, receiptnodes, receiptdenotations, receiptoutcomes, armoutcomes, deliverycount, deliverynodes, deliveryeffects, deliveryordinals, deliverydenotations, deliverytags, armeffects, receiptactivations, keybase, startcount: prioractivationcount, startnodes: prioractivationnodes, starteffects: prioractivationeffects, startordinals: prioractivationordinals, startkeys: prioractivationkeys, startarms: prioractivationarms, startdenotations: prioractivationdenotations, starttags: prioractivationtags, continuityfail, staterootcount, staterootnodes, staterootkinds, storecapacities, staterootfieldcounts, staterootseedexprs, exprcount, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, writecount, writenodes, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, startcells: priorcells, startstorecounts: priorstorecounts, startseeded: priorseeded, writeitems, writepathstarts, startmutationcount, startmutationnodes, startmutationactivations, startmutationblocks, startmutationroots, startmutationordinals, startmutationdenotations, seedrowcount, seedrowcaptures, seedrowordinals, seedrowexprs): core
    |> pass64(n: streamwatermark + deliverycount * admit): newwatermark
    |> pass64(n: keybase + core.activationcount - prioractivationcount): nextgen -> { core.dispatchcount, core.dispatchnodes, core.dispatchcaps, core.dispatchactivations, core.activationcount, core.activationnodes, core.activationeffects, core.activationordinals, core.activationkeys, core.activationarms, core.activationdenotations, core.activationtags, core.outcomecount, core.outcomenodes, core.outcomeidentities, core.outcomearms, core.outcomedenotations, core.dargcount, core.dargdispatch, core.dargfieldrows, core.dargkinds, core.dargdenotations, core.dargaccessbasedenotations, core.dargaccessfieldstarts, core.dargaccessfieldends, core.dargaccessfieldcounts, core.dargaccesssegmentcount, core.dargaccesssegmentarguments, core.dargaccesssegmentordinals, core.dargaccesssegmentstarts, core.dargaccesssegmentends, core.dargaccesssegmentoverflow, core.bindcount, core.bindnodes, core.bindnamestarts, core.bindnameends, core.binddenotations, core.bindactivations, core.failurecount, core.failurenodes, core.failureclasses, core.failureactivations, core.mutationcount, core.mutationnodes, core.mutationactivations, core.mutationblocks, core.mutationroots, core.mutationordinals, core.mutationdenotations, streamwatermark: newwatermark, nextgeneration: nextgen, core.cells, core.storecounts, core.seeded }

// ===== Lowering-join execution surface (L05 lane) =====
// Real source text drives mutations here: capture items are program-static
// introductions with no schedule node (lowering emits staterootnodes -2),
// and arm-introduced write blocks have no owning invocation node (writenodes
// -1). This slice seeds -2 roots before the instance scan and executes -1
// write rows per activation generation in delivery order, then per routed
// terminal outcome arm. Arm ownership of a write row is derived from
// lowering scan-order evidence the evaluator already holds internally:
// the write row's path span falls after the owning arm's line span inside
// the same item, and no later arm line of that item precedes it. Write row
// indices align with lowering's write table by construction — the evaluator
// re-lowers the same source — so hand-constructed rows with writenodes >= 0
// never enter this path.
//
// Slice boundaries: node-owned writes inside activations interleave with
// arm-owned writes only by the post-scan pass — programs mixing both shapes
// in one arm are nested-ordering pressure (L07 territory), not silent
// correctness. Failure inside an arm write stops the pass and emits one
// failure row keyed to the mutating generation with node -1 — honest
// absence, since no node instance exists.

// Producer of an arm with no invocation head node: the last armless
// schedule node of the arm's own item, same structural discipline as
// lowering's producer-walk. -1 when the item has no armless node.
tor arm-item-producer { item: i64, n: i64, nodecount: i64, nodeitems: [64]i64, nodearms: [64]i64 } -> i64
arm-item-producer = switch()
| [n < 0] -> -1
| default |> cap64(n): nc
    |> at64(t: nodeitems, i: nc): ni
    |> at64(t: nodearms, i: nc): na
    |> if(ni == item and na == -1)
        | then -> n
        | else |> arm-item-producer(item, n: n - 1, nodecount, nodeitems, nodearms): r -> r

// Full producer join: the arm head's continuation edge target when the arm
// has invocation nodes, otherwise the armless head of the arm's item.
tor arm-producer-full { arm: i64, nodecount: i64, nodearms: [64]i64, nodeedgefrom: [64]i64, armitems: [32]i64, nodeitems: [64]i64 } -> i64
arm-producer-full = arm-producer(arm, nodecount, nodearms, nodeedgefrom): h
    |> if(h >= 0)
        | then -> h
        | else |> cap32(n: arm): ac
            |> at32(t: armitems, i: ac): item
            |> pass64(n: if(arm < 0) -1 else item): itemout
            |> arm-item-producer(item: itemout, n: nodecount - 1, nodecount, nodeitems, nodearms): r -> r

// Scan-start seeding of program-static capture roots (staterootnodes -2).
// One mutation evidence row per seeded root: node -1 (no node exists —
// honest absence), activationless key -1, mutationblocks -1 marking
// introduction, ordinal 0. A seed expression failure emits one failure row
// and leaves the root unseeded; later reads then fail class 11 loudly.
tor seed-static-roots { source: string, staterootcount: i64, staterootnodes: [32]i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, staterootseedexprs: [32]i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64, startcells: [4096]i64, startstorecounts: [32]i64, startseeded: [32]i64, cellbases: [32]i64, startmutationcount: i64, startmutationnodes: [64]i64, startmutationactivations: [64]i64, startmutationblocks: [64]i64, startmutationroots: [64]i64, startmutationordinals: [64]i64, startmutationdenotations: [64]i64, seedrowcount: i64, seedrowcaptures: [128]i64, seedrowordinals: [128]i64, seedrowexprs: [128]i64 } -> { cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, seedfailurecount: i64, seedfailureclasses: [64]i64, seedfailureroots: [64]i64 }
seed-static-roots = zero64(): z0
    |> zero32x(): zfl
    |> capture { cells: startcells, storecounts: startstorecounts, seeded: startseeded, mutationcount: startmutationcount, mutationnodes: startmutationnodes, mutationactivations: startmutationactivations, mutationblocks: startmutationblocks, mutationroots: startmutationroots, mutationordinals: startmutationordinals, mutationdenotations: startmutationdenotations, seedfailurecount: 0[i64], seedfailureclasses: z0, seedfailureroots: z0, rootfails: zfl }
    ! as a |> for(0..128)
        ! each su |> pass64(n: @as(i64, @intCast(su))): s
            |> cap128(n: s): sc
            |> at128(t: seedrowcaptures, i: sc): owner
            |> at128(t: seedrowordinals, i: sc): ord
            |> at128(t: seedrowexprs, i: sc): xpr
            |> cap32d(n: owner): oc
            |> at32(t: staterootnodes, i: oc): intro
            |> at32(t: staterootkinds, i: oc): kind
            |> at32(t: cellbases, i: oc): base
            |> at32(t: a.seeded, i: oc): alreadyseeded
            |> pass64(n: if(s < seedrowcount and owner >= 0 and owner < 32 and intro == -2 and kind == 1 and alreadyseeded == 0) 1 else 0): hit
            |> eval-expr(row: xpr, depth: 0, source, a.cells, cellbases, a.seeded, a.storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs): seedev
            |> pass64(n: if(hit == 1 and seedev.fail == 0) 1 else 0): writefit
            |> pass64(n: if(hit == 1 and seedev.fail != 0) 1 else 0): failfit
            |> pass64(n: base + ord): slot
            |> capc(n: slot): slotc
            |> cap64(n: a.mutationcount): mc
            |> cap64(n: a.seedfailurecount): fc
            |> at32(t: a.rootfails, i: oc): curfail
            |> pass64(n: curfail + failfit): newfail
            |> pass64(n: s + 1): snext
            |> cap128(n: snext): snc
            |> at128(t: seedrowcaptures, i: snc): nextowner
            |> pass64(n: if(snext >= seedrowcount or nextowner != owner) 1 else 0): lastrow
            |> pass64(n: if(hit == 1 and lastrow == 1 and newfail == 0) 1 else 0): rootfit
            |> captured {
                cells[@as(usize, @intCast(slotc))]: a.cells[@as(usize, @intCast(slotc))] * (1 - writefit) + seedev.value * writefit,
                seeded[@as(usize, @intCast(oc))]: a.seeded[@as(usize, @intCast(oc))] * (1 - rootfit) + rootfit,
                a.storecounts,
                rootfails[@as(usize, @intCast(oc))]: newfail,
                mutationcount: a.mutationcount + writefit,
                mutationnodes[@as(usize, @intCast(mc))]: a.mutationnodes[@as(usize, @intCast(mc))] * (1 - writefit) + -1 * writefit,
                mutationactivations[@as(usize, @intCast(mc))]: a.mutationactivations[@as(usize, @intCast(mc))] * (1 - writefit) + -1 * writefit,
                mutationblocks[@as(usize, @intCast(mc))]: a.mutationblocks[@as(usize, @intCast(mc))] * (1 - writefit) + -1 * writefit,
                mutationroots[@as(usize, @intCast(mc))]: a.mutationroots[@as(usize, @intCast(mc))] * (1 - writefit) + owner * writefit,
                mutationordinals[@as(usize, @intCast(mc))]: a.mutationordinals[@as(usize, @intCast(mc))] * (1 - writefit) + ord * writefit,
                mutationdenotations[@as(usize, @intCast(mc))]: a.mutationdenotations[@as(usize, @intCast(mc))] * (1 - writefit) + seedev.value * writefit,
                seedfailurecount: a.seedfailurecount + failfit,
                seedfailureclasses[@as(usize, @intCast(fc))]: a.seedfailureclasses[@as(usize, @intCast(fc))] * (1 - failfit) + seedev.fail * failfit,
                seedfailureroots[@as(usize, @intCast(fc))]: a.seedfailureroots[@as(usize, @intCast(fc))] * (1 - failfit) + owner * failfit
            }
    | captured sr |> capture { sr.cells, sr.storecounts, sr.seeded, sr.mutationcount, sr.mutationnodes, sr.mutationactivations, sr.mutationblocks, sr.mutationroots, sr.mutationordinals, sr.mutationdenotations, sr.seedfailurecount, sr.seedfailureclasses, sr.seedfailureroots, sr.rootfails }
        ! as b |> for(0..32)
            ! each ru |> pass64(n: @as(i64, @intCast(ru))): r
                |> cap32d(n: r): rc
                |> at32(t: staterootnodes, i: rc): intro
                |> at32(t: staterootkinds, i: rc): kind
                |> at32(t: b.seeded, i: rc): alreadyseeded
                |> pass64(n: if(r < staterootcount and intro == -2 and kind == 2 and alreadyseeded == 0) 1 else 0): storehit
                |> captured {
                    b.cells,
                    b.storecounts,
                    seeded[@as(usize, @intCast(rc))]: b.seeded[@as(usize, @intCast(rc))] * (1 - storehit) + storehit,
                    b.mutationcount, b.mutationnodes, b.mutationactivations, b.mutationblocks, b.mutationroots, b.mutationordinals, b.mutationdenotations,
                    b.seedfailurecount, b.seedfailureclasses, b.seedfailureroots, b.rootfails
                }
        | captured r -> { r.cells, r.storecounts, r.seeded, r.mutationcount, r.mutationnodes, r.mutationactivations, r.mutationblocks, r.mutationroots, r.mutationordinals, r.mutationdenotations, r.seedfailurecount, r.seedfailureclasses, r.seedfailureroots }

// Arm ownership of one lowering write row, derived by scan order: the write
// belongs to the arm of the same item whose line span is the latest arm
// line still preceding the write's path span. -1 means freestanding.
tor write-arm-walk { witem: i64, wpstart: i64, a: i64, best: i64, armcount: i64, armitems: [32]i64, armkinds: [32]i64, armstarts: [32]i64 } -> i64
write-arm-walk = switch()
| [a >= armcount or a >= 32] -> best
| default |> cap32(n: a): ac
    |> at32(t: armitems, i: ac): aitem
    |> at32(t: armstarts, i: ac): astart
    |> pass64(n: if(aitem == witem and astart >= 0 and astart < wpstart) a else best): next
    |> write-arm-walk(witem, wpstart, a: a + 1, best: next, armcount, armitems, armkinds, armstarts): r -> r

// Execute all write blocks of one arm at one generation key, in scan order.
// write rows are walk-filtered by derived ownership; each hit executes its
// whole block atomically through the same read/apply split node-owned
// writes use, with ri -1 because no node instance exists.
tor exec-arm-write-walk { w: i64, arm: i64, gen: i64, source: string, fail: i64, writecount: i64, writeordinals: [64]i64, writeroots: [64]i64, writepathkinds: [64]i64, writepathslots: [64]i64, writeindexexprs: [64]i64, writerhsexprs: [64]i64, writeblocks: [64]i64, writenodes: [64]i64, writeitems: [64]i64, writepathstarts: [64]i64, armcount: i64, armitems: [32]i64, armkinds: [32]i64, armstarts: [32]i64, cellbases: [32]i64, staterootcount: i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64, cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, bind1start: i64, bind1end: i64, bind1value: i64, bind2start: i64, bind2end: i64, bind2value: i64, mutationstart: i64 } -> { endw: i64, cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, fail: i64 }
exec-arm-write-walk = cap64(n: w): wc
    |> at64(t: writenodes, i: wc): wnode
    |> at64(t: writeitems, i: wc): witem
    |> at64(t: writepathstarts, i: wc): wpstart
    |> at64(t: writeblocks, i: wc): wblock
    |> write-arm-walk(witem, wpstart, a: 0, best: -1, armcount, armitems, armkinds, armstarts): warm
    |> pass64(n: if(w >= writecount or w >= 64 or fail != 0) 1 else 0): done
    |> pass64(n: if(wnode == -1 and warm == arm) 1 else 0): hit
    |> if(done == 1)
        | then -> { endw: w, cells, storecounts, seeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations, fail }
        | else |> if(hit == 0)
            | then |> exec-arm-write-walk(mutationstart, w: w + 1, arm, gen, source, fail, writecount, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, writenodes, writeitems, writepathstarts, armcount, armitems, armkinds, armstarts, cellbases, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, cells, storecounts, seeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations, bind1start, bind1end, bind1value, bind2start, bind2end, bind2value): out -> out
            | else |> zero8x(): z8
                |> read-block(w, block: wblock, ri: -1, position: 0, fail: 0, stagevalues: z8, stagetargets: z8, stageinserts: z8, stageroots: z8, stageordinals: z8, stagerowidx: z8, writecount, writenodes, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, source, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, bind1start, bind1end, bind1value, bind2start, bind2end, bind2value): rb
                |> if(rb.fail != 0)
                    | then -> { endw: rb.endrow, cells, storecounts, seeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations, rb.fail }
                    | else |> apply-block(mutationstart, i: 0, rb.count, ri: -1, gen, block: wblock, rb.stagevalues, rb.stagetargets, rb.stageinserts, rb.stageroots, rb.stageordinals, rb.stagerowidx, cells, storecounts, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations): ap
                        |> exec-arm-write-walk(mutationstart, w: rb.endrow, arm, gen, source, fail, writecount, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, writenodes, writeitems, writepathstarts, armcount, armitems, armkinds, armstarts, cellbases, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, ap.cells, ap.storecounts, seeded, ap.mutationcount, ap.mutationnodes, ap.mutationactivations, ap.mutationblocks, ap.mutationroots, ap.mutationordinals, ap.mutationdenotations, bind1start, bind1end, bind1value, bind2start, bind2end, bind2value): out -> out

// Control-arm indentation and lexical scope rows. Ownership is derived from
// the lowering line/marker spans, never from item ordinals: a nested control
// scope ends at the next arm whose marker indentation returns to or outside
// the parent control arm's indentation.
tor arm-indent-at { arm: i64, armstarts: [32]i64, kindstarts: [32]i64 } -> i64
arm-indent-at = cap32(n: arm): ac
    |> at32(t: armstarts, i: ac): astart
    |> at32(t: kindstarts, i: ac): kstart
    |> pass64(n: kstart - astart): indent -> indent

tor arm-scope-end-walk { parentindent: i64, row: i64, armcount: i64, armstarts: [32]i64, kindstarts: [32]i64 } -> i64
arm-scope-end-walk = switch()
| [row >= armcount or row >= 32] -> armcount
| default |> arm-indent-at(arm: row, armstarts, kindstarts): indent
    |> if(indent <= parentindent)
        | then -> row
        | else |> arm-scope-end-walk(parentindent, row: row + 1, armcount, armstarts, kindstarts): r -> r

// Ancestry membership over lowering-owned control-parent rows. The evaluator
// consumes the structural edge; it does not re-derive lexical nesting from
// indentation or scan position. Depth is fixed-width evidence protection.
tor arm-ancestor-hit { target: i64, row: i64, depth: i64, armcontrolparents: [32]i64 } -> i64
arm-ancestor-hit = switch()
| [row < 0 or row >= 32 or depth > 32] -> 0
| [row == target] -> 1
| default |> cap32(n: row): rc
    |> at32(t: armcontrolparents, i: rc): parent
    |> arm-ancestor-hit(target, row: parent, depth: depth + 1, armcontrolparents): r -> r

tor arm-in-scope { parentarm: i64, candidate: i64, armcount: i64, armcontrolparents: [32]i64 } -> i64
arm-in-scope = arm-ancestor-hit(target: parentarm, row: candidate, depth: 0, armcontrolparents): hit
    |> pass64(n: if(candidate > parentarm and candidate < armcount and hit == 1) 1 else 0): out -> out

// Direct body membership for one control arm. Guards/default rows nested
// beneath a deeper control are not flattened into the enclosing body: nested
// loops own their expansion recursively in lexical completion order.
tor arm-direct-child { parentarm: i64, candidate: i64, armcount: i64, armcontrolparents: [32]i64 } -> i64
arm-direct-child = switch()
| [candidate <= parentarm or candidate >= armcount or candidate >= 32 or parentarm < 0] -> 0
| default |> cap32(n: candidate): rc
    |> at32(t: armcontrolparents, i: rc): parent
    |> pass64(n: if(parent == parentarm) 1 else 0): out -> out

// Direct-child evidence for one control parent. The first row after the
// parent is a child only when lowering's parent edge says so; kind selection
// then scans direct children in written order.
tor first-scope-arm-walk { parentarm: i64, row: i64, armcount: i64, armcontrolparents: [32]i64 } -> i64
first-scope-arm-walk = switch()
| [row >= armcount or row >= 32] -> -1
| default |> cap32(n: row): rc
    |> at32(t: armcontrolparents, i: rc): parent
    |> if(parent == parentarm)
        | then -> row
        | else -> -1

tor child-arm-for-kind { parentarm: i64, kind: i64, armcount: i64, armkinds: [32]i64, armcontrolparents: [32]i64 } -> i64
child-arm-for-kind = first-scope-arm-walk(parentarm, row: parentarm + 1, armcount, armcontrolparents): firstchild
    |> if(firstchild < 0)
        | then -> -1
        | else |> child-arm-kind-walk(parentarm, kind, row: firstchild, armcount, armkinds, armcontrolparents): hit -> hit

tor child-arm-kind-walk { parentarm: i64, kind: i64, row: i64, armcount: i64, armkinds: [32]i64, armcontrolparents: [32]i64 } -> i64
child-arm-kind-walk = switch()
| [row >= armcount or row >= 32] -> -1
| default |> cap32(n: row): rc
    |> at32(t: armcontrolparents, i: rc): parent
    |> at32(t: armkinds, i: rc): rowkind
    |> if(parent == parentarm and rowkind == kind)
        | then -> row
        | else |> child-arm-kind-walk(parentarm, kind, row: row + 1, armcount, armkinds, armcontrolparents): r -> r

tor for-row-at-arm { parentarm: i64, row: i64, forcount: i64, forlinestarts: [16]i64, armstarts: [32]i64 } -> i64
for-row-at-arm = switch()
| [parentarm < 0 or row >= forcount or row >= 16] -> -1
| default |> cap16(n: row): fc
    |> at16(t: forlinestarts, i: fc): fstart
    |> cap32(n: parentarm): ac
    |> at32(t: armstarts, i: ac): astart
    |> if(fstart == astart)
        | then -> row
        | else |> for-row-at-arm(parentarm, row: row + 1, forcount, forlinestarts, armstarts): r -> r

tor cmp-values { op: i64, a: i64, b: i64 } -> i64
cmp-values = switch()
| [op == 1 and a == b] -> 1
| [op == 2 and a > b] -> 1
| [op == 3 and a < b] -> 1
| default -> 0

tor default-arm-hit { source: string, arm: i64, armkinds: [32]i64, namestarts: [32]i64, nameends: [32]i64 } -> i64
default-arm-hit = cap32(n: arm): ac
    |> at32(t: armkinds, i: ac): kind
    |> at32(t: namestarts, i: ac): start
    |> at32(t: nameends, i: ac): end
    |> pass64(n: if(kind == 2 and end - start == 7 and source[@intCast(start)] == 100 and source[@intCast(start + 1)] == 101 and source[@intCast(start + 2)] == 102 and source[@intCast(start + 3)] == 97 and source[@intCast(start + 4)] == 117 and source[@intCast(start + 5)] == 108 and source[@intCast(start + 6)] == 116) 1 else 0): hit -> hit

tor take-failure { current: i64, newfail: i64 } -> i64
take-failure = switch()
| [current != 0] -> current
| default -> newfail

tor valid-itercount { count: i64 } -> i64
valid-itercount = switch()
| [count >= 0 and count <= 65536] -> 1
| default -> 0

tor enabled-row { enabled: i64, row: i64 } -> i64
enabled-row -> row * enabled + -1 * (1 - enabled)

// Execute one evaluator-owned switch control body. Guard rows are scanned in
// lowering written order; the first true guard owns the write execution, and
// the default arm runs only when no guard selected. `enablefit` is a pure
// suppression edge for iterations after an earlier control failure.
tor exec-control-switch { enablefit: i64, parentarm: i64, gen: i64, source: string, armcount: i64, armitems: [32]i64, armkinds: [32]i64, armstarts: [32]i64, kindstarts: [32]i64, namestarts: [32]i64, nameends: [32]i64, guardcount: i64, guardarms: [32]i64, guardcmpopers: [32]i64, guardlefts: [32]i64, guardrights: [32]i64, writecount: i64, writeordinals: [64]i64, writeroots: [64]i64, writepathkinds: [64]i64, writepathslots: [64]i64, writeindexexprs: [64]i64, writerhsexprs: [64]i64, writeblocks: [64]i64, writenodes: [64]i64, writeitems: [64]i64, writepathstarts: [64]i64, cellbases: [32]i64, staterootcount: i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64, cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, bind1start: i64, bind1end: i64, bind1value: i64, bind2start: i64, bind2end: i64, bind2value: i64, armcontrolparents: [32]i64, mutationstart: i64 } -> { cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, fail: i64, selected: i64 }
exec-control-switch = capture { cells, storecounts, seeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations, fail: 0[i64], selected: 0[i64] }
    ! as a |> for(0..@as(usize, @intCast(guardcount)))
        ! each gu |> cap32(n: @as(i64, @intCast(gu))): gi
            |> at32(t: guardarms, i: gi): guardarm
            |> at32(t: guardcmpopers, i: gi): cmpop
            |> at32(t: guardlefts, i: gi): rawleft
            |> at32(t: guardrights, i: gi): rawright
            |> arm-direct-child(parentarm, candidate: guardarm, armcount, armcontrolparents): inscope
            |> pass64(n: if(a.fail == 0) 1 else 0): nofail
            |> pass64(n: enablefit * inscope * (1 - a.selected) * nofail): active
            |> enabled-row(enabled: active, row: rawleft): leftrow
            |> enabled-row(enabled: active, row: rawright): rightrow
            |> eval-expr-bound(row: leftrow, depth: 0, source, a.cells, cellbases, a.seeded, a.storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, bind1start, bind1end, bind1value, bind2start, bind2end, bind2value): lev
            |> eval-expr-bound(row: rightrow, depth: 0, source, a.cells, cellbases, a.seeded, a.storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, bind1start, bind1end, bind1value, bind2start, bind2end, bind2value): rev
            |> pass64(n: if(lev.fail != 0) lev.fail else rev.fail): exprfailraw
            |> pass64(n: exprfailraw * active): exprfail
            |> pass64(n: if(exprfail == 0) 1 else 0): exprclean
            |> cmp-values(op: cmpop, a: lev.value, b: rev.value): cmphit
            |> pass64(n: active * cmphit * exprclean): truth
            |> exec-gated(mutationstart, gofit: truth, arm: guardarm, gen, source, writecount, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, writenodes, writeitems, writepathstarts, armcount, armitems, armkinds, armstarts, cellbases, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, a.cells, a.storecounts, a.seeded, a.mutationcount, a.mutationnodes, a.mutationactivations, a.mutationblocks, a.mutationroots, a.mutationordinals, a.mutationdenotations, bind1start, bind1end, bind1value, bind2start, bind2end, bind2value): ew
            |> pass64(n: if(exprfail != 0) exprfail else ew.fail): newfail
            |> take-failure(current: a.fail, newfail): nextfail
            |> captured {
                ew.cells, ew.storecounts, ew.seeded,
                ew.mutationcount, ew.mutationnodes, ew.mutationactivations, ew.mutationblocks, ew.mutationroots, ew.mutationordinals, ew.mutationdenotations,
                fail: nextfail,
                selected: a.selected + truth
            }
    | captured g
        |> capture { g.cells, g.storecounts, g.seeded, g.mutationcount, g.mutationnodes, g.mutationactivations, g.mutationblocks, g.mutationroots, g.mutationordinals, g.mutationdenotations, g.fail, g.selected }
        ! as d |> for(0..@as(usize, @intCast(armcount)))
            ! each au |> cap32(n: @as(i64, @intCast(au))): row
                |> arm-direct-child(parentarm, candidate: row, armcount, armcontrolparents): inscope
                |> default-arm-hit(source, arm: row, armkinds, namestarts, nameends): defhit
                |> pass64(n: if(d.fail == 0) 1 else 0): nofail
                |> pass64(n: enablefit * inscope * defhit * (1 - d.selected) * nofail): active
                |> exec-gated(mutationstart, gofit: active, arm: row, gen, source, writecount, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, writenodes, writeitems, writepathstarts, armcount, armitems, armkinds, armstarts, cellbases, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, d.cells, d.storecounts, d.seeded, d.mutationcount, d.mutationnodes, d.mutationactivations, d.mutationblocks, d.mutationroots, d.mutationordinals, d.mutationdenotations, bind1start, bind1end, bind1value, bind2start, bind2end, bind2value): ew
                |> take-failure(current: d.fail, newfail: ew.fail): nextfail
                |> captured {
                    ew.cells, ew.storecounts, ew.seeded,
                    ew.mutationcount, ew.mutationnodes, ew.mutationactivations, ew.mutationblocks, ew.mutationroots, ew.mutationordinals, ew.mutationdenotations,
                    fail: nextfail,
                    selected: d.selected + active
                }
        | captured r -> r

// Execute one arm-bodied bounded for control. Iteration instances expand in
// ascending half-open range order; every `each` body completes before the
// next iteration, and the loop `done` body runs once after the final scan
// instance. The loop payload is bound only inside `each`, not inside `done`.
tor exec-control-loop { enablefit: i64, parentarm: i64, forrow: i64, gen: i64, source: string, armcount: i64, armitems: [32]i64, armkinds: [32]i64, armstarts: [32]i64, kindstarts: [32]i64, namestarts: [32]i64, nameends: [32]i64, payloadstarts: [32]i64, payloadends: [32]i64, guardcount: i64, guardarms: [32]i64, guardcmpopers: [32]i64, guardlefts: [32]i64, guardrights: [32]i64, forcount: i64, forlinestarts: [16]i64, forloexprs: [16]i64, forhiexprs: [16]i64, writecount: i64, writeordinals: [64]i64, writeroots: [64]i64, writepathkinds: [64]i64, writepathslots: [64]i64, writeindexexprs: [64]i64, writerhsexprs: [64]i64, writeblocks: [64]i64, writenodes: [64]i64, writeitems: [64]i64, writepathstarts: [64]i64, cellbases: [32]i64, staterootcount: i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64, cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, bind1start: i64, bind1end: i64, bind1value: i64, armcontrolparents: [32]i64, mutationstart: i64 } -> { cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, fail: i64, donearm: i64 }
exec-control-loop = child-arm-for-kind(parentarm, kind: 3, armcount, armkinds, armcontrolparents): eacharm
    |> child-arm-for-kind(parentarm, kind: 2, armcount, armkinds, armcontrolparents): donearm
    |> cap16(n: forrow): fc
    |> at16(t: forloexprs, i: fc): rawlo
    |> at16(t: forhiexprs, i: fc): rawhi
    |> pass64(n: if(forrow >= 0 and eacharm >= 0 and donearm >= 0) 1 else 0): shapefit
    |> pass64(n: enablefit * shapefit): active
    |> enabled-row(enabled: active, row: rawlo): lorow
    |> enabled-row(enabled: active, row: rawhi): hirow
    |> eval-expr-bound(row: lorow, depth: 0, source, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, bind1start, bind1end, bind1value, bind2start: -1, bind2end: -1, bind2value: 0): loev
    |> eval-expr-bound(row: hirow, depth: 0, source, cells, cellbases, seeded, storecounts, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, bind1start, bind1end, bind1value, bind2start: -1, bind2end: -1, bind2value: 0): hiev
    |> pass64(n: hiev.value - loev.value): rawcount
    |> valid-itercount(count: rawcount): countvalid
    |> pass64(n: rawcount * countvalid): itercount
    |> pass64(n: if(loev.fail != 0) loev.fail else hiev.fail): boundfail0
    |> pass64(n: if(boundfail0 != 0) boundfail0 else (1 - countvalid) * 12): boundfailraw
    |> pass64(n: boundfailraw * active): boundfail
    |> cap32(n: eacharm): eachc
    |> at32(t: payloadstarts, i: eachc): loopnamestart
    |> at32(t: payloadends, i: eachc): loopnameend
    |> capture { cells, storecounts, seeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations, fail: boundfail }
    ! as a |> for(0..@as(usize, @intCast(itercount)))
        ! each iu |> pass64(n: @as(i64, @intCast(iu))): iter
            |> pass64(n: loev.value + iter): loopvalue
            |> pass64(n: if(a.fail == 0) active else 0): iterenable
            |> exec-control-switch(mutationstart, enablefit: iterenable, parentarm: eacharm, gen, source, armcount, armitems, armkinds, armstarts, kindstarts, namestarts, nameends, guardcount, guardarms, guardcmpopers, guardlefts, guardrights, writecount, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, writenodes, writeitems, writepathstarts, cellbases, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, a.cells, a.storecounts, a.seeded, a.mutationcount, a.mutationnodes, a.mutationactivations, a.mutationblocks, a.mutationroots, a.mutationordinals, a.mutationdenotations, bind1start, bind1end, bind1value, bind2start: loopnamestart, bind2end: loopnameend, bind2value: loopvalue, armcontrolparents): sw
            |> take-failure(current: a.fail, newfail: sw.fail): nextfail
            |> captured {
                sw.cells, sw.storecounts, sw.seeded,
                sw.mutationcount, sw.mutationnodes, sw.mutationactivations, sw.mutationblocks, sw.mutationroots, sw.mutationordinals, sw.mutationdenotations,
                fail: nextfail
            }
    | captured lr
        |> pass64(n: if(lr.fail == 0) active else 0): doneenable
        |> exec-control-switch(mutationstart, enablefit: doneenable, parentarm: donearm, gen, source, armcount, armitems, armkinds, armstarts, kindstarts, namestarts, nameends, guardcount, guardarms, guardcmpopers, guardlefts, guardrights, writecount, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, writenodes, writeitems, writepathstarts, cellbases, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, lr.cells, lr.storecounts, lr.seeded, lr.mutationcount, lr.mutationnodes, lr.mutationactivations, lr.mutationblocks, lr.mutationroots, lr.mutationordinals, lr.mutationdenotations, bind1start, bind1end, bind1value, bind2start: -1, bind2end: -1, bind2value: 0, armcontrolparents): donesw
        |> take-failure(current: lr.fail, newfail: donesw.fail): postdonefail
        |> for-row-at-arm(parentarm: donearm, row: 0, forcount, forlinestarts, armstarts): nestedforrow
        |> pass64(n: if(postdonefail == 0 and nestedforrow >= 0) active else 0): nestedenable
        |> if(nestedforrow >= 0)
            | then |> exec-control-loop(mutationstart, enablefit: nestedenable, parentarm: donearm, forrow: nestedforrow, gen, source, armcount, armitems, armkinds, armstarts, kindstarts, namestarts, nameends, payloadstarts, payloadends, guardcount, guardarms, guardcmpopers, guardlefts, guardrights, forcount, forlinestarts, forloexprs, forhiexprs, writecount, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, writenodes, writeitems, writepathstarts, cellbases, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, donesw.cells, donesw.storecounts, donesw.seeded, donesw.mutationcount, donesw.mutationnodes, donesw.mutationactivations, donesw.mutationblocks, donesw.mutationroots, donesw.mutationordinals, donesw.mutationdenotations, bind1start, bind1end, bind1value, armcontrolparents): nestedcl
                |> take-failure(current: postdonefail, newfail: nestedcl.fail): finalfail
                |> pass64(n: finalfail): ff -> { nestedcl.cells, nestedcl.storecounts, nestedcl.seeded, nestedcl.mutationcount, nestedcl.mutationnodes, nestedcl.mutationactivations, nestedcl.mutationblocks, nestedcl.mutationroots, nestedcl.mutationordinals, nestedcl.mutationdenotations, fail: ff, nestedcl.donearm }
            | else |> pass64(n: postdonefail): ff -> { donesw.cells, donesw.storecounts, donesw.seeded, donesw.mutationcount, donesw.mutationnodes, donesw.mutationactivations, donesw.mutationblocks, donesw.mutationroots, donesw.mutationordinals, donesw.mutationdenotations, fail: ff, donearm }

// Post-scan arm-write schedule: effect-arm writes execute once per
// activation generation in delivery order; terminal outcome-arm writes
// execute once, activationless, when their outcome routed in the scan.
// One failure anywhere stops the rest of the pass and emits one failure
// row keyed to the mutating generation with node -1.
tor arm-write-schedule { source: string, activationcount: i64, activationstart: i64, activationarms: [64]i64, activationkeys: [64]i64, activationdenotations: [64]i64, outcomecount: i64, outcomearms: [64]i64, writecount: i64, writeordinals: [64]i64, writeroots: [64]i64, writepathkinds: [64]i64, writepathslots: [64]i64, writeindexexprs: [64]i64, writerhsexprs: [64]i64, writeblocks: [64]i64, writenodes: [64]i64, writeitems: [64]i64, writepathstarts: [64]i64, armcount: i64, armitems: [32]i64, armkinds: [32]i64, armstarts: [32]i64, payloadstarts: [32]i64, payloadends: [32]i64, cellbases: [32]i64, staterootcount: i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64, cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, failurecount: i64, failurenodes: [64]i64, failureclasses: [64]i64, failureactivations: [64]i64, mutationstart: i64 } -> { mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, failurecount: i64, failurenodes: [64]i64, failureclasses: [64]i64, failureactivations: [64]i64 , cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64 }
arm-write-schedule = pass64(n: activationcount + 32): loopbound
    |> capture { cells, storecounts, seeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations, failurecount, failurenodes, failureclasses, failureactivations, stopfail: 0[i64] }
    ! as a |> for(0..@as(usize, @intCast(loopbound)))
        ! each au |> pass64(n: @as(i64, @intCast(au))): ai
            |> pass64(n: ai - activationcount): armrow
            |> pass64(n: if(ai < activationcount) 1 else 0): iseffect
            |> cap64(n: ai): aic
            |> at64(t: activationarms, i: aic): effarm
            |> at64(t: activationkeys, i: aic): effkey
            |> at64(t: activationdenotations, i: aic): effpayload
            |> cap32(n: effarm): effarmc
            |> at32(t: payloadstarts, i: effarmc): effpayloadstart
            |> at32(t: payloadends, i: effarmc): effpayloadend
            |> cap32(n: armrow): armrowc
            |> at32(t: armkinds, i: armrowc): rowkind
            |> outcome-routed-walk(arm: armrow, o: 0, outcomecount, outcomearms): routed
            |> pass64(n: if(iseffect == 1) effarm else armrow): selarm
            |> pass64(n: if(iseffect == 1) effkey else -1): selkey
            |> pass64(n: if(iseffect == 1) effpayloadstart else -1): selpayloadstart
            |> pass64(n: if(iseffect == 1) effpayloadend else -1): selpayloadend
            |> pass64(n: if(iseffect == 1) effpayload else 0): selpayload
            |> pass64(n: if(armrow < armcount and rowkind == 0 and routed == 1) 1 else 0): termfit
            |> pass64(n: if(iseffect == 1) 1 else termfit): runfit
            |> pass64(n: if(a.stopfail == 0) 1 else 0): stopinv
            |> pass64(n: if(ai >= activationstart) 1 else 0): livefit
            |> pass64(n: runfit * livefit * stopinv): gofit
            |> exec-gated(mutationstart, gofit, arm: selarm, gen: selkey, source, writecount, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, writenodes, writeitems, writepathstarts, armcount, armitems, armkinds, armstarts, cellbases, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, a.cells, a.storecounts, a.seeded, a.mutationcount, a.mutationnodes, a.mutationactivations, a.mutationblocks, a.mutationroots, a.mutationordinals, a.mutationdenotations, bind1start: selpayloadstart, bind1end: selpayloadend, bind1value: selpayload, bind2start: -1, bind2end: -1, bind2value: 0): ew
            |> pass64(n: if(a.stopfail == 0 and ew.fail != 0) 1 else 0): newfail
            |> cap64(n: a.failurecount): fr
            |> captured {
                ew.cells, ew.storecounts, ew.seeded,
                ew.mutationcount, ew.mutationnodes, ew.mutationactivations, ew.mutationblocks, ew.mutationroots, ew.mutationordinals, ew.mutationdenotations,
                failurecount: a.failurecount + newfail,
                failurenodes[@as(usize, @intCast(fr))]: a.failurenodes[@as(usize, @intCast(fr))] * (1 - newfail) + -1 * newfail,
                failureclasses[@as(usize, @intCast(fr))]: a.failureclasses[@as(usize, @intCast(fr))] * (1 - newfail) + ew.fail * newfail,
                failureactivations[@as(usize, @intCast(fr))]: a.failureactivations[@as(usize, @intCast(fr))] * (1 - newfail) + selkey * newfail,
                stopfail: if(ew.fail != 0) ew.fail else a.stopfail
            }
    | captured r -> { r.mutationcount, r.mutationnodes, r.mutationactivations, r.mutationblocks, r.mutationroots, r.mutationordinals, r.mutationdenotations, r.failurecount, r.failurenodes, r.failureclasses, r.failureactivations, r.cells, r.storecounts, r.seeded }

// Outcome-routed evidence scan: 1 when any outcome evidence row in the scan
// record carries this arm — the terminal outcome genuinely routed.
tor outcome-routed-walk { arm: i64, o: i64, outcomecount: i64, outcomearms: [64]i64 } -> i64
outcome-routed-walk = switch()
| [o >= outcomecount or o >= 64] -> 0
| default |> cap64(n: o): oc
    |> at64(t: outcomearms, i: oc): oa
    |> if(oa == arm)
        | then -> 1
        | else |> outcome-routed-walk(arm, o: o + 1, outcomecount, outcomearms): r -> r

// Gated write execution: gofit 0 is a pure passthrough so non-matching
// iterations of the schedule loop mutate nothing.
tor exec-gated { gofit: i64, arm: i64, gen: i64, source: string, writecount: i64, writeordinals: [64]i64, writeroots: [64]i64, writepathkinds: [64]i64, writepathslots: [64]i64, writeindexexprs: [64]i64, writerhsexprs: [64]i64, writeblocks: [64]i64, writenodes: [64]i64, writeitems: [64]i64, writepathstarts: [64]i64, armcount: i64, armitems: [32]i64, armkinds: [32]i64, armstarts: [32]i64, cellbases: [32]i64, staterootcount: i64, staterootkinds: [32]i64, storecapacities: [32]i64, staterootfieldcounts: [32]i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exprleafroots: [512]i64, exprleafslots: [512]i64, exprleafindexexprs: [512]i64, cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, bind1start: i64, bind1end: i64, bind1value: i64, bind2start: i64, bind2end: i64, bind2value: i64, mutationstart: i64 } -> { cells: [4096]i64, storecounts: [32]i64, seeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64, fail: i64 }
exec-gated = if(gofit == 1)
    | then |> exec-arm-write-walk(mutationstart, w: 0, arm, gen, source, fail: 0, writecount, writeordinals, writeroots, writepathkinds, writepathslots, writeindexexprs, writerhsexprs, writeblocks, writenodes, writeitems, writepathstarts, armcount, armitems, armkinds, armstarts, cellbases, staterootcount, staterootkinds, storecapacities, staterootfieldcounts, expropers, exprlefts, exprrights, exprleafkinds, exprleafstarts, exprleafends, exprleafroots, exprleafslots, exprleafindexexprs, cells, storecounts, seeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations, bind1start, bind1end, bind1value, bind2start, bind2end, bind2value): ew
        |> pass64(n: ew.fail): ewf -> { ew.cells, ew.storecounts, ew.seeded, ew.mutationcount, ew.mutationnodes, ew.mutationactivations, ew.mutationblocks, ew.mutationroots, ew.mutationordinals, ew.mutationdenotations, fail: ewf }
    | else -> { cells, storecounts, seeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations, fail: 0 }
