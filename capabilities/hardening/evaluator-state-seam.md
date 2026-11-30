---
artifact: evaluator-state-seam
seam: dynamic-value-and-binding-kernel
status: implementation-cartography
source: challenges/IMPLEMENTATION_HARDENING_CHALLENGE.md
created: 2026-11-30
koru-tree: 2d0e0b2d716d757a4e00898ca4794c89d62a897e
koru-branch: recwar/collapse-land
koru-libs-tree: 03e2ad673eceacc94999da3405e6a59addfdee2c
koru-libs-branch: main
---

# Evaluator state seam — dynamic values behind explicit bindings

## Verdict

The sharp seam is the **pre-dispatch evaluator kernel that represents dynamic values and binds them explicitly by name**. This is not the whole state surface and not a user-visible dynamic type system. It is the internal representation that lets one invocation result become a named value, lets later arguments and field projections read that same value, and lets aliases preserve resource identity rather than copying it.

This seam most changes what can be built first because it sits underneath the first evaluator milestone and every later state machine: direct invocation, outcome-payload access, `const`, capture cells, store/grid writes, and runtime custody all need an answer to “what exactly is stored in an environment slot?” If that answer is deferred, the parser and conformance harness can enumerate shapes but cannot execute even the simplest honest chain.

## Why this seam is load-bearing

`SPEC.md` makes explicit dataflow the center of the language:

- Direct results crossing a pipe must be named (`SPEC.md` §3, especially the ruled rejection of `produce() |> consume(...)`); the conformance probes are C-002, C-003, and C-004.
- A bare item's result is bridge-minted durable memory, not an implicit chain value (`SPEC.md` §3.1, C-001). Same-chain composition conservatively requires explicit `: name` binding while the minting algorithm remains open.
- Outcome-arm bindings are aliases, `_` declines only the convenient alias, and the arm binding binds the whole payload (`SPEC.md` §§4.2–4.3, C-008 through C-011). Field access through the binding is required by C-034; destructuring/punning in arm position is refused by C-035.
- Binding lifetimes are distinct: item scope, turn scope, and durable bridge scope (`SPEC.md` §6). These cannot be one mutable map with accidental visibility.
- The initial state model separates immutable `const`, capture cells, store/grid containers, and bridge bindings (`SPEC.md` §9, C-043 through C-061). The evaluator kernel must therefore represent bindings without smuggling in general assignment.
- Runtime custody is part of value identity: aliases do not create independent custody, use-after-discharge through any alias is a runtime failure, and obligations are carried through bindings (`SPEC.md` §2.3, C-065 through C-070 and C-074). A dynamic value representation that copies or stringifies resource references would make these rules unenforceable.
- The immediate implementation order puts direct invocation and `: name` binding before control forms, richer expressions, subflow definition, introspection, or compile-time use (`SPEC.md` §17).

The load-bearing distinction is **value payload versus name/custody metadata**. Numbers, text, structured values, and resource references may share one dynamic-value lane internally, but names in item/turn/bridge environments and custody metadata must remain explicit companions to that lane. The kernel must not collapse them into “everything is a mutable variable.”

## Smallest honest vertical slice

The smallest useful slice is a **no-dispatch evaluator-kernel probe**, not a supported worldless Aburo mode and not a fake bridge:

1. Construct the initial dynamic-value cases internally: scalar, text, structured/record value, empty/void result, and opaque resource-reference token. `SPEC.md` §10 leaves the exact value list open, so this slice must treat that list as a conformance decision rather than silently freezing it.
2. Implement explicit environment operations behind the evaluator API: introduce a name, look it up, refuse duplicate or unknown names according to the scope contract, project a field from a structured value, and preserve identity when two names alias one value.
3. Evaluate one direct-chain fixture shaped like C-002/C-003 using **internal contract fixtures** for the producer and consumer. This proves argument construction, direct-result binding, lookup through a pipe, and terminal disposition without claiming bridge conformance.
4. Evaluate the negative shaped like C-004: a direct result crossing a pipe without an explicit binding is a validation failure before any dispatch.
5. Evaluate one structured-payload projection shaped like C-034 and one refused destructuring shape shaped like C-035. The point is payload representation, not final grammar.
6. Add one identity probe: two aliases naming the same resource-reference token are the same custody subject. No discharge is needed yet; this only prevents representation choices that copy handles into independent values.

