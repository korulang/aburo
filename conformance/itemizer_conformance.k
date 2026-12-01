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

case-label(id: "case C-006 mode=partial")
aburo/itemizer:itemize(source: "get-user()\nget-reservation()\nget-policy()", mode: 0)

case-label(id: "case C-007 mode=partial")
aburo/itemizer:itemize(source: "fetch-user()\n| found user |> inspect(user)\n| missing _ |> report-missing()", mode: 0)

case-label(id: "case C-012 mode=partial")
aburo/itemizer:itemize(source: "produce() |>\nconsume()", mode: 0)

case-label(id: "case C-020 mode=complete")
aburo/itemizer:itemize(source: "produce() |>", mode: 1)

case-label(id: "case C-021 mode=partial")
aburo/itemizer:itemize(source: "produce() |>", mode: 0)

case-label(id: "case C-042 mode=partial")
aburo/itemizer:itemize(source: "rows()\n! each row |> use(row)\n| done done |> finish(done)", mode: 0)

case-label(id: "case R-001 mode=partial")
aburo/itemizer:itemize(source: "bad??\nrecovery()", mode: 0)

// Differential probe from the 2026-11-30 judgment: the final bytes are `|>`
// but they sit inside an unterminated string, so they are opaque bytes, not
// composition syntax. The item is malformed (std/parser refuses the line
// shape) and must not be marked partial composition continuation.
case-label(id: "case R-002 mode=partial")
aburo/itemizer:itemize(source: "echo(text: \"|>", mode: 0)

// O-001 seventeen sibling items exceed the fixed 16-row item table. The
// overflow must remain explicit — counted in the summary overflow field —
// while rows 0..15 keep their exact evidence undisturbed. Row 15 must carry
// the sixteenth item's own span (60..63 at stride 4), never the seventeenth
// item's bytes, and the run must complete: a panic in the evidence print or
// an index out of the fixed table is the defect this case pins.
case-label(id: "case O-001 mode=partial seventeen-siblings")
aburo/itemizer:itemize(source: "x()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()", mode: 0)
case-label(id: "case O-001 completed")
