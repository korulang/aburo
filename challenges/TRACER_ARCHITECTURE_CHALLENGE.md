---
challenge: tracer-architecture
kind: generator
status: standing
yields: one seam-alignment trace for one executable vertical
catalog: ../capabilities/tracer-verticals
family: aburo-runtime-chain
stage: 20
created: 2026-11-30
---

*Walker context: Aburo's parser pressure is ahead of its runtime architecture. The next failure mode is not missing capability; it is components growing into the wrong ownership spaces. This generator produces tracer-bullet seam maps before evaluator implementation hardens.*

---

## The brief (sealed — you are the contestant)

You ARE the contestant. Read `CONTEXT.md`, `SPEC.md`, `README.md`, `src/itemizer.k`, `src/parse_api.k`, and every artifact already in `capabilities/tracer-verticals/`. Choose the smallest untraced vertical that most constrains the evaluator/bridge architecture. Do not ask which one.

A vertical is a thin executable tracer bullet crossing every relevant seam. Candidate early verticals include, in roughly increasing pressure:

- bare `produce()`;
- `produce(): p` direct binding;
- `produce(): p |> consume(value: p)`;
- `produce() |> consume(...)` unbound-chain refusal plus sibling recovery;
- outcome-arm dispatch;
- effect delivery plus terminal `done`;
- file text/lines/chars crossing the bridge;
- native `switch` computation;
- AoC 2015 Day 1 part 1 and then part 2.

Produce exactly one artifact in `capabilities/tracer-verticals/` following that catalog's README. It must include:

- the chosen vertical and why it is the next smallest constraint;
- a concrete source example;
- seam-by-seam ownership: itemization, strict parsing, lowering, evaluation, runtime/session, bridge/world, observability;
- exactly what data crosses each seam;
- what each seam must never know;
- which machine-readable failures originate at each seam;
- where `parse_api`'s flat evidence is sufficient and where execution input must differ;
- what program-representation information is preserved, transformed, or irreversibly lost at each seam, including source/token/trivia evidence and provenance needed for byte-identical rendering or surgical transformation;
- open questions that require user ruling rather than implementation invention.

Hard done-gates:

1. No evaluator, bridge implementation, or syntax invention.
2. No grand prose architecture disconnected from the tracer program.
3. No puzzle-shaped bridge verbs.
4. If an interface cannot be made sane, say so precisely; a discovered bad seam is a successful artifact.
5. Cite existing code/spec/oracles rather than restating them wholesale.

Variance is the measure of success: each replay should choose a vertical not already traced, or sharply correct an existing trace when new evidence contradicts it.