This slice is honest only if its harness labels the result **pre-bridge kernel coverage**. It must not report C-001, C-002, or C-003 as passing conformance, because those cases involve invocation results and durable bridge memory in the real architecture. It also must not become the advertised pure-execution product: C-080 says worldless execution of the pure subset is outside the initial milestone, even though internal evaluator unit probes are necessary engineering machinery.

## Pure evaluator/runtime work before bridge interaction

Implementable and testable before any bridge dispatch exists:

- the dynamic-value representation itself, including construction, tagging/discrimination, structured-value navigation, equality/identity rules where defined, and diagnostics for wrong-kind access;
- explicit environment data structures for chain-local and turn-local names, including scope transition points and collision behavior once pinned;
- argument-frame construction and validation against evaluator-local contract fixtures;
- direct-result binding discipline, including the C-004-shaped missing-binding refusal;
- whole-payload arm binding semantics and field projection machinery;
- alias identity for opaque resource-reference tokens, before those tokens are backed by real resources;
- provenance/error payloads for validation failures, provided they remain machine-inspectable and not prose-only;
- internal mutation ordering rules needed later by capture/store/grid, especially pre-update snapshot behavior, as evaluator machinery rather than bridge behavior.

Bridge-dependent from the first real resource invocation:

- vocabulary lookup for non-language verbs, because resource capabilities enter through the composed bridge vocabulary (`SPEC.md` §1.1);
- dispatch itself, all external side effects, and all resource minting (C-082 through C-085);
- adaptation of bridge results into evaluator values while preserving payload shape and resource-handle identity;
- durable bridge-minted names and cross-turn persistence (`SPEC.md` §§3.1 and 6.3);
- obligation/custody metadata attached to handles, discharge transitions, tombstones/provenance, drainability classification, and teardown (`SPEC.md` §2.3, C-065 through C-078);
- the real conformance claims for C-001 through C-003 once `produce`/`consume` are resource verbs rather than evaluator fixtures.

## Exact first bridge boundary

The seam itself does not require a bridge for its algebra. The first unavoidable bridge interaction is **validation/resolution of the first non-language invocation against the composed bridge vocabulary**. At that point the evaluator must know whether the verb exists, what arguments it accepts, whether it returns direct or branchful results, and what payload/custody metadata the contract carries.

The second, harder boundary is **result adaptation after the first dispatch**. There the bridge must hand the evaluator a result whose dynamic representation preserves structured payload shape, resource identity, custody state, provenance, and durable-memory ownership. A kernel that only works for evaluator-created scalars but cannot wrap this result without loss is not sufficient for the first nucleus.

## Koru evidence inspected

Measured tree: `/Users/larsde/src/koru` at `2d0e0b2d716d757a4e00898ca4794c89d62a897e` (`recwar/collapse-land`). I ran a filtered regression command for four positive controls:

```text
./run_regression.sh 642_005_json_dom_navigation 660_024_string_map_trunk 665_020_enum_mints_tag_set_resolves_in_compound 697_007_grid_write_block_reads_pre_state
```

Result in this session: **4 passed, 0 failed**. This was a filtered run, not a full board.

Relevant surfaces:

