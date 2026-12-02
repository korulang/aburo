---
artifact: aoc2026-day01-native-lane-order
status: scoping-report
measured-tree: 684f18db71b1313f262af6bdb6c7fe775162c9fe
measured-branch: main
created: 2026-12-02
---

# AoC 2026 Day 1 native Aburo — mechanical lane order

Target oracle: the public 21-line Dusty Shed sample streams through a generic `file-lines` host capability, all frequency/counting/top-three logic is Aburo source, and a generic `print-int` host capability emits exactly `186276`. The existing `/Users/larsde/src/aoc2026` executable is explicitly only the `-1` orchestration vertical: `aburo-native-logic: false` (`aoc2026/README.md:4`); its `dusty-shed` capability does file reading, frequency counting, top-three selection, and multiplication in Zig (`aoc2026/README.md:18`, `aoc2026/shell/caps.kz:31-33`).

## 1. SPEC authority classification

| surface | classification for Day 1 | evidence |
|---|---|---|
| `capture` | **RULED as a first-class native mutable-state construct; OPEN exact grammar/update/lifecycle protocol.** Ruled direction includes named roots, fully qualified reads/writes, nested captures, cross-cell writes, pre-update snapshot reads, and deterministic ordering pressure inside yield-only handlers. | `SPEC.md:478-494`, C-045/C-046 `SPEC.md:726-727` |
| `store` | **RULED as a first-class capacity-explicit dynamic mutable collection; OPEN insertion/indexing/iteration/ownership grammar and exact semantics.** This is the correct frequency-table family. A grid is the wrong semantic container because distinct rows come and go dynamically. | `SPEC.md:496-522`, C-047/C-052/C-053/C-054 `SPEC.md:728-735` |
| `grid` | **RULED as a first-class fixed structured collection, not needed for Day 1.** | `SPEC.md:496-522` |
| arithmetic/comparison | **RULED boundary, OPEN construct surface.** Arithmetic, comparison, operators, and richer expressions are ruled out of the initial invocation-argument protocol and assigned to the separate native-computation expression lane; no operator grammar, precedence, integer width/sign rules, or evaluation semantics are ratified. | `SPEC.md:568`; pressure example `sum { a: i32, b: i32 } -> a + b` at `SPEC.md:339` and C-022 `SPEC.md:703` |
| `if` | **RULED language-owned core control; OPEN exact spelling and composition status.** Not necessarily on the Day 1 critical path if `switch` is the conditional form used. | `SPEC.md:373-390`, C-031 `SPEC.md:712` |
| `switch` | **RULED more concretely than `if`:** scope-wide guard dispatch, no scrutinee, written order, first true guard, guardless final `default`. Exact integration/block spelling still needs conformance pinning. | `SPEC.md:392-406`, C-086 `SPEC.md:767` |
| `for` | **RULED language-owned core control and canonical yield-only iteration producer; OPEN exact spelling, iteration domain, block/composition layout.** | `SPEC.md:373-390`, `SPEC.md:412-438`, C-017/C-032 `SPEC.md:698,713` |
| `while` | **RULED language-owned but budgeted/interruptible; not needed for Day 1 if bounded `for` scans the frequency store.** | `SPEC.md:373-390`, C-033 `SPEC.md:714` |
| effect protocol layout | **RULED canonical multi-line shape; OPEN exact indentation/nesting rules.** This directly blocks the frequency-update shape. | `SPEC.md:430-438`, C-041/C-042 `SPEC.md:722-723` |

## 2. Current-tree inventory

### Exists

