std/compiler:paths {
    aburo: {{ ENTRY }}/../src
    koru: {{ ENTRY }}/../../koru-libs
}

import koru/regressions

koru/regressions:run()
koru/regressions:expect(text: "case C-006 mode=partial")
koru/regressions:expect(text: "summary items=3 verdict=0 open_layout=0 overflow=0")
koru/regressions:expect(text: "case C-007 mode=partial")
koru/regressions:expect(text: "item 0 span=0..74 arms=2 refusal=0 partial=0")
koru/regressions:expect(text: "case C-012 mode=partial")
koru/regressions:expect(text: "item 1 span=13..22 arms=0 refusal=0 partial=0")
koru/regressions:expect(text: "case C-020 mode=complete")
koru/regressions:expect(text: "summary items=1 verdict=2 open_layout=0 overflow=0")
koru/regressions:expect(text: "case C-021 mode=partial")
koru/regressions:expect(text: "summary items=1 verdict=1 open_layout=0 overflow=0")
koru/regressions:expect(text: "case C-042 mode=partial")
koru/regressions:expect(text: "item 0 span=0..57 arms=2 refusal=0 partial=0")
koru/regressions:expect(text: "case R-001 mode=partial")
koru/regressions:expect(text: "item 0 span=0..5 arms=0 refusal=1 partial=0")
koru/regressions:expect(text: "item 1 span=6..16 arms=0 refusal=0 partial=0")
koru/regressions:expect(text: "case R-002 mode=partial")
koru/regressions:expect(text: "item 0 span=0..14 arms=0 refusal=1 partial=0")
koru/regressions:expect(text: "case O-001 mode=partial seventeen-siblings")
koru/regressions:expect(text: "item 14 span=56..59 arms=0 refusal=0 partial=0")
koru/regressions:expect(text: "item 15 span=60..63 arms=0 refusal=0 partial=0")
koru/regressions:expect(text: "summary items=17 verdict=0 open_layout=0 overflow=1")
koru/regressions:expect(text: "case O-001 completed")

import aburo/itemizer
import std/io

pub tor case-label { id: string }
case-label = std/io:print.ln(id)

tor at16 { t: [16]i64, i: i64 } -> i64
at16 -> t[@as(usize, @intCast(i))]

tor print-item { index: i64, start: i64, end: i64, arms: i64, refusal: i64, partial: i64 }
print-item = std/io:print.ln("item {{ index:d }} span={{ start:d }}..{{ end:d }} arms={{ arms:d }} refusal={{ refusal:d }} partial={{ partial:d }}")

tor print-summary { items: i64, verdict: i64, open_layout: i64, overflow: i64 }
print-summary = std/io:print.ln("summary items={{ items:d }} verdict={{ verdict:d }} open_layout={{ open_layout:d }} overflow={{ overflow:d }}")

tor print-items { count: i64, index: i64, starts: [16]i64, ends: [16]i64, arms: [16]i64, refusals: [16]i64, partials: [16]i64 } -> i64
print-items = if(index >= count or index >= 16)
    | then -> 0
    | else |> at16(t: starts, i: index): start
        |> at16(t: ends, i: index): end
        |> at16(t: arms, i: index): armcount
        |> at16(t: refusals, i: index): refusal
        |> at16(t: partials, i: index): partial
        |> print-item(index, start, end, arms: armcount, refusal, partial): _
        |> print-items(count, index: index + 1, starts, ends, arms, refusals, partials): printed -> printed

tor print-itemized { count: i64, starts: [16]i64, ends: [16]i64, arms: [16]i64, refusals: [16]i64, partials: [16]i64, verdict: i64, open_layout: i64, overflow: i64 }
print-itemized = print-items(count, index: 0, starts, ends, arms, refusals, partials): _
    |> print-summary(items: count, verdict, open_layout, overflow): _

case-label(id: "case C-006 mode=partial")
aburo/itemizer:itemize(source: "get-user()\nget-reservation()\nget-policy()", mode: 0): r |> print-itemized(r.count, r.starts, r.ends, r.arms, r.refusals, r.partials, r.verdict, r.open_layout, r.overflow): _

case-label(id: "case C-007 mode=partial")
aburo/itemizer:itemize(source: "fetch-user()\n| found user |> inspect(user)\n| missing _ |> report-missing()", mode: 0): r |> print-itemized(r.count, r.starts, r.ends, r.arms, r.refusals, r.partials, r.verdict, r.open_layout, r.overflow): _

case-label(id: "case C-012 mode=partial")
aburo/itemizer:itemize(source: "produce() |>\nconsume()", mode: 0): r |> print-itemized(r.count, r.starts, r.ends, r.arms, r.refusals, r.partials, r.verdict, r.open_layout, r.overflow): _

case-label(id: "case C-020 mode=complete")
aburo/itemizer:itemize(source: "produce() |>", mode: 1): r |> print-itemized(r.count, r.starts, r.ends, r.arms, r.refusals, r.partials, r.verdict, r.open_layout, r.overflow): _

case-label(id: "case C-021 mode=partial")
aburo/itemizer:itemize(source: "produce() |>", mode: 0): r |> print-itemized(r.count, r.starts, r.ends, r.arms, r.refusals, r.partials, r.verdict, r.open_layout, r.overflow): _

case-label(id: "case C-042 mode=partial")
aburo/itemizer:itemize(source: "rows()\n! each row |> use(row)\n| done done |> finish(done)", mode: 0): r |> print-itemized(r.count, r.starts, r.ends, r.arms, r.refusals, r.partials, r.verdict, r.open_layout, r.overflow): _

case-label(id: "case R-001 mode=partial")
aburo/itemizer:itemize(source: "bad??\nrecovery()", mode: 0): r |> print-itemized(r.count, r.starts, r.ends, r.arms, r.refusals, r.partials, r.verdict, r.open_layout, r.overflow): _

// Differential probe from the 2026-11-30 judgment: the final bytes are `|>`
// but they sit inside an unterminated string, so they are opaque bytes, not
// composition syntax. The item is malformed (std/parser refuses the line
// shape) and must not be marked partial composition continuation.
case-label(id: "case R-002 mode=partial")
aburo/itemizer:itemize(source: "echo(text: \"|>", mode: 0): r
|> print-itemized(r.count, r.starts, r.ends, r.arms, r.refusals, r.partials, r.verdict, r.open_layout, r.overflow): _

// O-001 seventeen sibling items exceed the fixed 16-row item table. The
// overflow must remain explicit — counted in the summary overflow field —
// while rows 0..15 keep their exact evidence undisturbed. Row 15 must carry
// the sixteenth item's own span (60..63 at stride 4), never the seventeenth
// item's bytes, and the run must complete: a panic in the evidence print or
// an index out of the fixed table is the defect this case pins.
case-label(id: "case O-001 mode=partial seventeen-siblings")
aburo/itemizer:itemize(source: "x()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()", mode: 0): r |> print-itemized(r.count, r.starts, r.ends, r.arms, r.refusals, r.partials, r.verdict, r.open_layout, r.overflow): _
case-label(id: "case O-001 completed")