1. **Runtime typed document navigation exists, but it is document-owned and JSON-shaped.** `koru_std/json.dom.kz:23-82` defines `Document`/`JsonNode`, parse/root/free, typed descent through `dom.val`, object/array navigation, iteration, and rendering. The header states that nodes borrow into the document and die with it (`json.dom.kz:10-15`). The passing executable test `tests/regression/600_STDLIB/642_JSON/642_005_json_dom_navigation/input.k:11-73` exercises parse, typed descent, object/array iteration, field lookup, integer extraction, rendering, and explicit frees. This is evidence that Koru can expose runtime-discriminated tree values through branch arms. It is not evidence that Aburo evaluator values are solved: resource handles and custody are not JSON nodes, and borrows tied to one document do not match durable turn/session memory.
2. **There is no general Koru call-site construction form for host union values.** The pinned red test `tests/regression/000_CORE_LANGUAGE/020_EVENTS_FLOWS/020_038_union_param_callsite_gap/input.kz:1-6` says exactly that a host union parameter has no Koru-level way to receive a value; line 24 attempts the host-style construction and the recorded frontend diagnostic is `PARSE003`. The directory currently carries `FAILURE` and `TODO`, not `SUCCESS`. Any evaluator representation requiring direct union-literal construction from ordinary Koru call sites is therefore a toolchain gap, not a ready-made capability.
3. **Closed tag sets exist, but tags carry no payload.** `koru_std/types.enum.kz:4-17` describes `std/types:enum` as nominal closed tag-set minting with implicit ordinals. The passing test `tests/regression/600_STDLIB/665_PROTO/665_020_enum_mints_tag_set_resolves_in_compound/input.k:10-25` uses a tag as a compound field type and constructs one at a use site. This is useful for a value-kind discriminator, but it does not supply the payload union.
4. **String-keyed associative storage exists only in a narrow homogeneous form.** `koru_std/string-map.kz:1-13` says the module is string keys to `i64` values and explains that the ideal generic map is blocked by the dispatch/type-registry gap. The passing test `tests/regression/600_STDLIB/660_COLLECTIONS/660_024_string_map_trunk/input.k:8-11` covers set/overwrite/get/count/free. The red pinned test `tests/regression/600_STDLIB/660_COLLECTIONS/660_026_map_generic_dispatch_gap/input.k:1-10` records the unified generic-map gap. An environment can therefore use string-keyed maps for interned slots or metadata, but not as direct heterogeneous dynamic-value storage without additional machinery.
5. **Homogeneous typed containers can be synthesized for record shapes.** `tests/regression/600_STDLIB/660_COLLECTIONS/660_028_proto_derived_container_ops/input.k:13-21` shows a proto record used as the element of `std/list:new`, followed by push/len/pop/free; the directory carries `SUCCESS`. This supports slot/table implementation strategies, but the homogeneity is the limitation the dynamic-value kernel must consciously work around.
6. **The structural parser does not yield semantic evaluator values by itself.** `tests/regression/600_STDLIB/641_PARSER/641_004_json_full_recognizer/input.k:1-9` says the parser test recognizes full JSON while values are spans in cut 1; lines 39-49 invoke parse on valid and malformed inputs. The directory carries `SUCCESS`. This is useful for terminals/structure, but it does not erase the need for a value model after parsing.
7. **Pre-state structured writes are implementable in Koru.** `tests/regression/600_STDLIB/697_GRID/697_007_grid_write_block_reads_pre_state/input.k:24-34` pins grid writes whose right-hand sides read pre-state; it was one of the four passing controls in this session. `tests/regression/320_CONTROL_FLOW/320_102_captured_cross_field_snapshot/input.k:23-26` pins capture cross-field snapshot shape and carries `SUCCESS` in the tree. These are downstream evidence for capture/store/grid semantics, not evidence that heterogeneous evaluator values exist.

## koru-libs pressure surfaces

Measured tree: `/Users/larsde/src/koru-libs` at `03e2ad673eceacc94999da3405e6a59addfdee2c` (`main`).

The regression runner is real and programmable: `regressions/index.kz:1-15` describes compile-time collection of cases and subprocess scoring, while `suite.k:16-109` currently registers gzip, signal, qr, and rails cases. The local ledger `.koru-regressions/latest.json` records 17 passing cases for those families. The yyjson and sqlite3 files below are package test surfaces, but they are **not currently registered in `suite.k`**; adding them as scored cases would be a suite change, not evidence already present.

Useful pressure surfaces:

