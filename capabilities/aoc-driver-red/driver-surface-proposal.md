# AoC-0 execution-driver surface proposal

Measured base tree: `/Users/larsde/src/aburo`, main `faa9020412a326b624f23efe4d6d1c2335d08fad`. Lane tree: `/Users/larsde/src/aburo-aoc-driver-red`, branch `aoc-driver-red`. This is a red-first proposal, not an implementation.

## Seam

The missing component is runtime/session orchestration, not evaluation and not bridge dispatch:

1. consume immutable Aburo source text in complete-program mode;
2. parse and require the complete verdict before execution;
3. lower parse evidence into schedule/argument execution input;
4. evaluate current dispatch-decision evidence with the receipts accumulated so far;
5. select only newly emitted dispatch envelopes — already-answered rows are correlation evidence, never commands to dispatch again;
6. invoke `aburo/membrane` for each new envelope using tagged plain-int rows;
7. append the correlated tagged receipt to evaluator context;
8. continue while evaluation emits new dispatch rows;
9. stop when no new dispatch remains or when evaluation failure makes the item unable to progress;
10. return machine-readable evidence rows instead of prose-only failure.

The evaluator remains decision-only and never invokes. The membrane remains the only capability invocation boundary. The driver owns loop state and new-row selection, not verb meaning, parsing internals, contracts, effects, custody, or values.

## Proposed minimal surface

```text
aburo/driver:run(source: string, scope: string, captext: string,
    capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64,
    capfieldbase: [8]i64, capfieldcounts: [8]i64, capfieldtext: string,
    fieldnamestarts: [8]i64, fieldnameends: [8]i64,
    armoutcomes: [32]i64)
  -> { complete: i64, parseverdict: i64, loweringnodecount: i64,
       invocationcount: i64, invocationnodes: [8]i64,
       invocationcaps: [8]i64, receiptnodes: [8]i64,
       receiptkinds: [8]i64, receiptplainints: [8]i64,
       evalfailurecount: i64, evalfailurenodes: [8]i64,
       evalfailureclasses: [8]i64 }
```

`run` is complete-program mode by contract; there is no mode parameter because this oracle is the AoC complete-program nucleus. `source` is immutable text already obtained by the host. File I/O is intentionally outside this minimal seam: it would introduce allocation/disposal pressure without measuring the execution loop. `scope` is the existing membrane registration fixture. The capability metadata arrays are the existing evaluator execution-context rows; no final registration/introspection API is invented.

The output schema is fixed-width and plain-int only because the proven membrane slice is fixed-width and plain-int only. `parseverdict` reuses parse/itemizer verdict integers. `evalfailure*` reuses evaluator failure classes. `complete` is only loop-terminal evidence. This deliberately does not invent SPEC §12's public failure vocabulary, and it does not represent bridge-ref, custody transfer, revocation, persistence, outcome effect delivery, or a general value model.

## Smallest implementation seam

The smallest honest implementation is one new pure-Koru module, `src/driver.k`, plus no change to oracle expectations:

- call `aburo/parse_api:parse(source, mode: 1)` first and do not execute unless `verdict == 0`;
- call `aburo/lowering:lower(source, mode: 1)` once for schedule-count evidence;
- iterate evaluator feedback with fixed `[8]` receipt rows;
- after each evaluation, compare prior receipt/dispatch coverage with the newly emitted dispatch rows and invoke `aburo/membrane:invoke` only for rows not already answered;
- copy plain-int denotations into membrane argument rows exactly as the manual membrane oracle does;
- append returned receipts, preserving node correlation and kind/plain-int evidence;
- terminate with ordered evidence when no new row appears or evaluation failure blocks progress.

One implementation honesty gap is already visible: `src/evaluator.k` currently calls `aburo/lowering:lower` internally even though the canonical seam map says evaluation consumes lowering output and never reparses. The smallest driver may call the existing evaluator surface without weakening the oracle, but the seam-correct follow-up is to split evaluator invocation into a lowering-consuming kernel and keep the source convenience wrapper outside the driver path. That refactor is not part of this red pin.

No AoC puzzle logic belongs in the driver. The probe capabilities are generic produce/consume integers. File reading, character iteration, capture update, effect delivery, exact stdout, and the real Day 1 oracle all remain later tracer-sequence work.