- Strict itemization for invocation/arm lines, explicit result bindings, pipes, arm heads, typed references, field access, comma-separated arguments, nested-invocation recognition, and one closed non-negative integer terminal. There is no grammar production for capture/store/grid/control/arithmetic; untyped argument text remains a placeholder (`src/itemizer.k:10-20`, grammar `src/itemizer.k:51-115`, especially `argint` at `src/itemizer.k:81-82`).
- Source-global flat parse evidence and fixed rows: 16 items, 64 invocations, 32 arms, typed argument rows/segments (`src/parse_api.k:184-193`, `src/parse_api.k:604-610`).
- Lowering to structural schedule/edge evidence only; it explicitly carries no values, custody facts, contracts, or dispatch evidence (`src/lowering.k:1-15`) and documents narrow chain-shape pressure (`src/lowering.k:26-33`).
- Decision-only evaluation: no capability invocation in the evaluator; opaque i64 denotations; closed plain-int literal evaluation; generation-keyed activation rows; single-producer effect-arm instance expansion; terminal routing (`src/evaluator.k:1-52`, `src/evaluator.k:277-312`, `src/evaluator.k:516-574`, public surface `src/evaluator.k:707`).
- Driver feedback loop: complete-mode parse/lower, contract derivation, dynamic selection of unanswered `(node,generation)` dispatches, membrane invocation, receipt feedback, ordered batch admission (`src/driver.k:1-18`, `src/driver.k:270-336`).
- Membrane transport for plain-int arguments/results/effect deliveries (`src/membrane.k:1-20`). The substrate accepts only kind-1 plain-int arguments and deliveries, fixed at 8 argument rows and 16 delivery rows (`koru-membrane-substrate/koru_std/runtime.scopeverbs.kz:49-64`, `:74`, `:88`, `:98`, `:107-115`).
- Contract derivation exists but is explicitly narrow: fixed rows, integer-only or payloadless branch payloads, no inference for anonymous/direct ordinal rows (`src/contract.k:1-7`).

### Absent or not yet executable as Aburo surface

- No Aburo grammar/lowered/evaluator node for `capture`/`captured`, `store`/`stored`, `grid`, `const`, `if`, `switch`, `for`, `while`, user-defined verbs, or arithmetic/comparison expressions. Koru `capture`/`for` appears inside implementation files, but that is host-language implementation machinery, not an Aburo surface.
- No mutable Aburo accumulator semantics across effect generations. Activation repetition exists; state persistence does not.
- No collection state model, insertion/update/index/iteration, or frequency-table representation.
- No nested control/effect evaluation. The evaluator deliberately supports only the ruled single-producer vertical and loud-fails unsupported topology (`src/evaluator.k:637-656`).
- No text argument/result/delivery transport and no signed integer literal surface. Current `argint` is `[0-9]+` only.
- No file input or output capability in Aburo itself; the driver explicitly excludes file input, text, and AoC logic (`src/driver.k:11-12`).

### Hard capacity blockers already visible for the 21-line sample

- One producer emitting 21 lines exceeds the 16-delivery membrane/admission rows (`runtime.scopeverbs.kz:88`, `src/driver.k:102-105`).
- A one-invocation handler per line creates at least 22 membrane receipt rows including producer/terminal, exceeding the driver's fixed 8 receipt rows (`src/driver.k:14-15`, selection guard `src/driver.k:279`).
- Nested frequency scans cannot fit the static 64-instance expansion model once outer deliveries and inner scans compose (`src/evaluator.k:516-574`). Capacity increases may pin the sample, but they are not the general honest shape.

## 3. Ordered red-first lanes

Each lane is independently commissionable as one oracle plus one vertical implementation slice. “Blocked” means an authoritative oracle cannot even be spelled without inventing syntax; Lars must rule first.

