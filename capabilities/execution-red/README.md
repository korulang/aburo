# Execution red catalog

Artifacts produced by `challenges/EXECUTION_RED_CHALLENGE.md`.

Each artifact is a red-first executable oracle for one traced evaluator vertical. These boards judge whether lowering, evaluation, runtime/session state, and bridge composition actually preserve the seam ownership mapped upstream.

## Vertical 003 — typed argument protocol (`produce(): p |> consume(value: p)`)

Board: `koruc suite.k test` from this directory. First complete run 2026-11-30: 0/2 cases pass — a precise red board.

- `typed_argument_interior.k` — strict-parse seam. CONTROL green (navigation, outer flat argument span 24..32, introduction p@11..12, pipe trivia 12..16). Red: EXEC-ARG-001 field label `value`@24..29, EXEC-ARG-002 binding reference `p`@31..32 distinct from introduction, EXEC-ARG-003 reference→argument→invocation provenance join, EXEC-ARG-004 separator/trivia citation 29..31 and lossless interior tiling. Measured fact: the argument interior is one flat leaf covering 24..32 wholesale.
- `nested_invocation_refusal.k` — refusal/recognition boundary. Controls green (legal explicit sequencing accepted; nested shape projects no executable rows). Red: EXEC-NESTED-001 — nested-invocation refusal evidence is byte-identical to structural noise (`123nonsense`): malformed=1, verdict=0, invocationcount=0 for both. No refusal-class rows exist.

Classification: all five reds are missing implementation at the strict-parse/parse-projection seam, gated by spec-open user rulings (argument representation ownership and failure vocabulary — vertical 003 open rulings 1, 5, 6). No upstream Koru gap and no harness gap measured; no probe depends on compile-time absence — every red is runtime-measured semantic absence. The flat projection's schema-level absence of argument-interior rows is separately pinned by `parse-api-red/api_record_shape_control.k`.
