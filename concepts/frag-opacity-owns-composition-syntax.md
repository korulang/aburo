---
type: belief
id: frag-opacity-owns-composition-syntax
provenance: itemizer contest integration, 2026-11-30 — merge of judged lanes itemizer-a/itemizer-b
ts: 2026-11-30
tags: [aburo, itemizer, scanner, opacity, composition, parser-boundary]
---

Whether `|>` is composition syntax is decided by quote/delimiter opacity at scan
time, never by byte shape. A pipe inside an unterminated string is opaque bytes;
treating it as a partial composition boundary is a false continuation state —
worse than a loud refusal, because every downstream layer (itemization records,
mode verdicts, eventually evaluation) consumes the lie as structure and cannot
detect it.

The layer ruling is the durable part: opacity awareness belongs to the
itemization scanner, not to the strict `std/parser` line-shape oracle. The strict
parser is a whole-input oracle over one physical structural line; it validates
shape but cannot own partial-input lexical state, because partial input is the
normal case of a session language, not an error path. The two layers therefore
coexist with separate questions: the scanner answers "which bytes are syntax at
all," the parser answers "is this line well-formed invocation/arm shape," and
neither may borrow the other's answer. This is why the merge kept B's parser
boundary and imported only A's scanner discipline rather than A's parserless
validation.

The executable home of this belief is conformance probe R-002 in
`conformance/itemizer_conformance.k` (unclosed quote ending in `|>` must score
refusal without partial continuation) alongside R-001 (malformed invocation
isolation). If those pins ever pass while the scanner treats opaque bytes as
syntax, the belief — not the probe — is what failed.

Open questions this belief does not settle: whether opacity state may span
physical lines (multi-line strings), which the current slice scans line-locally;
and how C-016 blank/comment/indentation layout interacts with opacity once that
grammar is ruled.
