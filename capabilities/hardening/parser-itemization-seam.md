---
seam: recoverable-itemization-boundary
lane: parser/itemization/conformance-harness
status: implementation-order-mapped
source: implementation-hardening challenge
created: 2026-11-30
---

# Recoverable itemization boundary before validation or dispatch

Tree pins for this inspection: aburo `main` `61550f503c4f5ff68674e819d3211a5425491e47`; koru `recwar/collapse-land` `2d0e0b2d716d757a4e00898ca4794c89d62a897e`; koru-libs `main` `03e2ad673eceacc94999da3405e6a59addfdee2c`. Evidence below is file/test inspection in this session, not a fresh test run; `SUCCESS`/`FAILURE` markers are current tree artifacts, not measurements made by this artifact.

## The seam

Build the **recoverable itemization boundary** as the first parser/evaluator seam: a pure structural pass that turns one turn's source text into sibling item spans, attaches leading outcome/effect arm lines to the item that owns them, marks incomplete composition boundaries, and emits per-item structural refusals without poisoning siblings.

This is deliberately narrower than “the parser.” It does not validate verb names, argument types, direct-result contracts, resource custody, or branch existence. It answers the earlier question every one of those validations depends on: **which lines belong to which item, and which continuation arm owns which body?**

## Why this seam is load-bearing

`SPEC.md` makes itemization part of the language contract, not a lexer detail:

- §2.1: newline-separated invocations are independent sibling items; lines beginning with `|` or `!` belong to the preceding invocation's outcome/effect structure.
- §2.1 and C-012: a trailing `|>` does **not** merge later physical lines into one continuation, though it may mark an open partial composition.
- §2.2: sibling items are failure-isolated; parse, validation, dispatch, and unhandled-branch boundaries must not retroactively invalidate siblings.
- §8.2, C-041, and C-042: mixed effect/outcome arm ownership must be syntactic because partial programs must remain parseable before vocabulary meaning is known; the multi-line `! each` plus `| done` shape is canonical, while flat single-line mixed ownership is still open.
- §11, C-020, and C-021: the parser needs both complete-program mode and partial/session mode. Complete mode refuses an unfinished tail; partial/session mode admits it as a partial composition boundary.
- §16 C-006/C-007/C-016 pin sibling itemization, leading arm lines, and the still-open blank/comment/indentation combinations.
- §17 puts the machine-readable lexical/item grammar first and sibling itemization/failure isolation fourth, before host dispatch, durable bindings, or richer control forms.

This seam most changes what can be built first because it creates a useful implementation before any evaluator semantics exist. Invocation parsing, `: name` binding, outcome-arm prediction, failure isolation, and even the conformance harness all need the same item boundary oracle. If the boundary is wrong, every later layer can be correct in its own frame and still execute the wrong program.

## Smallest honest vertical slice

The smallest honest slice is a pure Koru structural itemizer plus a conformance driver:

1. Input: source text plus a harness-level complete/partial mode selector.
2. Output: machine-inspectable itemization records containing, at minimum, item spans in source order, the arm lines attached to each item, the first structural refusal per malformed item, and whether the final item is complete or partial.
3. No dispatch, no durable bindings, no resource handles, no vocabulary lookup, no evaluation.
4. Probe the ruled corpus first:
   - C-006: newline-separated invocations become sibling items.
   - C-007: leading `|` lines remain in the preceding item.
   - C-012: a trailing `|>` before a newline item does not merge the items.
   - C-020: complete mode refuses an incomplete tail.
   - C-021: partial/session mode marks the same tail as a partial composition boundary.
   - C-042: multi-line `!` and `|` arms belong to the same mixed-protocol item.
5. Add negative/recovery pressure immediately: malformed structural text in one item is reported with that item's span while later sibling items still itemize; arbitrary bytes neither crash nor wedge the scanner.
6. Leave C-016 and C-041 as explicit decision probes, not implementation guesses: blank lines, comments, indentation, and flat mixed effect/outcome layout are open in the spec.

This slice is enough to commission before direct invocation evaluation. It also creates the oracle shape needed by the later evaluator: evaluation consumes itemization records rather than reparsing physical lines ad hoc.

## Pure runtime work versus bridge-dependent work

Pure evaluator/runtime work, implementable and testable before any bridge dispatch exists:

- line and byte-span scanning;
- delimiter/string opacity rules once the grammar pins them;
- sibling item segmentation;
- leading `|`/`!` arm attachment as structure;
- trailing-partial detection;
- complete-versus-partial mode behavior;
- per-item structural diagnostics with source spans;
- failure isolation at the itemization level;
- randomized/property pressure that arbitrary bytes classify loudly rather than hanging.

Bridge-dependent work, not part of the first slice:

