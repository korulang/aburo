---
artifact: consolidated-rulings-needed
status: awaiting-lars
measured-tree: 6c21cdf
created: 2026-12-03
---

# Consolidated rulings needed — one review pass

Everything implementable without these rulings is done and green. Both tracks —
the computational middle and the streaming transport — are now parked exactly
here. Each item is yes/no/correction; steelman proposals exist for all.

## Track 1: computational middle (gates L02-L13, native Day 1 logic)

Full proposals with example programs: `capabilities/aoc-day1-native/SPELLING-PROPOSALS.md`
Evaluator semantics already designed: `capabilities/execution-red/evaluator-state-arithmetic-design.md`

1. **Q1 input contract** — may `file-lines` deliver parsed plain-int IDs with a
   host-configured path? Steelman: yes. (If no: text transport + native parse-int
   lanes enter the critical path.)
2. **Q2/Q3 capture spelling** — seed/update/read spelling, visibility inside `!`
   handlers, multi-field pre-update snapshot mandatory in first vertical?
3. **Q4 expression surface** — operator spellings/precedence for `+` `*` `==` `>`,
   signedness/width, where expressions may appear.
4. **Q5 conditional** — approve `switch()`-first for Day 1, defer `if`/`while`?
5. **Q6 iteration/store** — bounded-`for` domain spelling, store
   insert/index/count/`stored` spellings.
6. **Q7 mutation ordering** — confirm generation activations sequential in
   delivery order for the canonical vertical.

## Track 2: streaming transport compiler projection (gates ST03+ end-to-end)

Full design: `capabilities/effect-transport-red/admission-projection-design.md`
The compiler lane is parked ready to implement in `/private/tmp/koru-admission-projection`.

7. **Admission annotation spelling** — candidate `~[admission]` marking the tor
   the compiler lifts into the sink callback. (`admission-projection-design.md:19`)
8. **Generated wrapper spelling** — candidate `<admission-tor>-stream` for the
   compiler-synthesized strongly-typed streaming wrapper. (`:150`)

## State of the machine at freeze

- Aburo main `6c21cdf`: all boards green — execution 46/46, aoc-driver 5/5,
  effect-transport 2/2, day1-native 4/4, contract 3/3, bridge 4/4,
  parse-api 19/19, root 1/1.
- Koru substrate `3919b6608`: streaming sink ABI green, 3/3 + 7/7 oracles.
- aoc2026 `7e12fb4`: `-1` floor green both samples (186276 / 16).
- Input end proven at sample scale: real file -> 21 ordered deliveries ->
  42 activations. Output end proven: print-int host-visible decimal.
- Streaming proven through substrate+evaluator; driver trampoline is the
  only piece awaiting rulings 7-8.
