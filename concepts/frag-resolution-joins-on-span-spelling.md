---
type: belief
id: frag-resolution-joins-on-span-spelling
provenance: lowering implementation for tracer vertical 003, 2026-12-01
ts: 2026-12-01
tags: [aburo, lowering, resolution, no-reparse, architecture]
---

The no-reparse discipline does not forbid lowering from reading source bytes
altogether; it forbids lowering from discovering structure in them. Measured
against the vertical-003 oracle: the reference-resolution edge is
implementable honestly as a spelling-equality comparison over two exact
parse-projected spans — the reference occurrence span and each candidate
introduction span, both already flat parse evidence with ownership rows. The
comparison reads no byte outside those spans, scans nothing, and invokes no
grammar. It is not a second parser because it cannot find anything: it can
only confirm or deny that two already-found sites carry the same spelling.

This distinction matters because the alternative readings both fail. A
lowering that byte-scans argument interiors becomes a second parser and the
seam evidence drifts — the ruled failure. But a lowering forbidden from
comparing spellings cannot resolve references at all, which smuggles the
join upstream into the parse seam and forces parse evidence to mint spelling
identities, widening parse into binding semantics it does not own. Span
equality as the resolution join key is the narrow honest middle: structure
and ownership come from parse evidence; the edge key is the spelling
comparison; visibility, values, and custody stay downstream.

Open pressure: chain-step scan-adjacency as pipe-crossing evidence and
nearest-preceding-introduction resolution are conformance-slice approximations
measured only on same-line chains in one item. Multi-line items, arm-body
chains, shadowing, and cross-item or prior-turn references are unresolved
pressure the vertical-003 oracle deliberately does not pin. If the parse seam
later types spelling identities or scope rows directly, the byte comparison
retires in favor of that evidence — the belief is about where the join key
may live, not about bytes being the permanent currency.

The belief would be wrong if a real contract-carrying vertical shows that
spelling equality is the wrong join key — for example if shadowing or
arm-payload scopes make same-spelling introductions ambiguous in ways scan
order cannot break. That must be measured against a vertical that carries the
ambiguity, not argued in advance.

Evolved 2026-12-01 by the leading-arm lowering implementation over `fetch-user()` / `| found user |> inspect(value: user)`: spelling equality remains the join key, but nearest-preceding explicit invocation aliases are not the whole candidate universe. Arm payload introductions are binding-introduction sites too, and resolution must carry which arm owned that introduction. The measured implementation needs no new parse evidence and no reparsing: `nodearms` normalizes parse `invocationarms`; the first arm-body invocation joins the nearest preceding armless producer row established by scan order; when no preceding explicit alias resolves, the reference spelling is compared only against the payload span of the consuming node's own arm; and `argresolvearms` carries that stable arm row. In the pinned vertical this resolves `user@44..48` to payload introduction `user@21..25` on producer invocation row 0 while the direct-chain control keeps every arm field at -1. This sharpens rather than abandons the span-spelling belief: equality can still compare exact introduction/reference spans, but candidate selection and the emitted edge must be ownership-aware. The implementation is not shadowing semantics, outcome routing, or multi-arm scope invention; those remain open pressure requiring their own verticals.

Measured 2026-12-01 against the two-arm vertical (`fetch-user()` / `| found user |> inspect(value: user)` / `| missing hole |> report(value: hole)`, SPEC C-009): ownership-aware candidate selection generalizes to multiple outcome arms without new mechanism. Because resolution compares the reference spelling only against the payload span of the consuming node's OWN arm, each arm resolves its payload separately — `user`@44..48 to introduction `user`@21..25 carrying resolution arm row 0, `hole`@82..86 to introduction `hole`@60..64 carrying arm row 1 — and a cross-arm reference (`user` inside the missing arm's body) stays unresolved rather than borrowing the sibling arm's payload. No reparsing, no new parse evidence, no scope invention was needed for the measured vertical. This sharpens the belief again: the own-arm candidate restriction is not merely sufficient for the leading-arm case, it is exactly what makes multi-arm resolution uncontaminated — the arm row is the scope evidence. Still unpinned: same-spelling payloads across sibling arms (true shadowing ambiguity), arm bodies with internal chains, and references crossing item or turn boundaries; those remain pressure requiring their own verticals.
