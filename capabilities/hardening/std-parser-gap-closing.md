# std/parser gap-closing for a pure-`.k` Aburo parser

Measured tree pins:

- Koru: `/Users/larsde/src/koru`, branch `recwar/collapse-land`, HEAD `2d0e0b2d7`, dirty working tree as found. Koru-relative file/test citations below refer to this checkout. Filtered run this session: `./run_regression.sh 641_001_parse_recursive_flagship 641_004_json_full_recognizer 641_031_nested_tree 641_032_rule_keeps_all_its_parts` — 4 passed, 0 failed.
- koru-libs: `/Users/larsde/src/koru-libs`, branch `main`, HEAD `03e2ad6`, dirty working tree as found. koru-libs-relative file/test citations below refer to this checkout. Harness check this session: `koruc suite.k test --tag svg` — 1/1 passed; filtered run, no ledger write.
- Aburo: branch `main`, HEAD `61550f5` before this artifact.
- `rg "std/parser|parser:grammar|parser:parse" /Users/larsde/src/koru-libs --glob '*.{k,kz}'` returned no matches this session: koru-libs does not currently exercise `std/parser` at all.

## Seam

The seam is **closing Koru `std/parser` toward the parser substrate Aburo needs, without weakening the strict whole-input PEG behavior already pinned upstream**. Aburo's own repository must contain pure `.k` Koru and no Zig; parser gaps therefore belong upstream in Koru/`std/parser` or in pure Koru Aburo-side parser layers, never in Aburo-local Zig.

This is load-bearing because `SPEC.md` §11 makes the intended parsing architecture explicit: `std/regex` for terminals, `std/parser` for structural grammar where practical, and Aburo-specific itemization/recovery for partial programs and turns. The same section requires both complete-program mode and partial/session mode, and §16 pins parser-visible conformance IDs including C-001 through C-009, C-012, C-016, C-020, C-021, C-034, C-035, C-041, and C-042. `SPEC.md` §17 puts machine-readable lexical/item grammar first, before direct invocation, outcome arms, itemization/failure isolation, host dispatch, or durable bridge bindings.

## What exists upstream now

### Present — verified by inspected tests and a filtered run this session

- **Strict PEG ordered choice with backtracking and whole-input completion.** `koru_std/parser.kz:35-42` states the semantics: ordered choice, whole-input consumption, furthest-failure line/column, compile-time left-recursion rejection, scannerless terminals, and text-slice values in cut 1. The generated dispatch enforces whole-input completion at `koru_std/parser.kz:777`.
- **Grammar declarations, explicit `match`, `sub`, `lit`, and `parse` surfaces.** The declarations are at `koru_std/parser.kz:56-77`.
- **Compile-time generation of specialized recursive-descent/DFA-terminal parsers.** The implementation validates the static picker shape at `koru_std/parser.kz:259-270` and emits parser functions plus inline dispatch at `koru_std/parser.kz:678-805`.
- **Furthest-failure machine fields.** `parse-error` carries `{ line, col, expected, found }` (`koru_std/parser.kz:75-77`); the splice computes line/column and one-byte/end-of-input `found` at `koru_std/parser.kz:741-750`.
- **Recursive grammars and numeric/array parsing.** `tests/regression/600_STDLIB/641_PARSER/641_001_parse_recursive_flagship/input.k` pins recursive `value -> array -> value`; its `EXPECT` is `CONTAINS v=42` and the current `actual.txt` is `v=42`.
- **Error position and furthest failure.** `641_002_parse_error_line_col/input.k` pins `[42` failing at `1:4` wanting `]`; its `EXPECT` is `CONTAINS err 1:4 expected ] found end of input`.
- **JSON-scale ordered choice and right-recursive lists.** `641_004_json_full_recognizer/input.k` exercises objects, arrays, strings, numbers, booleans/null, duplicate-head alternatives, whitespace, and malformed input. Its `expected.txt` includes two successful recognitions and `err 1:9 expected "([^"\\]|\\.)*" found }`.
- **Duplicate-head ordered choice.** `641_005_ordered_choice_same_head/input.k` pins the list idiom `item "," rest | item`.
- **Typed parse-tree surface, not merely flat text.** `641_031_nested_tree/input.k` pins `render`, `depth`, and `leaf` for nested arrays; `641_032_rule_keeps_all_its_parts/input.k` pins breadth/order of kept child nodes. Both passed in this session's filtered run. The implementation selects span mode versus tree mode at `koru_std/parser.kz:685-690`, defines the node/result structs around `koru_std/parser.kz:700-713`, and emits tree walkers around `koru_std/parser.kz:715-727`.
- **Left recursion is loudly refused.** `641_003_reject_left_recursion/input.k` is a `MUST_ERROR` test with `EXPECT` containing `left-recursive`; the compile-time wall is implemented at `koru_std/parser.kz:670-675`.
- **Standalone parser generation surface exists and is pinned by a real upstream harness.** `641_040_generate_conforms/input.k` is grammar-only; its `post.sh` invokes `koruc "$KORU_INPUT" parser:generate c` and the Zig target, compiles both emitted parsers, and checks value/error oracle cases including exact error positions. I inspected this test but did not rerun it this session, so its current greenness is unmeasured here.