- deciding whether a named verb exists;
- deciding whether an outcome or effect arm is valid for that verb;
- distinguishing void, direct-result, and branchful invocation contracts;
- dispatching any invocation;
- durable minting or session memory;
- resource custody, drainability, and teardown;
- runtime `unhandled-branch` behavior after a real dispatch.

The first point at which this seam **requires** resource-bridge interaction is semantic arm validation: C-013/C-014-shaped questions such as whether a bare continuation or arm is legal for a void, direct, or branchful verb cannot be settled from structure alone. At that point the evaluator needs vocabulary/contract metadata carried by the composed bridge. Until then, the itemizer must not “helpfully” use vocabulary guesses to decide ownership; §8.2 explicitly rules that ownership is syntactic.

## Candidate Koru surfaces worth probing

These are evidence surfaces, not instructions to copy Koru syntax or the old bridge architecture.

1. `koru_std/parser.kz` — strict structural parser candidate.
   - Lines 35-42 describe cut-1 semantics: ordered PEG choice, whole-input consumption, furthest-failure line/column, and scannerless terminals.
   - Lines 74-78 expose a parse outcome or `parse-error` payload.
   - `tests/regression/600_STDLIB/641_PARSER/641_001_parse_recursive_flagship/input.k` pins recursive parsing and says the parse must consume the whole input; the directory currently has `MUST_RUN` and `SUCCESS`.
   - `641_002_parse_error_line_col/input.k` pins a furthest-failure diagnostic for input `[42`; its `EXPECT` is `CONTAINS err 1:4 expected ] found end of input`, with `SUCCESS` present.
   - `641_004_json_full_recognizer` and `641_005_ordered_choice_same_head` are additional current-`SUCCESS` parser probes.
   - Hardening consequence: useful for complete structural grammar, insufficient by itself for partial/session recovery because whole-input success is the wrong oracle for an open agent turn.

2. `koru_std/regex.kz` and `koru_std/regex.scan.kz` — terminal recognition candidate.
   - `regex.kz` lines 37-44 document full-match semantics for `match`.
   - `regex.scan.kz` lines 8-19 document unanchored streaming matches as `!` deliveries followed by optional `| done`; lines 47-52 enforce a single pattern branch for now.
   - `tests/regression/600_STDLIB/640_REGEX/640_013_scan_basic`, `640_011_scan_global_match_gap`, and `640_014_scan_no_match` all have `MUST_RUN` plus `SUCCESS` and pin multiple matches, named groups, and zero-match `done` behavior.
   - `640_016_scan_multi_pattern_pinned` has `MUST_ERROR` plus `SUCCESS`; its `EXPECT` is `CONTAINS single pattern branch for now`.
   - Hardening consequence: the terminal layer exists, but a real lexer normally needs multi-pattern leftmost-across-patterns scanning. That is a concrete Koru toolchain pressure point, not something to route around silently in Aburo.

3. Koru frontend parser boundary corpus — contrast oracle, not Aburo authority.
   - `tests/regression/200_COMPILER_FEATURES/210_PARSER/210_238_reject_trailing_pipe_flow_head/input.k` refuses a dangling trailing pipe in Koru. Aburo intentionally differs: a trailing pipe may be partial in session mode but must not merge sibling lines.
   - `210_307_blank_line_severs_chain_orphan_run/input.k` pins blank-line chain severing and grouped orphan diagnostics in Koru. Aburo's blank-line rule is explicitly open (C-016), so this is a warning against accidental inheritance.
   - `210_332_midline_branch_arm_refused/input.k` pins refusal of a mid-line branch arm in Koru. Aburo's flat mixed-protocol layout is still open, so the conformance corpus must force a ruling rather than borrow this answer.
   - `210_208_top_level_multiline_chain_carries_its_arms` is green evidence that multiline chains can carry arms in Koru; `210_174_multiline_chain_eats_following_arms` is a red-by-design negative showing how arm attachment can go wrong and even names its current diagnostic inadequate. Together they are direct evidence that arm ownership is the risky boundary.

4. Prior Koru resource-bridge itemization — reference-only evidence.
   - `koru_std/bridge.turn.kz` lines 13-18 describe `segmentTurn` as a router, not a validator: a new item opens at a non-blank line that is not a `|` arm and not inside open string/delimiter state. `koru_std/bridge.turnscan.kz` lines 5-7 scan delimiter/string opacity across a raw line.
   - `tests/regression/400_RUNTIME_FEATURES/440_RESOURCE_BRIDGE/440_021_wire_gate_holds_per_step/input.k` pins per-item refusals inside a three-item turn and currently has `MUST_RUN` plus `SUCCESS`; its expected output shows step 1 running while steps 2 and 3 report separate validation/parse failures.
   - `440_055_segmenter_fuzz_property/input.k` pins arbitrary-byte pressure over 200 deterministic rounds and currently has `MUST_RUN` plus `SUCCESS`; its `post.sh` checks the exact fingerprint line and the shape of following sweep lines.
   - `440_062_void_tor_bare_pipe_chains/input.k` currently has `MUST_RUN` plus `SUCCESS`; lines 2-3 and 69 document bare-pipe sequencing and trailing-pipe partial acceptance in the prior bridge.
   - `440_053_partial_ran_counts_verdicts` currently has `FAILURE` despite `MUST_RUN`; treat it as a live warning about partial-run reporting drift, not as a capability proof.
   - Hardening consequence: the prior bridge proves the pressure is real and fuzzable, but Aburo must not port its wire grammar or its `ok` doctrine. Use these tests as evidence about failure modes and harness shape only.