| order | lane | one-line objective | work type | dependencies |
|---|---|---|---|---|
| L00 | sample-scale effect transport | One host producer emits 21 ordered plain-int deliveries then done; oracle proves 21 ordered generation activations/receipts and terminal-after-activations without capacity failure. Vertical scales or honestly windows transport/receipt/schedule evidence. | Koru substrate + Aburo driver/evaluator | none |
| L01 | generic `print-int` output | Oracle invokes `print-int(value: 42)` through the real driver and observes exactly one host-visible decimal `42`. Vertical implements/registers the host capability and output observation harness. | host capability + oracle pinning; existing membrane | none |
| L02 | capture skeleton | Oracle pins seed, fully qualified literal update, terminal read, unqualified-write refusal, and root-collision refusal for one integer capture. Vertical crosses parse/lowering/evaluator state. | Aburo implementation | capture grammar ruling Q2/Q3 |
| L03 | integer arithmetic in native positions | Oracle proves `+`, `*`, precedence, signed integer treatment, and capture-update use such as count increment/product; invocation arguments remain non-expressional unless separately ruled. | Aburo implementation | L02, expression ruling Q4 |
| L04 | comparison plus `switch` conditional | Oracle proves `==`/`>` guards, written-order first true guard, exactly one branch action, and default. Steelman: implement `switch` first because its semantics are the most ruled; defer `if`/`while`, which are not required for Day 1. | Aburo implementation | L03, control/layout ruling Q5 |
| L05 | capture inside streamed effect activations | Oracle emits three integers and increments one capture once per generation, then terminal logic reads exactly `3`; failure ordering is deterministic. | Aburo implementation | L00,L03, effect-state ruling Q7 |
| L06 | bounded integer-range `for` | Oracle proves ordered `for` activations over a bounded integer domain and capture accumulation, with explicit budget/failure evidence. | Aburo implementation | L03, iteration-domain ruling Q6 |
| L07 | nested control activation | Oracle nests a bounded scan inside two outer effect generations and proves exactly six ordered inner visits without static unrolling or producer-topology refusal. Vertical replaces/extends the single-producer static activation model. | Aburo implementation | L05,L06, nested layout ruling Q6 |
| L08 | integer-row store core | Oracle proves capacity-explicit store construction, insertion, indexed read, structured write, row count, and loud capacity overflow for `{id,count}` rows. | Aburo implementation | store ruling Q6; can parallel L02-L07 after ruling |
| L09 | store scan composition | Oracle scans store indices through bounded `for`, reads rows, and computes a small native checksum; vertical closes count/index/iteration integration. | Aburo implementation | L06,L08 |
| L10 | multi-field capture snapshot | Oracle proves one update shifting best-id/best-count fields reads all right-hand sides from the pre-update snapshot. | Aburo implementation | L03, capture snapshot ruling Q3 |
| L11 | generic `file-lines` host producer | Oracle streams the checked-in 21 lines in order then done; malformed input and missing file fail loudly. Vertical implements the reusable `.kz` host capability, not puzzle logic. | Koru host capability + oracle; substrate only if payload/path require text | L00, input contract ruling Q1 |
| L12 | native frequency upsert | Oracle uses a miniature native stream such as 57,43,57 and proves frequency rows/counts through machine-readable evidence or native output; vertical implements scan/find/insert/increment in Aburo source. | Aburo implementation/integration | L04,L07,L09,L10 |
| L13 | native top-three selection | Oracle starts from known frequency rows and proves best-ID shifting and multiplication for the sample shape; vertical implements the top-three scan in Aburo source. Tie behavior is outside the public sample and needs the puzzle-contract answer. | Aburo implementation/integration | L04,L09,L10 |
| L14 | Day 1 end-to-end oracle | Oracle runs the 21-line public sample through `file-lines`, performs frequency upsert and top-three selection entirely in Aburo, and `print-int` emits exactly `186276`. This should be pure oracle integration if L00-L13 are green. | pure oracle pinning + integration fixes only | L01,L11,L12,L13 |

## 4. Dependency edges and immediate parallelism

Critical chain: **L00 → L05 → L07 → L12 → L14**, with **L02 → L03 → L04** feeding L12, **L08 → L09** feeding L12/L13, and **L11** feeding L14. L10 feeds both selection and update correctness. L01 is independent output plumbing.

Can start in parallel immediately:

1. **L00** — uses already ruled invocation/effect shapes and exposes hard capacity semantics.
2. **L01** — uses the existing plain-int invocation/membrane spine.
3. Host-side fact-finding for **L11** can start, but its authoritative oracle is blocked until Q1 rules payload/path representation.

Cannot honestly start as authoritative red oracles yet: **L02-L10/L12-L13**, because capture/store/expression/control spellings are SPEC-OPEN and inventing them is prohibited. Their implementation slices can be prepared mechanically only after Lars freezes the minimal spellings.

## 5. SPEC/contract questions that must go to Lars early

1. **Q1 input contract:** does generic `file-lines` mean text lines (requiring text transport, string path arguments, and native decimal parsing), or may the integer-line input contract deliver parsed plain-int IDs while the host harness supplies the path? The steelman for the smallest honest Day 1 lane is host-configured path + plain-int line deliveries, with decimal decoding treated as input mechanics; if rejected, insert text-transport and native parse-int lanes before L11.
2. **Q2 capture scope/lifetime:** exact seed/update/read spelling; whether a program-level capture is visible inside `!` handlers, terminal arms, and later sibling items; when it dies.
3. **Q3 capture update surface:** exact qualified path spelling and whether the ruled multi-field pre-update snapshot behavior is mandatory in the first capture vertical. Day 1 uses it for top-three shifting.
4. **Q4 integer expression surface:** operator spellings/precedence, signedness/width, negative literals, overflow behavior, and exactly where native expressions may appear (capture/captured RHS, guards, indices, for bounds).
5. **Q5 conditional form:** approve `switch`-first as the Day 1 conditional surface and pin its minimal composition/block layout; defer `if` and `while` unless Lars requires them in the critical path.
6. **Q6 iteration/store semantics:** exact bounded-`for` domain, store insertion/index/count/iteration/`stored` spellings, capacity-overflow outcome, visibility across items/arms, and nested-control indentation/ownership rules.
7. **Q7 effect-handler mutation ordering:** confirm generation activations are sequential in delivery order for the canonical single-producer vertical and define atomicity/cancellation behavior of capture/store writes per activation.
8. **Q8 puzzle contract, not SPEC:** tie behavior for equal frequencies and whether container IDs are signed/unbounded. The public sample has no frequency tie and uses small positive IDs, so neither blocks L14's sample oracle, but both block a claim of full puzzle correctness.
9. **Q9 stream scale:** is raising fixed evidence width acceptable only as a sample-scale tracer, with unbounded/paged incremental admission a required later substrate lane, or must the first file-lines lane implement incremental streaming immediately? SPEC's unbounded-producer warning makes a silent permanent 21/64 cap unacceptable.

## 6. Classification summary

- **Koru substrate work:** membrane/dispatch transport scaling or incremental admission (L00); text/plain-value transport only if Q1 requires it; no substrate work is needed for integer arithmetic/capture/store/control themselves.
- **Koru host-capability work:** generic `print-int` and generic `file-lines` `.kz` capabilities (L01,L11). These are world fixtures, not Aburo language semantics and not puzzle logic.
- **Aburo implementation work:** parse/lowering/evaluator/driver semantics for capture, expressions, conditional control, bounded iteration, nested activation, store, mutation-in-effects, frequency upsert, and top-three selection (L02-L10,L12,L13).
- **Pure oracle pinning:** final Day 1 integration (L14) should be oracle-only once the preceding verticals are green; any implementation diff there names a missed seam in an earlier lane.

## 7. Non-goals and deferrals

The heterogeneous dynamic-value/custody kernel remains important but is not on this integer-only Day 1 critical path under the Q1 steelman. `if`, `while`, grid, user-defined verbs, text values, custody/bridge references, durable cross-turn memory, and full-input unbounded streaming are deferred unless Lars's rulings move them onto the critical path. The 21-line oracle must never be represented as proof of full-input scalability; it is the public-sample native-language oracle.