### Partial — real but narrower than Aburo needs

- **Static-shape picker only.** Arbitrary rule bodies are part of the protocol conceptually, but only `std/parser:match(cursor)` compiles today; anything else is a loud wall (`koru_std/parser.kz:259-270`). This is fine for a fixed Aburo grammar, but not a general runtime parser-combinator surface.
- **Cut-1 chain vocabulary.** An alternative's chain admits only `sub(<rule>)`, `lit("...")`, and a trailing `-> expr`; nested branching inside an alternative is explicitly cut 2 (`koru_std/parser.kz:397-449`).
- **Values are spans/tree nodes, not Aburo semantic values.** Cut-1 values are text slices (`koru_std/parser.kz:35-42`); tree nodes carry tag/text/kids and derived render/depth/leaf, but not typed dynamic Aburo values, source spans as first-class locations, item identity, or recovery provenance.
- **Errors are machine-readable but single-failure oriented.** The payload has line/column/expected/found, which is useful, but there is no recovery token stream, no “next item boundary,” no partial-completion class, and no list of recoverable sibling-item errors.
- **Regex exists as the terminal layer but is independent strict machinery.** `koru_std/regex.kz:5-35` describes compile-time DFA matching as control flow, with full-match semantics for `match`; the 640_REGEX cluster pins match/scan/replace behavior. This supports terminal recognition, not Aburo item recovery by itself.

### Missing for Aburo's parser contract

- **Partial/session parsing.** There is no upstream surface for “parse as much of this turn as is structurally complete, preserve the incomplete tail as an open composition boundary, and continue next turn.” `std/parser:parse` currently demands whole-input completion.
- **Complete-versus-partial mode split.** `SPEC.md` §11 requires both modes; upstream has only the strict complete behavior. The mode split is missing, and its exact spelling/API is not something this artifact invents.
- **Per-item recovery and failure isolation.** `SPEC.md` §2.2 requires sibling items to survive parse/validation/dispatch boundaries. Upstream `std/parser` has one parse-error result for one whole-input parse; it does not restart at the next plausible item boundary.
- **Newline itemization semantics.** C-006/C-007/C-012 require newline-separated invocations, leading `|` lines, and non-merging trailing pipes. These are Aburo turn/item semantics, not present in `std/parser`.
- **Boundary diagnostics.** The current parse error names expected/found at one furthest position, but not lexical/item boundary classes such as incomplete composition, unclosed invocation, stray arm, unsupported destructuring, or ambiguous mixed effect/outcome ownership.
- **Runtime input proof.** The generated implementation splices the input expression into runtime Zig (`koru_std/parser.kz:738` and `:777`), so runtime strings appear intended, but every inspected 641_PARSER `parse(...)` call uses a string literal. No upstream test inspected here proves parsing text obtained at runtime through `std/io:read-file`, `read-stdin`, argv, or a bridge payload.
- **Pure Aburo semantic AST construction.** Nothing upstream yet turns parse nodes into Aburo items, invocations, explicit bindings, outcome/effect arms, unsupported-syntax refusals, or source-carrying `Expression`/`Source` values.

### Unmeasured, not absent

- **Current health of `641_040_generate_conforms`** — inspected, not run this session.
- **Line/column behavior on multi-line input** — the implementation counts newlines, but the inspected 641 error pins are single-line cases.
- **`std/parser` inside the koru-libs runner** — absent by search, therefore unmeasured.
- **Runtime-file input into `std/parser`** — no test found; unmeasured.
- **Memory/leak behavior under koru-libs' runner** — Koru's own filtered run had leak checking enabled and passed four tests, but no koru-libs `std/parser` case exists for its leak gate to score.

## Smallest honest vertical slice