## How koru-libs can exercise the same pressure

A repository-wide search in this session found no `std/regex` or `std/parser` use in koru-libs `*.k`/`*.kz` files. That is not proof the stdlib cannot be used; it is evidence that the package corpus currently exercises parsing pressure through external libraries and hand-rolled text machinery instead.

Useful koru-libs pressure surfaces:

1. `regressions/index.kz` plus `suite.k` — conformance-harness architecture pressure.
   - `regressions/index.kz` lines 3-50 describe self-describing cases, inline expectations, compile-fail pins, leak gating, and filtered runs that must not write the ledger.
   - Lines 416-445 define an overridable `score` seam whose default drives `koruc` as a subprocess.
   - Lines 481-541 parse `//~` directives; lines 697-704 reject missing, contradictory, unpinned, or mis-scoped expectations.
   - `suite.k` lines 1-12 documents the runner contract and lines 16-109 declare real cases with categories/tags.
   - This surface can pressure whether an Aburo conformance harness can be self-describing, negative-pinning, filtered safely, and honest about frontend versus backend failure rather than a collection of golden text files.

2. `winnow` — line-boundary and streaming-match pressure.
   - `winnow/index.kz` lines 12-18 limit v0 to line operations plus regex filtering; lines 145-149 describe per-line regex wrapping; lines 183-199 collect every `pcre2:find.all` `! match` delivery and finish at `| done`.
   - The comment at lines 183-185 records a measured toolchain constraint: only chain-bound names reached `! match` bodies in that shape.
   - `winnow/tests/basic.k` exercises `head`, `tail`, `below`, `dedup`, `extract.lines`, `remove.lines`, and `grep` end to end.
   - This is useful adjacent pressure for newline semantics, effect-stream consumption, and handler capture rules without needing Aburo's bridge.

3. `pcre2` — streaming terminal protocol pressure.
   - `pcre2/tests/features.k` lines 17-35 exercise `find.all` with repeated `! match` deliveries, a zero-match path that goes straight to `done`, and compile diagnostics carrying an error offset.
   - This mirrors the terminal-stream shape Aburo needs conceptually, while also exposing resource ownership around compiled regex objects.

4. `yaml` — parser-event stream and ownership pressure.
   - `yaml/index.kz` lines 48-51 explicitly defer an effect-branch `walk` yielding events through `! event e`; lines 149-187 expose manual `begin`/`advance` branches `at`, `eof`, and `err` over an obligation-bearing cursor.
   - `yaml/tests/walk.k` lines 1-5 say the natural unbounded loop shape is blocked by a cross-module obligation/back-edge compiler bug, then demonstrate the straight-line nested-branch walk.
   - This is the sharpest package analogue for mixed streaming protocols: a parser wants repeated event deliveries plus terminal eof/error outcomes, and the existing package surface shows the cost when that protocol is manual.

5. `commander` — branchful parse outcome pressure.
   - `commander/tests/basic.k` lines 39-55 route `program.parse` through `ok`, `help`, `version`, and `err`, with nested `value`/`missing`/`unknown` queries.
   - This can pressure machine-inspectable parse outcomes and error ownership, though it does not exercise newline itemization directly.

## Sharpest implementation risk or unknown

The sharpest risk is **false specificity before the open layout questions are ruled**. C-016 leaves blank/comment/indentation treatment open; C-041 leaves flat single-line mixed effect/outcome ownership open. An implementation that starts with a plausible indentation rule will silently make those open questions binding, and the conformance suite will then ratify an accident. The inverse risk is also real: waiting for every layout answer before building anything would delay the ruled core that C-006/C-007/C-012/C-020/C-021 already pin.

The implementation-order answer is therefore narrow: commission the structural itemizer and conformance oracle only for the ruled cases, encode the open cases as explicit undecided probes, and extend the grammar only when those probes force a ruling.

## Commission first

Commission the pure structural itemizer plus its conformance driver before direct invocation evaluation. Its first proof is not “hello world dispatch”; it is a machine-readable report showing sibling spans, arm ownership, per-item structural refusal, and complete/partial tail classification across the ruled conformance IDs and arbitrary-byte fuzz. That artifact gives the runtime nucleus a trustworthy input shape before the first bridge dispatch exists.