1. **yyjson read side: runtime type discrimination and branchy wrong-type behavior.** `yyjson/index.kz:94-101` aliases JSON values as opaque node types whose safety depends on the owning document. Readers such as `object.get` and `array.get` branch on found/missing shape (`yyjson/index.kz:175-203`), while `array.each` delivers elements through an effect branch (`yyjson/index.kz:214-234`). `yyjson/tests/basic.k:17-43` exercises string extraction, integer extraction, wrong-type refusal, array iteration, and document close. `yyjson/tests/features.k:21-85` adds object iteration, missing keys, out-of-range behavior, floating point, booleans, and malformed-input errors. This is adjacent pressure for Aburo because branch payloads must remain typed and inspectable rather than becoming strings or silent zero values.
2. **yyjson write side: dynamic tree construction exists, but as an owned foreign resource.** `yyjson/index.kz:496-573` exposes builder creation plus object/array/string/int/double/bool/null node construction; `yyjson/index.kz:602-625` exposes object/array assembly; `yyjson/index.kz:657-704` exposes rendering and freeing. This is the closest existing package surface to “construct heterogeneous structured values at runtime.” It also demonstrates why it cannot simply be adopted as the evaluator value model: nodes are arena-owned foreign resources whose lifetime is tied to a closable builder, not turn/durable evaluator memory with Aburo custody semantics.
3. **sqlite3 rows: schemaful dynamic input arrives through effect delivery, then is projected by typed accessors.** `sqlite3/index.kz:390-430` defines row-oriented iteration with scoped row custody, and `sqlite3/index.kz:1116-1136` defines integer/text/real column readers. `sqlite3/tests/query_parameterized.k:1-8` is explicitly marked currently red, so it is pressure, not passing evidence. Its shape is still useful: rows are dynamic external data at runtime, but the Koru surface forces the caller to choose typed projections. Aburo cannot copy that exactly because Aburo branch payloads are supposed to arrive with contract shape; the contrast is worth probing.
4. **The regression runner itself escapes into host JSON manipulation.** `regressions/index.kz:177-199` parses case metadata as host `std.json.Value` inside a Zig proc, and `regressions/index.kz:241-263` does similar work for ledger history. This is not a pure-Koru dynamic-value capability. It is a warning sign: when arbitrary JSON-shaped data is needed, the current implementation culture still reaches for host machinery. That is acceptable inside Koru implementation substrate, but it is not evidence that Aburo's pure-Koru evaluator can already represent its own values.

## Commissioning order implied by this seam

1. Pin the initial evaluator value kinds and ownership/identity rules in conformance language before writing the evaluator around a convenient container.
2. Build the no-dispatch dynamic-value/environment kernel and its negative probes.
3. Connect direct invocation validation to that kernel using contract fixtures, while keeping the harness labels explicit that these are not bridge conformance passes.
4. Introduce the real bridge contract-lookup adapter and result adapter as one seam, because payload shape, durable naming, and custody metadata arrive together.
5. Only then layer outcome arms, durable cross-turn memory, capture/store/grid constructs, and control evaluation on top. Their behavior depends on the representation chosen here.

## Sharpest implementation risk or unknown

The sharpest risk is **lifetime-centric representation mismatch**. `std/json:dom` proves runtime-discriminated tree navigation, and yyjson proves mutable tree construction, but both are document/arena-owned host-resource shapes. Aburo needs evaluator values that can cross item, turn, and bridge-memory boundaries while preserving alias identity and custody metadata. A copy-heavy JSON-like representation would lose resource identity; a borrow-heavy node representation can dangle or become pinned to the wrong owner; a homogeneous table representation can preserve identity but may force every payload through slot indirection and type tags. The unknown is therefore not “can Koru store values?” — it can — but **which representation keeps dynamic structured values, opaque resource references, aliases, and custody provenance in one honest ownership model without inventing general mutable variables**.

## Non-goals for this artifact

This artifact does not implement code, does not propose new Aburo spellings, and does not use Kopium evidence or architecture. It also does not claim that the existing Koru JSON DOM, yyjson package, or sqlite3 package is the Aburo evaluator value model; they are pressure surfaces and counterexamples that sharpen the missing kernel.