The smallest honest slice is **parse-only Aburo structure before evaluation**: one complete turn containing a bare invocation, an explicitly bound direct invocation chain, sibling items, and leading outcome-arm lines; plus one malformed sibling and one incomplete tail. The output is a machine-inspectable parse outcome/tree plus boundary diagnostics. It proves the first four nucleus steps structurally without any bridge dispatch:

1. machine-readable lexical/item grammar;
2. direct invocation and `: name` binding shape;
3. outcome-arm ownership shape;
4. sibling itemization and parse-level failure isolation.

It must not claim durable minting, dispatch, unhandled-branch runtime behavior, custody, or resource effects. Those are evaluator/bridge concerns.

A sensible conformance split is:

- **Parse-only pre-bridge:** C-001 through C-009 as shapes, C-012, C-016 once blank/comment/indentation is ruled, C-020/C-021 as complete/partial parser modes, C-034/C-035 as accepted/refused arm-binding shapes, C-041/C-042 as layout ownership shapes.
- **Not parse-only:** durable mint in C-001, runtime `unhandled-branch` in C-010, custody and drainability in C-065 through C-078, bridge composition in C-079/C-081/C-082.

## Exact first bridge boundary

The parser itself should never require a resource bridge. `SPEC.md` §8.2 is explicit that partial programs must remain parseable before dispatch and before every verb's meaning is known, so arm ownership must be syntactic.

The first unavoidable bridge interaction is **semantic vocabulary validation and execution of a structurally parsed invocation**: checking a resource verb's registered contract, payload types, outcome/effect branch names, and then dispatching it. Durable minting makes the boundary even sharper: C-001 can be parse-proven as “legal bare item” without a bridge, but its expected “durable mint” cannot be execution-proven until bridge/session memory exists. Parse and validation diagnostics therefore need separate conformance lanes; otherwise parser tests will falsely appear bridge-dependent.

## Smallest path through the koru-libs suite

koru-libs already has the right runner shape:

- `suite.k:5-12` says cases point at standalone Koru programs and expectations live inline; pure `.k` files use bare `koru/regressions:…` markers.
- `suite.k:16-109` shows the case-block format.
- `regressions/index.kz:1-54` documents the runner and the two expectation spellings.
- `regressions/index.kz:454-540` implements the `//~` comment intake; `regressions/index.kz:543-687` implements AST-collected declared markers; `regressions/index.kz:752-799` compiles, runs `./a.out`, applies the leak gate, and scores `expect`/`expect-not` output pins.
- `signal/tests/init_surface/input.k:1-13` is a pure `.k` positive case using declared markers.
- `qr/tests/svg_smoke.k:1-11` is a pure `.k` positive case using `//~` comments.
- `gzip/tests/koru.json:1-7` is the minimal test-directory path configuration pattern (`paths.libs` pointing at the repository root).

The smallest honest addition is three files plus one case block, not a new package implementation:

1. `parser/tests/koru.json`, modeled exactly on `gzip/tests/koru.json`.
2. `parser/tests/std_parser_smoke.k`, a pure `.k` standalone probe importing `koru/regressions`, `std/parser`, and `std/io`, with inline declared expectations. It should first reproduce the existing upstream strict behavior: one success case and one parse-error case. A second probe should read a fixture at runtime through the existing `std/io` file-reading surface, because that is the currently unmeasured input path; its exact spelling should be copied from a passing Koru `read-file` test rather than invented here.
3. One `koru/regressions:case(std parser smoke)` block in `suite.k`, tagged `std-parser` so `koruc suite.k test --tag std-parser` exercises exactly it without rewriting the ledger.

This is enough to exercise several toolchain joins at once: pure `.k` regression markers, module resolution from a new test directory, `std/parser` compile-time transforms, generated parser emission, runtime execution, output pins, and the leak gate. It does not require any Zig in Aburo or in the test file. The only Zig is existing toolchain/stdlib implementation machinery upstream.

Negative pressure can follow the same runner without inventing grammar: compile-fail cases can pin existing KORU163 walls for non-static pickers, malformed grammar regions, or unknown `sub(...)` rules. A frontend-negative case must use the `//~ compile_fail(frontend)` spelling because the runner itself explains that a frontend failure never materializes the AST needed for declared markers (`regressions/index.kz:543-560`, `:648-661`).

## Why Aburo conformance can flip-flop against upstream Koru tests

The central hazard is changing strict `std/parser` behavior globally to satisfy Aburo's partial/session needs.

- Upstream currently pins **whole-input strictness**: unconsumed trailing input is converted into `expected end of input` at `koru_std/parser.kz:777`, and 641_002/641_004/641_040 depend on exact error positions. Aburo C-021 requires the opposite for session mode: an incomplete tail is admitted as a partial composition boundary. If partial acceptance becomes the default, upstream tests go red. If strict whole-input behavior is restored globally, Aburo's partial-mode probes go red. That is the first flip-flop.
- Upstream pins **single furthest-failure diagnostics**. Aburo requires per-item recovery so one malformed item does not poison siblings. Adding recovery inside the PEG alternative machinery could change ordered-choice/backtracking and furthest-failure behavior pinned by 641_002, 641_004, and 641_005. Keeping the PEG unchanged leaves Aburo without recovery. The safe separation is strict PEG as a complete-input kernel plus an explicitly separate Aburo itemization/recovery layer or a separately ruled parser mode.
- Aburo's newline itemization is whitespace/significant-line grammar. `std/parser` is scannerless and terminals match at the current offset (`koru_std/parser.kz:35-42`), so indentation/newline ownership can be encoded only deliberately. A quick encoding that passes one Aburo probe can easily regress JSON whitespace or duplicate-head behavior upstream if terminal behavior is changed rather than layered.
- Runtime input is under-pinned. Because all inspected upstream parse sites use literals, an Aburo-local probe with literals can pass while runtime text from a file/bridge fails or miscompiles. A koru-libs runtime-file probe must exist before parser implementation choices harden; otherwise “works in Aburo” and “works upstream” will be measuring different inputs.
- Parse trees are not yet Aburo ASTs. Passing a recognizer probe by matching text spans does not prove item identity, arm ownership, explicit binding disposition, unsupported-syntax refusals, or source locations. If Aburo builds directly on render/text strings, its local probes may pass while upstream tree/span optimizations or generated-node shape changes break semantics. Conversely, forcing a rich tree for every recognizer can destroy the span-mode performance contract documented at `koru_std/parser.kz:685-690` and `:753-760`.

The way out is conformance layering, not semantic compromise:

1. keep the existing 641 corpus green as the strict complete-input oracle;
2. add koru-libs probes for the unmeasured runtime-input and pure-`.k` runner joins;
3. add Aburo parse-only conformance probes that explicitly label complete versus partial/session mode;
4. implement Aburo itemization/recovery as a layer that consumes or orchestrates strict parses without redefining their meaning;
5. if a new `std/parser` mode is needed, treat its spelling/API as a Koru design decision and pin it upstream before Aburo depends on it.

## Pre-bridge parser work versus bridge-dependent work

### Implement and test before any bridge dispatch exists

- Terminal recognition for invocation punctuation, identifiers, literals, comments/blank lines once ruled, and newline item starts.
- Machine-readable structural grammar for invocations, explicit `: name` bindings, chains, outcome arms, effect arms, field access, and refused destructuring shapes.
- Complete-program mode versus partial/session mode as parser conformance behavior.
- Itemization: sibling invocations, leading `|`/`!` ownership, trailing `|>` non-merge, malformed-item boundary recovery.
- Machine-inspectable parse errors and partial-composition boundary payloads.
- Unsupported-shape refusals that are syntactic, such as C-035 destructuring/punning in arm position and initially unsupported flat mixed effect/outcome layouts if the grammar ruling refuses them.
- A conformance harness that records parse-only verdicts separately from execution verdicts.

### Bridge-dependent, therefore not parser proof

- Durable bridge-minted names and cross-turn visibility.
- Resource-verb contract validation, branch payload type checking, and dispatch.
- Runtime `unhandled-branch` behavior when a different branch fires.
- Resource custody, drainability, teardown, use-after-discharge, and ambiguous/no-visible-drain outcomes.
- Any effect or I/O performed by invoked resource verbs.
- C-079/C-081/C-082 architecture probes.

## Sharpest implementation risk

The sharpest unknown is whether `std/parser` can grow partial-input, resumable/recoverable parsing without ceasing to be the strict whole-input PEG upstream has pinned. The current implementation is a compile-time partial evaluator for static grammar shapes, not a general incremental parser runtime. Its generated result has either flat span or recursive node shape, with no first-class cursor object, no item-boundary recovery surface, no per-node source location map, and no proof yet that runtime-obtained input works in the exact pure-`.k` posture Aburo needs. The first commissioned work should therefore be measurement and oracle separation — strict upstream pins plus koru-libs runtime-input smoke plus parse-only Aburo itemization probes — before any parser semantics are changed.
