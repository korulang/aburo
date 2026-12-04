// Aburo execution driver — narrow complete-program runtime orchestration.
//
// This module owns only the feedback loop across the already-separated seams:
// complete-source parse acceptance, lowering-count evidence, evaluator
// dispatch decisions, membrane invocation, and tagged plain-int receipt
// feedback. The evaluator remains decision-only; the membrane remains the
// only invocation boundary. Receipt outcome identity is carried back as
// evaluator context unchanged. Before the loop starts, evaluator vocabulary
// rows (capability count, name spans, field bases/counts/spans) and outcome/
// effect rows are derived from the served scope manifest — the manifest text
// itself is the flat byte text every span indexes, so no probe-fed vocabulary
// table participates anywhere in the lane. Unsupported contract evidence is
// a loud pre-invocation driver refusal, not positional inference. No source
// scanning, verb meaning, file input, repeated-effect delivery, custody,
// references, text, or AoC puzzle logic lives here.
//
// Narrowness is explicit fixed-row evidence for the sample-scale tracer. The
// closed-batch control path carries at most 32 delivery rows and 64
// invocation/receipt rows. The streaming path admits one membrane delivery
// window at a time; its invocation/receipt evidence arrays are rolling tracer
// evidence whose logical counts may exceed their 64 physical rows, while the
// evaluator's live instance schedule remains fixed at 64 rows. Because the
// current key-base discipline retains the newest completed generation while
// admitting the next one, peak streaming occupancy is static rows plus at
// most two generation copies. Exceeding that live schedule is evaluator
// capacity failure evidence, never truncation. Dispatch evidence is
// re-evaluated after every receipt, but row position is never identity. The
// driver scans the evaluator-owned ordered instance schedule and selects the
// first row unanswered under the composite (static node, activation
// generation) key; duplicate keys and live receipt-capacity exhaustion are
// explicit lane-internal driver failures rather than ordering guesses.
// Delivery rows are membrane transport output admitted into evaluator context
// after each producing invocation. They are never execution-context input,
// and closed-batch admission over the fixed 32-row delivery width refuses
// loudly instead of truncating.

import aburo/parse_api
import aburo/lowering
import aburo/evaluator
import aburo/membrane
import aburo/contract
import aburo/vocabulary
import std/runtime

tor at64 { t: [64]i64, i: i64 } -> i64
at64 -> t[@as(usize, @intCast(i))]

tor at8 { t: [8]i64, i: i64 } -> i64
at8 -> t[@as(usize, @intCast(i))]

tor set8 { xs: [8]i64, index: i64, value: i64 } -> [8]i64
set8 = capture { xs, index, value }
    ! as a |> captured { xs[@as(usize, @intCast(a.index))]: a.value }
    | captured r -> r.xs

tor zero8 { } -> [8]i64
zero8 -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor ones8 { } -> [8]i64
ones8 -> [8]i64{ 1, 1, 1, 1, 1, 1, 1, 1 }

tor negative8 { } -> [8]i64
negative8 -> [8]i64{ -1, -1, -1, -1, -1, -1, -1, -1 }

tor set64 { xs: [64]i64, index: i64, value: i64 } -> [64]i64
set64 = capture { xs, index, value }
    ! as a |> captured { xs[@as(usize, @intCast(a.index))]: a.value }
    | captured r -> r.xs

tor zero64 { } -> [64]i64
zero64 -> [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor zeroc { } -> [4096]i64
zeroc -> [4096]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor negative64 { } -> [64]i64
negative64 -> [64]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor cap32d { n: i64 } -> i64
cap32d = switch()
| [n < 0] -> 0
| [n > 31] -> 31
| default -> n

tor at32d { t: [32]i64, i: i64 } -> i64
at32d -> t[@as(usize, @intCast(i))]

tor zero32 { } -> [32]i64
zero32 -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

// Admission seam defense. Classes are lane-internal integer encodings:
// 3 malformed ordinal evidence (bad count, non-dense, or non-monotone),
// 4 duplicate ordinal, 5 uncorrelated envelope evidence, 6 fixed delivery
// capacity exhaustion. They are refusals before evaluation, never repairs.
tor ordinal-shape-walk { ordinals: [32]i64, count: i64, index: i64 } -> i64
ordinal-shape-walk = switch()
| [index >= count or index >= 32] -> 0
| default |> cap32d(n: index): row
    |> at32d(t: ordinals, i: row): ordinal
    |> if(ordinal != index)
        | then -> 1
        | else |> ordinal-shape-walk(ordinals, count, index: index + 1): bad -> bad

tor duplicate-ordinal-inner { ordinals: [32]i64, count: i64, i: i64, j: i64 } -> i64
duplicate-ordinal-inner = switch()
| [j >= count or j >= 32] -> 0
| default |> cap32d(n: i): ir
    |> cap32d(n: j): jr
    |> at32d(t: ordinals, i: ir): iv
    |> at32d(t: ordinals, i: jr): jv
    |> if(iv == jv)
        | then -> 1
        | else |> duplicate-ordinal-inner(ordinals, count, i, j: j + 1): dup -> dup

tor duplicate-ordinal-walk { ordinals: [32]i64, count: i64, i: i64 } -> i64
duplicate-ordinal-walk = switch()
| [i + 1 >= count or i >= 31] -> 0
| default |> duplicate-ordinal-inner(ordinals, count, i, j: i + 1): here
    |> if(here == 1)
        | then -> 1
        | else |> duplicate-ordinal-walk(ordinals, count, i: i + 1): dup -> dup

tor correlated-fit { receiptnode: i64, node: i64 } -> i64
correlated-fit = switch()
| [receiptnode == node] -> 1
| default -> 0

tor admission-failure-class { existingcount: i64, batchcount: i64, ordinalbad: i64, duplicate: i64, correlated: i64 } -> i64
admission-failure-class = switch()
| [batchcount < 0 or batchcount > 32 or ordinalbad == 1] -> 3
| [duplicate == 1] -> 4
| [correlated != 1] -> 5
| [existingcount + batchcount > 32] -> 6
| default -> 0

tor admission-copy-count { batchcount: i64, failureclass: i64 } -> i64
admission-copy-count = switch()
| [failureclass == 0] -> batchcount
| default -> 0

// Translate one invocation-enclosed membrane batch into evaluator delivery
// rows. Producer node identity is attached from the producing invocation;
// effect identity, ordinal, payload denotation, and tag are copied unchanged.
tor admit-batch { producernode: i64, batchcount: i64, batcheffects: [32]i64, batchordinals: [32]i64, batchkinds: [32]i64, batchplainints: [32]i64, correlated: i64, deliverycount: i64, deliverynodes: [32]i64, deliveryeffects: [32]i64, deliveryordinals: [32]i64, deliverydenotations: [32]i64, deliverytags: [32]i64 } -> { failureclass: i64, count: i64, nodes: [32]i64, effects: [32]i64, ordinals: [32]i64, denotations: [32]i64, tags: [32]i64 }
admit-batch = ordinal-shape-walk(ordinals: batchordinals, count: batchcount, index: 0): ordinalbad
    |> duplicate-ordinal-walk(ordinals: batchordinals, count: batchcount, i: 0): duplicate
    |> admission-failure-class(existingcount: deliverycount, batchcount, ordinalbad, duplicate, correlated): failureclass
    |> admission-copy-count(batchcount, failureclass): copycount
    |> capture { count: deliverycount, nodes: deliverynodes, effects: deliveryeffects, ordinals: deliveryordinals, denotations: deliverydenotations, tags: deliverytags }
    ! as a |> for(0..@as(usize, @intCast(copycount)))
        ! each bu |> cap32d(n: @as(i64, @intCast(bu))): brow
            |> at32d(t: batcheffects, i: brow): effect
            |> at32d(t: batchordinals, i: brow): ordinal
            |> at32d(t: batchkinds, i: brow): kind
            |> at32d(t: batchplainints, i: brow): plainint
            |> cap32d(n: a.count): outrow
            |> captured {
                count: a.count + 1,
                nodes[@as(usize, @intCast(outrow))]: producernode,
                effects[@as(usize, @intCast(outrow))]: effect,
                ordinals[@as(usize, @intCast(outrow))]: ordinal,
                denotations[@as(usize, @intCast(outrow))]: plainint,
                tags[@as(usize, @intCast(outrow))]: kind
            }
    | captured r -> { failureclass, r.count, r.nodes, r.effects, r.ordinals, r.denotations, r.tags }


tor cap64 { n: i64 } -> i64
cap64 = switch()
| [n < 0] -> 0
| [n > 63] -> 63
| default -> n

// Composite receipt evidence: one row answers a dispatch instance only when
// both halves of the (static node, generation) key match. There is no static
// node fallback — repeated generations of one node are distinct instances.
tor receipt-key-hit { node: i64, key: i64, r: i64, receiptcount: i64, receiptnodes: [64]i64, receiptactivations: [64]i64 } -> i64
receipt-key-hit = switch()
| [r >= receiptcount or r >= 64] -> 0
| default |> at64(t: receiptnodes, i: r): rn
    |> at64(t: receiptactivations, i: r): ra
    |> if(rn == node and ra == key)
        | then -> 1
        | else |> receipt-key-hit(node, key, r: r + 1, receiptcount, receiptnodes, receiptactivations): hit -> hit

// Unruly schedule evidence: duplicate composite dispatch keys make receipt
// correlation ambiguous, so the driver must refuse ordering rather than guess.
tor duplicate-key-forward { node: i64, key: i64, row: i64, dispatchcount: i64, dispatchnodes: [64]i64, dispatchactivations: [64]i64 } -> i64
duplicate-key-forward = switch()
| [row >= dispatchcount or row >= 64] -> 0
| default |> cap64(n: row): rc
    |> at64(t: dispatchnodes, i: rc): nn
    |> at64(t: dispatchactivations, i: rc): nk
    |> if(nn == node and nk == key)
        | then -> 1
        | else |> duplicate-key-forward(node, key, row: row + 1, dispatchcount, dispatchnodes, dispatchactivations): hit -> hit

tor first-duplicate-key-row { row: i64, dispatchcount: i64, dispatchnodes: [64]i64, dispatchactivations: [64]i64 } -> i64
first-duplicate-key-row = switch()
| [row >= dispatchcount or row >= 64] -> -1
| default |> cap64(n: row): rc
    |> at64(t: dispatchnodes, i: rc): node
    |> at64(t: dispatchactivations, i: rc): key
    |> duplicate-key-forward(node, key, row: row + 1, dispatchcount, dispatchnodes, dispatchactivations): dup
    |> if(dup == 1)
        | then -> row
        | else |> first-duplicate-key-row(row: row + 1, dispatchcount, dispatchnodes, dispatchactivations): found -> found

// Dynamic row selection: scan the evaluator-owned ordered dispatch schedule
// and choose the first composite instance unanswered by receipt context. Row
// position is evidence for this scan only, never identity; insertion or
// retraction of earlier rows cannot make a static prefix count impersonate an
// unanswered instance.
tor select-dispatch-row { row: i64, dispatchcount: i64, dispatchnodes: [64]i64, dispatchactivations: [64]i64, receiptcount: i64, receiptnodes: [64]i64, receiptactivations: [64]i64 } -> i64
select-dispatch-row = switch()
| [row >= dispatchcount or row >= 64] -> -1
| default |> cap64(n: row): rc
    |> at64(t: dispatchnodes, i: rc): node
    |> at64(t: dispatchactivations, i: rc): key
    |> receipt-key-hit(node, key, r: 0, receiptcount, receiptnodes, receiptactivations): answered
    |> if(answered == 1)
        | then |> select-dispatch-row(row: row + 1, dispatchcount, dispatchnodes, dispatchactivations, receiptcount, receiptnodes, receiptactivations): selected -> selected
        | else -> row

tor complete-fit { failurecount: i64, selected: i64, driverfailurecount: i64 } -> i64
complete-fit = switch()
| [failurecount == 0 and selected == -1 and driverfailurecount == 0] -> 1
| default -> 0

tor evidence { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
evidence -> { complete, parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, invocationactivations, receiptnodes, receiptkinds, receiptplainints, receiptactivations, evalfailurecount, evalfailurenodes, evalfailureclasses, driverfailurecount, driverfailurenodes, driverfailureclasses, driverfailureactivations }

tor copy-failures { count: i64, index: i64, sourcenodes: [64]i64, sourceclasses: [64]i64, outnodes: [64]i64, outclasses: [64]i64 } -> { nodes: [64]i64, classes: [64]i64 }
copy-failures = switch()
| [index >= count or index >= 64] -> { nodes: outnodes, classes: outclasses }
| default |> at64(t: sourcenodes, i: index): node
    |> at64(t: sourceclasses, i: index): failureclass
    |> set64(xs: outnodes, index, value: node): nodes2
    |> set64(xs: outclasses, index, value: failureclass): classes2
    |> copy-failures(count, index: index + 1, sourcenodes, sourceclasses, outnodes: nodes2, outclasses: classes2): copied -> copied

// Append one window's failure rows into the cumulative stream evidence.
// Mid-stream evidence is filtered before accumulation: readiness artifacts
// disappear as receipts arrive, while generation-keyed write failures and
// stream-protocol failures are terminal evidence. Rows keyed at real nodes
// (node >= 0) re-evaluate unchanged in the terminal drain, so dedupstatic 1
// there dedupes them instead of counting one refusal per re-evaluation. The
// count scalar stays truthful even beyond the fixed 64-row arrays.
tor failure-pair-present { node: i64, fclass: i64, i: i64, count: i64, nodes: [64]i64, classes: [64]i64 } -> i64
failure-pair-present = switch()
| [i >= count or i >= 64] -> 0
| default |> cap64(n: i): ic
    |> at64(t: nodes, i: ic): n0
    |> at64(t: classes, i: ic): c0
    |> if(n0 == node and c0 == fclass)
        | then -> 1
        | else |> failure-pair-present(node, fclass, i: i + 1, count, nodes, classes): r -> r

// Mid-stream positive-node scan failures are readiness artifacts, not
// stream evidence: downstream rows can be unresolvable until upstream receipts
// exist, and terminal static rows wait for the producer terminal receipt.
// Negative-node generation-keyed rows are write-scheduler terminal evidence
// for one activation; correlation/ordering rows (classes 4/5) are
// stream-protocol evidence. In the terminal drain readiness is final, so
// every evaluator row is evidence
// and static rows dedupe by identity.
tor failure-stream-evidence-fit { node: i64, fclass: i64, activation: i64 } -> i64
failure-stream-evidence-fit = switch()
| [node < 0 and activation >= 0] -> 1
| [fclass == 4 or fclass == 5] -> 1
| default -> 0

tor append-failures { wcount: i64, index: i64, accumulated: i64, dedupstatic: i64, sourcenodes: [64]i64, sourceclasses: [64]i64, sourceactivations: [64]i64, outnodes: [64]i64, outclasses: [64]i64 } -> { count: i64, nodes: [64]i64, classes: [64]i64 }
append-failures = switch()
| [index >= wcount or index >= 64] -> { count: accumulated, nodes: outnodes, classes: outclasses }
| default |> cap64(n: index): ii
    |> at64(t: sourcenodes, i: ii): node
    |> at64(t: sourceclasses, i: ii): fclass
    |> at64(t: sourceactivations, i: ii): factivation
    |> failure-stream-evidence-fit(node, fclass, activation: factivation): streamfit
    |> pass64(n: if(dedupstatic == 0) streamfit else 1): evidencefit
    |> failure-pair-present(node, fclass, i: 0, count: accumulated, nodes: outnodes, classes: outclasses): pairhit
    |> pass64(n: if(node >= 0) pairhit else 0): statichit
    |> pass64(n: statichit * dedupstatic): dup
    |> pass64(n: (1 - dup) * evidencefit): add
    |> pass64(n: if(accumulated < 64) add else 0): wfit
    |> cap64(n: accumulated): slot
    |> pass64(n: accumulated + add): newcount
    |> set64-fit(xs: outnodes, index: slot, value: node, fit: wfit): nodes2
    |> set64-fit(xs: outclasses, index: slot, value: fclass, fit: wfit): classes2
    |> append-failures(wcount, index: index + 1, accumulated: newcount, dedupstatic, sourcenodes, sourceclasses, sourceactivations, outnodes: nodes2, outclasses: classes2): out -> out

tor collect-one { hit: i64, rowfield: i64, denot: i64, index: i64, dargcount: i64, dispatchrow: i64, fieldbase: i64, dargdispatch: [64]i64, dargfieldrows: [64]i64, dargdenotations: [64]i64, outcount: i64, fieldrows: [8]i64, plainints: [8]i64 } -> { count: i64, fieldrows: [8]i64, plainints: [8]i64 }
collect-one = if(hit == 1)
    | then |> set8(xs: fieldrows, index: outcount, value: rowfield - fieldbase): f2
        |> set8(xs: plainints, index: outcount, value: denot): p2
        |> collect-args(dargcount, index: index + 1, dispatchrow, fieldbase, dargdispatch, dargfieldrows, dargdenotations, outcount: outcount + 1, fieldrows: f2, plainints: p2): collected -> collected
    | else |> collect-args(dargcount, index: index + 1, dispatchrow, fieldbase, dargdispatch, dargfieldrows, dargdenotations, outcount, fieldrows, plainints): collected -> collected

tor collect-args { dargcount: i64, index: i64, dispatchrow: i64, fieldbase: i64, dargdispatch: [64]i64, dargfieldrows: [64]i64, dargdenotations: [64]i64, outcount: i64, fieldrows: [8]i64, plainints: [8]i64 } -> { count: i64, fieldrows: [8]i64, plainints: [8]i64 }
collect-args = switch()
| [index >= dargcount or outcount >= 8] -> { count: outcount, fieldrows, plainints }
| default |> at64(t: dargdispatch, i: index): owner
    |> at64(t: dargfieldrows, i: index): rowfield
    |> at64(t: dargdenotations, i: index): denot
    |> if(owner == dispatchrow)
        | then |> collect-one(hit: 1, rowfield, denot, index, dargcount, dispatchrow, fieldbase, dargdispatch, dargfieldrows, dargdenotations, outcount, fieldrows, plainints): collected -> collected
        | else |> collect-one(hit: 0, rowfield, denot, index, dargcount, dispatchrow, fieldbase, dargdispatch, dargfieldrows, dargdenotations, outcount, fieldrows, plainints): collected -> collected

tor terminal { parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, failurecount: i64, selected: i64, failurenodes64: [64]i64, failureclasses64: [64]i64, driverfailurecount: i64, driverfailurenode: i64, driverfailureclass: i64, driverfailureactivation: i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
terminal = zero64(): zn
    |> zero64(): zc
    |> zero64(): zdn
    |> zero64(): zdc
    |> zero64(): zda
    |> copy-failures(count: failurecount, index: 0, sourcenodes: failurenodes64, sourceclasses: failureclasses64, outnodes: zn, outclasses: zc): failures
    |> set64(xs: zdn, index: 0, value: driverfailurenode): drivernodes
    |> set64(xs: zdc, index: 0, value: driverfailureclass): driverclasses
    |> set64(xs: zda, index: 0, value: driverfailureactivation): driveractivations
    |> complete-fit(failurecount, selected, driverfailurecount): complete
    |> evidence(complete, parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, invocationactivations, receiptnodes, receiptkinds, receiptplainints, receiptactivations, evalfailurecount: failurecount, evalfailurenodes: failures.nodes, evalfailureclasses: failures.classes, driverfailurecount, driverfailurenodes: drivernodes, driverfailureclasses: driverclasses, driverfailureactivations: driveractivations): out -> out

// Contract derivation refusal evidence. The class is the derive seam's
// lane-internal refusal class; no invocation is attempted after it.
tor contract-refusal { parseverdict: i64, loweringnodecount: i64, failureclass: i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
contract-refusal = zero64(): zn0
    |> zero64(): zn1
    |> negative64(): za0
    |> zero64(): zn2
    |> zero64(): zn3
    |> zero64(): zn4
    |> negative64(): za1
    |> zero64(): zn5
    |> zero64(): zn6
    |> zero64(): zd0
    |> zero64(): zd1
    |> negative64(): zd2
    |> set64(xs: zd0, index: 0, value: 0): dnodes
    |> set64(xs: zd1, index: 0, value: failureclass): dclasses
    |> set64(xs: zd2, index: 0, value: -1): dactivations
    |> evidence(complete: 0, parseverdict, loweringnodecount, invocationcount: 0, invocationnodes: zn0, invocationcaps: zn1, invocationactivations: za0, receiptnodes: zn2, receiptkinds: zn3, receiptplainints: zn4, receiptactivations: za1, evalfailurecount: 0, evalfailurenodes: zn5, evalfailureclasses: zn6, driverfailurecount: 1, driverfailurenodes: dnodes, driverfailureclasses: dclasses, driverfailureactivations: dactivations): refused -> refused




tor pass64 { n: i64 } -> i64
pass64 -> n

tor set-control { xs: [32]i64, index: i64, value: i64 } -> [32]i64
set-control = capture { xs, index, value }
    ! as a |> captured { xs[@as(usize, @intCast(a.index))]: a.value }
    | captured r -> r.xs

tor ctl { xs: [32]i64, index: i64 } -> i64
ctl -> xs[@as(usize, @intCast(index))]

tor set32d { xs: [32]i64, index: i64, value: i64 } -> [32]i64
set32d = capture { xs, index, value }
    ! as a |> captured { xs[@as(usize, @intCast(a.index))]: a.value }
    | captured r -> r.xs

tor set64-fit { xs: [64]i64, index: i64, value: i64, fit: i64 } -> [64]i64
set64-fit = if(fit == 1)
    | then |> set64(xs, index, value): changed -> changed
    | else -> xs

// Generation-local receipt compaction. The newest generation's receipt rows
// stay because they are the evidence that prevents completed dispatch
// instances from being selected again; older generation rows have already
// completed and retire earliest. Row order is preserved.
tor compact-receipts-key { keepkey: i64, count: i64, inputnodes: [64]i64, inputdenotations: [64]i64, inputoutcomes: [64]i64, inputactivations: [64]i64 } -> { count: i64, nodes: [64]i64, denotations: [64]i64, outcomes: [64]i64, activations: [64]i64 }
compact-receipts-key = zero64(): zn0
    |> zero64(): zn1
    |> negative64(): zn2
    |> negative64(): zn3
    |> cap64(n: count): inputcount
    |> capture { count: 0[i64], nodes: zn0, denotations: zn1, outcomes: zn2, activations: zn3 }
    ! as a |> for(0..64)
        ! each ui |> cap64(n: @as(i64, @intCast(ui))): row
            |> at64(t: inputactivations, i: row): key
            |> at64(t: inputnodes, i: row): node
            |> at64(t: inputdenotations, i: row): denot
            |> at64(t: inputoutcomes, i: row): outcome
            |> cap64(n: a.count): outrow
            |> if(row < inputcount and key == keepkey)
                | then |> captured {
                    count: a.count + 1,
                    nodes[@as(usize, @intCast(outrow))]: node,
                    denotations[@as(usize, @intCast(outrow))]: denot,
                    outcomes[@as(usize, @intCast(outrow))]: outcome,
                    activations[@as(usize, @intCast(outrow))]: key
                }
                | else |> captured {
                    a.count,
                    a.nodes,
                    a.denotations,
                    a.outcomes,
                    a.activations
                }
    | captured r -> { r.count, r.nodes, r.denotations, r.outcomes, r.activations }

// Activation-row compaction with the same newest-generation retention rule.
tor compact-activations-key { keepkey: i64, count: i64, inputnodes: [64]i64, inputeffects: [64]i64, inputordinals: [64]i64, inputkeys: [64]i64, inputarms: [64]i64, inputdenotations: [64]i64, inputtags: [64]i64 } -> { count: i64, nodes: [64]i64, effects: [64]i64, ordinals: [64]i64, keys: [64]i64, arms: [64]i64, denotations: [64]i64, tags: [64]i64 }
compact-activations-key = zero64(): zn0
    |> zero64(): zn1
    |> zero64(): zn2
    |> zero64(): zn3
    |> zero64(): zn4
    |> zero64(): zn5
    |> zero64(): zn6
    |> cap64(n: count): inputcount
    |> capture { count: 0[i64], nodes: zn0, effects: zn1, ordinals: zn2, keys: zn3, arms: zn4, denotations: zn5, tags: zn6 }
    ! as a |> for(0..64)
        ! each ui |> cap64(n: @as(i64, @intCast(ui))): row
            |> at64(t: inputkeys, i: row): key
            |> at64(t: inputnodes, i: row): node
            |> at64(t: inputeffects, i: row): effect
            |> at64(t: inputordinals, i: row): ordinal
            |> at64(t: inputarms, i: row): arm
            |> at64(t: inputdenotations, i: row): denot
            |> at64(t: inputtags, i: row): tag
            |> cap64(n: a.count): outrow
            |> if(row < inputcount and key == keepkey)
                | then |> captured {
                    count: a.count + 1,
                    nodes[@as(usize, @intCast(outrow))]: node,
                    effects[@as(usize, @intCast(outrow))]: effect,
                    ordinals[@as(usize, @intCast(outrow))]: ordinal,
                    keys[@as(usize, @intCast(outrow))]: key,
                    arms[@as(usize, @intCast(outrow))]: arm,
                    denotations[@as(usize, @intCast(outrow))]: denot,
                    tags[@as(usize, @intCast(outrow))]: tag
                }
                | else |> captured {
                    a.count,
                    a.nodes,
                    a.effects,
                    a.ordinals,
                    a.keys,
                    a.arms,
                    a.denotations,
                    a.tags
                }
    | captured r -> { r.count, r.nodes, r.effects, r.ordinals, r.keys, r.arms, r.denotations, r.tags }


// Admission-drain selection skips activationless producer/terminal rows: the
// producing terminal receipt is not evaluator context until the wrapper
// returns, but generation-local handlers are already due inside the sink.
tor select-generation-dispatch-row { row: i64, dispatchcount: i64, dispatchnodes: [64]i64, dispatchactivations: [64]i64, receiptcount: i64, receiptnodes: [64]i64, receiptactivations: [64]i64 } -> i64
select-generation-dispatch-row = switch()
| [row >= dispatchcount or row >= 64] -> -1
| default |> cap64(n: row): rc
    |> at64(t: dispatchnodes, i: rc): node
    |> at64(t: dispatchactivations, i: rc): key
    |> receipt-key-hit(node, key, r: 0, receiptcount, receiptnodes, receiptactivations): answered
    |> if(answered == 1 or key < 0)
        | then |> select-generation-dispatch-row(row: row + 1, dispatchcount, dispatchnodes, dispatchactivations, receiptcount, receiptnodes, receiptactivations): selected -> selected
        | else -> row

// One stream-drain step. The first step admits exactly the one-row delivery
// window passed to the admission tor; later steps re-evaluate the same stream
// cursor with an empty window after each handler receipt. Handler invocation
// remains membrane-mediated, and any invocation-enclosed emission outside the
// producing stream is refused rather than recursively admitted.
tor stream-step { effect: i64, ordinal: i64, kind: i64, plainint: i64, producernode: i64, source: string, scope: string, captext: string, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, fieldnamestarts: [8]i64, fieldnameends: [8]i64, armoutcomes: [32]i64, armeffects: [32]i64, streamcontrol: [32]i64, prioractivationnodes: [64]i64, prioractivationeffects: [64]i64, prioractivationordinals: [64]i64, prioractivationkeys: [64]i64, prioractivationarms: [64]i64, prioractivationdenotations: [64]i64, prioractivationtags: [64]i64, receiptnodescontext: [64]i64, receiptdenotations: [64]i64, receiptoutcomes: [64]i64, receiptactivationscontext: [64]i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodesevidence: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivationsevidence: [64]i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, statecells: [4096]i64, statestorecounts: [32]i64, stateseeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64 } -> { streamcontrol: [32]i64, prioractivationnodes: [64]i64, prioractivationeffects: [64]i64, prioractivationordinals: [64]i64, prioractivationkeys: [64]i64, prioractivationarms: [64]i64, prioractivationdenotations: [64]i64, prioractivationtags: [64]i64, receiptnodescontext: [64]i64, receiptdenotations: [64]i64, receiptoutcomes: [64]i64, receiptactivationscontext: [64]i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodesevidence: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivationsevidence: [64]i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, statecells: [4096]i64, statestorecounts: [32]i64, stateseeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64 }
stream-step = ctl(xs: streamcontrol, index: 7): stopin
    |> zero32(): zw0
    |> zero32(): zw1
    |> zero32(): zw2
    |> zero32(): zw3
    |> zero32(): zw4
    |> set32d(xs: zw0, index: 0, value: producernode): windownodes
    |> set32d(xs: zw1, index: 0, value: effect): windoweffects
    |> set32d(xs: zw2, index: 0, value: ordinal): windowordinals
    |> set32d(xs: zw3, index: 0, value: plainint): windowdenotations
    |> set32d(xs: zw4, index: 0, value: kind): windowtags
    |> ctl(xs: streamcontrol, index: 11): firstwindow
    |> ctl(xs: streamcontrol, index: 0): watermarkin
    |> ctl(xs: streamcontrol, index: 2): priorcountin
    |> ctl(xs: streamcontrol, index: 3): receiptcountin
    |> ctl(xs: streamcontrol, index: 4): invocationcountin
    |> ctl(xs: streamcontrol, index: 5): receiptevidencecountin
    |> aburo/lowering:lowerexecution(source, mode: 1): lx
    |> aburo/evaluator:evaluate-stream(source, mode: 1, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, capfieldtext: captext, fieldnamestarts, fieldnameends, receiptcount: receiptcountin, receiptnodes: receiptnodescontext, receiptdenotations, receiptoutcomes, armoutcomes, prioractivationcount: priorcountin, prioractivationnodes, prioractivationeffects, prioractivationordinals, prioractivationkeys, prioractivationarms, prioractivationdenotations, prioractivationtags, streamwatermark: watermarkin, deliverycount: firstwindow, deliverynodes: windownodes, deliveryeffects: windoweffects, deliveryordinals: windowordinals, deliverydenotations: windowdenotations, deliverytags: windowtags, armeffects, receiptactivations: receiptactivationscontext, lx.staterootcount, lx.staterootnodes, lx.staterootkinds, lx.storecapacities, lx.staterootfieldcounts, lx.staterootseedexprs, lx.exprcount, lx.expropers, lx.exprlefts, lx.exprrights, lx.exprleafkinds, lx.exprleafstarts, lx.exprleafends, lx.exprleafroots, lx.exprleafslots, lx.exprleafindexexprs, lx.writecount, lx.writenodes, lx.writeordinals, lx.writeroots, lx.writepathkinds, lx.writepathslots, lx.writeindexexprs, lx.writerhsexprs, lx.writeblocks, priorcells: statecells, priorstorecounts: statestorecounts, priorseeded: stateseeded, lx.writeitems, lx.writepathstarts, startmutationcount: mutationcount, startmutationnodes: mutationnodes, startmutationactivations: mutationactivations, startmutationblocks: mutationblocks, startmutationroots: mutationroots, startmutationordinals: mutationordinals, startmutationdenotations: mutationdenotations, lx.seedrowcount, lx.seedrowcaptures, lx.seedrowordinals, lx.seedrowexprs): e
    |> ctl(xs: streamcontrol, index: 6): failureaccum
    |> append-failures(wcount: e.failurecount, index: 0, accumulated: failureaccum, dedupstatic: 0, sourcenodes: e.failurenodes, sourceclasses: e.failureclasses, sourceactivations: e.failureactivations, outnodes: evalfailurenodes, outclasses: evalfailureclasses): fmerged
    |> first-duplicate-key-row(row: 0, e.dispatchcount, e.dispatchnodes, e.dispatchactivations): duplicate-row
    |> select-generation-dispatch-row(row: 0, e.dispatchcount, e.dispatchnodes, e.dispatchactivations, receiptcount: receiptcountin, receiptnodes: receiptnodescontext, receiptactivations: receiptactivationscontext): selected
    |> set-control(xs: streamcontrol, index: 0, value: e.streamwatermark): c0
    |> set-control(xs: c0, index: 1, value: e.nextgeneration): c1
    |> set-control(xs: c1, index: 2, value: e.activationcount): c2
    |> set-control(xs: c2, index: 6, value: fmerged.count): c3
    |> set-control(xs: c3, index: 11, value: 0): cbase
    |> if(stopin == 1)
        | then -> { streamcontrol, prioractivationnodes, prioractivationeffects, prioractivationordinals, prioractivationkeys, prioractivationarms, prioractivationdenotations, prioractivationtags, receiptnodescontext, receiptdenotations, receiptoutcomes, receiptactivationscontext, invocationnodes, invocationcaps, invocationactivations, receiptnodesevidence, receiptkinds, receiptplainints, receiptactivationsevidence, evalfailurenodes, evalfailureclasses, statecells, statestorecounts, stateseeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations }
        | else |> if(duplicate-row >= 0)
            | then |> cap64(n: duplicate-row): dr
                |> at64(t: e.dispatchnodes, i: dr): badnode
                |> at64(t: e.dispatchactivations, i: dr): badkey
                |> set-control(xs: cbase, index: 7, value: 1): cf0
                |> set-control(xs: cf0, index: 8, value: badnode): cf1
                |> set-control(xs: cf1, index: 9, value: 1): cf2
                |> set-control(xs: cf2, index: 10, value: badkey): cfailure -> { streamcontrol: cfailure, prioractivationnodes: e.activationnodes, prioractivationeffects: e.activationeffects, prioractivationordinals: e.activationordinals, prioractivationkeys: e.activationkeys, prioractivationarms: e.activationarms, prioractivationdenotations: e.activationdenotations, prioractivationtags: e.activationtags, receiptnodescontext, receiptdenotations, receiptoutcomes, receiptactivationscontext, invocationnodes, invocationcaps, invocationactivations, receiptnodesevidence, receiptkinds, receiptplainints, receiptactivationsevidence, evalfailurenodes: fmerged.nodes, evalfailureclasses: fmerged.classes, statecells: e.cells, statestorecounts: e.storecounts, stateseeded: e.seeded, e.mutationcount, e.mutationnodes, e.mutationactivations, e.mutationblocks, e.mutationroots, e.mutationordinals, e.mutationdenotations }
            | else |> if(selected >= 0)
                    | then |> cap64(n: selected): sr
                        |> at64(t: e.dispatchactivations, i: sr): generation
                        |> if(generation >= 0)
                            | then |> if(receiptcountin < 64)
                                | then |> zero8(): zf
                                    |> zero8(): zp
                                    |> at64(t: e.dispatchcaps, i: sr): capability
                                    |> at8(t: capfieldbase, i: capability): fieldbase
                                    |> collect-args(e.dargcount, index: 0, dispatchrow: selected, fieldbase, e.dargdispatch, e.dargfieldrows, e.dargdenotations, outcount: 0, fieldrows: zf, plainints: zp): args
                                    |> ones8(): kinds
                                    |> at64(t: e.dispatchnodes, i: sr): node
                                    |> aburo/membrane:invoke(scope, node, capability, argcount: args.count, args.fieldrows, kinds, args.plainints): receipt
                                    |> correlated-fit(receiptnode: receipt.node, node): correlated
                                    |> pass64(n: if(correlated == 1 and receipt.deliverycount == 0) 0 else 5): invokefailure
                                    |> pass64(n: if(invocationcountin < 64) 1 else 0): invocationwrite
                                    |> set64-fit(xs: invocationnodes, index: invocationcountin, value: node, fit: invocationwrite): invocationnodes2
                                    |> set64-fit(xs: invocationcaps, index: invocationcountin, value: capability, fit: invocationwrite): invocationcaps2
                                    |> set64-fit(xs: invocationactivations, index: invocationcountin, value: generation, fit: invocationwrite): invocationactivations2
                                    |> set-control(xs: cbase, index: 4, value: invocationcountin + 1): cinvoke
                                    |> if(invokefailure != 0)
                                        | then |> set-control(xs: cinvoke, index: 7, value: 1): ci0
                                            |> set-control(xs: ci0, index: 8, value: node): ci1
                                            |> set-control(xs: ci1, index: 9, value: invokefailure): ci2
                                            |> set-control(xs: ci2, index: 10, value: generation): cifailure -> { streamcontrol: cifailure, prioractivationnodes: e.activationnodes, prioractivationeffects: e.activationeffects, prioractivationordinals: e.activationordinals, prioractivationkeys: e.activationkeys, prioractivationarms: e.activationarms, prioractivationdenotations: e.activationdenotations, prioractivationtags: e.activationtags, receiptnodescontext, receiptdenotations, receiptoutcomes, receiptactivationscontext, invocationnodes: invocationnodes2, invocationcaps: invocationcaps2, invocationactivations: invocationactivations2, receiptnodesevidence, receiptkinds, receiptplainints, receiptactivationsevidence, evalfailurenodes: fmerged.nodes, evalfailureclasses: fmerged.classes, statecells: e.cells, statestorecounts: e.storecounts, stateseeded: e.seeded, e.mutationcount, e.mutationnodes, e.mutationactivations, e.mutationblocks, e.mutationroots, e.mutationordinals, e.mutationdenotations }
                                        | else |> pass64(n: if(receiptevidencecountin < 64) 1 else 0): receiptwrite
                                            |> set64(xs: receiptnodescontext, index: receiptcountin, value: receipt.node): receiptnodescontext2
                                            |> set64(xs: receiptdenotations, index: receiptcountin, value: receipt.plainint): receiptdenotations2
                                            |> set64(xs: receiptoutcomes, index: receiptcountin, value: receipt.outcome): receiptoutcomes2
                                            |> set64(xs: receiptactivationscontext, index: receiptcountin, value: generation): receiptactivationscontext2
                                            |> set64-fit(xs: receiptnodesevidence, index: receiptevidencecountin, value: receipt.node, fit: receiptwrite): receiptnodesevidence2
                                            |> set64-fit(xs: receiptkinds, index: receiptevidencecountin, value: receipt.kind, fit: receiptwrite): receiptkinds2
                                            |> set64-fit(xs: receiptplainints, index: receiptevidencecountin, value: receipt.plainint, fit: receiptwrite): receiptplainints2
                                            |> set64-fit(xs: receiptactivationsevidence, index: receiptevidencecountin, value: generation, fit: receiptwrite): receiptactivationsevidence2
                                            |> set-control(xs: cinvoke, index: 3, value: receiptcountin + 1): cs0
                                            |> set-control(xs: cs0, index: 5, value: receiptevidencecountin + 1): csuccess -> { streamcontrol: csuccess, prioractivationnodes: e.activationnodes, prioractivationeffects: e.activationeffects, prioractivationordinals: e.activationordinals, prioractivationkeys: e.activationkeys, prioractivationarms: e.activationarms, prioractivationdenotations: e.activationdenotations, prioractivationtags: e.activationtags, receiptnodescontext: receiptnodescontext2, receiptdenotations: receiptdenotations2, receiptoutcomes: receiptoutcomes2, receiptactivationscontext: receiptactivationscontext2, invocationnodes: invocationnodes2, invocationcaps: invocationcaps2, invocationactivations: invocationactivations2, receiptnodesevidence: receiptnodesevidence2, receiptkinds: receiptkinds2, receiptplainints: receiptplainints2, receiptactivationsevidence: receiptactivationsevidence2, evalfailurenodes: fmerged.nodes, evalfailureclasses: fmerged.classes, statecells: e.cells, statestorecounts: e.storecounts, stateseeded: e.seeded, e.mutationcount, e.mutationnodes, e.mutationactivations, e.mutationblocks, e.mutationroots, e.mutationordinals, e.mutationdenotations }
                                | else |> at64(t: e.dispatchnodes, i: sr): capacitynode
                                    |> set-control(xs: cbase, index: 7, value: 1): cc0
                                    |> set-control(xs: cc0, index: 8, value: capacitynode): cc1
                                    |> set-control(xs: cc1, index: 9, value: 2): cc2
                                    |> set-control(xs: cc2, index: 10, value: generation): ccapacity -> { streamcontrol: ccapacity, prioractivationnodes: e.activationnodes, prioractivationeffects: e.activationeffects, prioractivationordinals: e.activationordinals, prioractivationkeys: e.activationkeys, prioractivationarms: e.activationarms, prioractivationdenotations: e.activationdenotations, prioractivationtags: e.activationtags, receiptnodescontext, receiptdenotations, receiptoutcomes, receiptactivationscontext, invocationnodes, invocationcaps, invocationactivations, receiptnodesevidence, receiptkinds, receiptplainints, receiptactivationsevidence, evalfailurenodes: fmerged.nodes, evalfailureclasses: fmerged.classes, statecells: e.cells, statestorecounts: e.storecounts, stateseeded: e.seeded, e.mutationcount, e.mutationnodes, e.mutationactivations, e.mutationblocks, e.mutationroots, e.mutationordinals, e.mutationdenotations }
                            | else |> set-control(xs: cbase, index: 7, value: 1): cstaticstop -> { streamcontrol: cstaticstop, prioractivationnodes: e.activationnodes, prioractivationeffects: e.activationeffects, prioractivationordinals: e.activationordinals, prioractivationkeys: e.activationkeys, prioractivationarms: e.activationarms, prioractivationdenotations: e.activationdenotations, prioractivationtags: e.activationtags, receiptnodescontext, receiptdenotations, receiptoutcomes, receiptactivationscontext, invocationnodes, invocationcaps, invocationactivations, receiptnodesevidence, receiptkinds, receiptplainints, receiptactivationsevidence, evalfailurenodes: fmerged.nodes, evalfailureclasses: fmerged.classes, statecells: e.cells, statestorecounts: e.storecounts, stateseeded: e.seeded, e.mutationcount, e.mutationnodes, e.mutationactivations, e.mutationblocks, e.mutationroots, e.mutationordinals, e.mutationdenotations }
                    | else |> set-control(xs: cbase, index: 7, value: 1): cemptystop -> { streamcontrol: cemptystop, prioractivationnodes: e.activationnodes, prioractivationeffects: e.activationeffects, prioractivationordinals: e.activationordinals, prioractivationkeys: e.activationkeys, prioractivationarms: e.activationarms, prioractivationdenotations: e.activationdenotations, prioractivationtags: e.activationtags, receiptnodescontext, receiptdenotations, receiptoutcomes, receiptactivationscontext, invocationnodes, invocationcaps, invocationactivations, receiptnodesevidence, receiptkinds, receiptplainints, receiptactivationsevidence, evalfailurenodes: fmerged.nodes, evalfailureclasses: fmerged.classes, statecells: e.cells, statestorecounts: e.storecounts, stateseeded: e.seeded, e.mutationcount, e.mutationnodes, e.mutationactivations, e.mutationblocks, e.mutationroots, e.mutationordinals, e.mutationdenotations }

// Recursive drain bounded by the fixed 64-row evaluator schedule. A streaming
// program always has at least the activationless producer row in that schedule,
// so at most 63 generation-local rows can be live before the evaluator itself
// refuses schedule overflow; depth 63 is therefore enough to observe the quiet
// row after a maximum valid generation. Recursion stops as soon as stream-step
// marks the generation drained, so a quiet row does not pay for all 64 slots.
tor stream-drain { depth: i64, effect: i64, ordinal: i64, kind: i64, plainint: i64, producernode: i64, source: string, scope: string, captext: string, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, fieldnamestarts: [8]i64, fieldnameends: [8]i64, armoutcomes: [32]i64, armeffects: [32]i64, streamcontrol: [32]i64, prioractivationnodes: [64]i64, prioractivationeffects: [64]i64, prioractivationordinals: [64]i64, prioractivationkeys: [64]i64, prioractivationarms: [64]i64, prioractivationdenotations: [64]i64, prioractivationtags: [64]i64, receiptnodescontext: [64]i64, receiptdenotations: [64]i64, receiptoutcomes: [64]i64, receiptactivationscontext: [64]i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodesevidence: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivationsevidence: [64]i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, statecells: [4096]i64, statestorecounts: [32]i64, stateseeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64 } -> { streamcontrol: [32]i64, prioractivationnodes: [64]i64, prioractivationeffects: [64]i64, prioractivationordinals: [64]i64, prioractivationkeys: [64]i64, prioractivationarms: [64]i64, prioractivationdenotations: [64]i64, prioractivationtags: [64]i64, receiptnodescontext: [64]i64, receiptdenotations: [64]i64, receiptoutcomes: [64]i64, receiptactivationscontext: [64]i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodesevidence: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivationsevidence: [64]i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, statecells: [4096]i64, statestorecounts: [32]i64, stateseeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64 }
stream-drain = ctl(xs: streamcontrol, index: 7): stopin
    |> if(depth >= 64 or stopin == 1)
        | then -> { streamcontrol, prioractivationnodes, prioractivationeffects, prioractivationordinals, prioractivationkeys, prioractivationarms, prioractivationdenotations, prioractivationtags, receiptnodescontext, receiptdenotations, receiptoutcomes, receiptactivationscontext, invocationnodes, invocationcaps, invocationactivations, receiptnodesevidence, receiptkinds, receiptplainints, receiptactivationsevidence, evalfailurenodes, evalfailureclasses, statecells, statestorecounts, stateseeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations }
        | else |> stream-step(effect, ordinal, kind, plainint, producernode, source, scope, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, fieldnamestarts, fieldnameends, armoutcomes, armeffects, streamcontrol, prioractivationnodes, prioractivationeffects, prioractivationordinals, prioractivationkeys, prioractivationarms, prioractivationdenotations, prioractivationtags, receiptnodescontext, receiptdenotations, receiptoutcomes, receiptactivationscontext, invocationnodes, invocationcaps, invocationactivations, receiptnodesevidence, receiptkinds, receiptplainints, receiptactivationsevidence, evalfailurenodes, evalfailureclasses, statecells, statestorecounts, stateseeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations): stepped
            |> stream-drain(depth: depth + 1, effect, ordinal, kind, plainint, producernode, source, scope, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, fieldnamestarts, fieldnameends, armoutcomes, armeffects, stepped.streamcontrol, stepped.prioractivationnodes, stepped.prioractivationeffects, stepped.prioractivationordinals, stepped.prioractivationkeys, stepped.prioractivationarms, stepped.prioractivationdenotations, stepped.prioractivationtags, stepped.receiptnodescontext, stepped.receiptdenotations, stepped.receiptoutcomes, stepped.receiptactivationscontext, stepped.invocationnodes, stepped.invocationcaps, stepped.invocationactivations, stepped.receiptnodesevidence, stepped.receiptkinds, stepped.receiptplainints, stepped.receiptactivationsevidence, stepped.evalfailurenodes, stepped.evalfailureclasses, stepped.statecells, stepped.statestorecounts, stepped.stateseeded, stepped.mutationcount, stepped.mutationnodes, stepped.mutationactivations, stepped.mutationblocks, stepped.mutationroots, stepped.mutationordinals, stepped.mutationdenotations): drained -> drained

// Compact only a normally drained generation. Failure evidence is never
// compacted into a different shape; it remains exactly the state at which the
// refusal occurred.
tor compact-stream-state { streamcontrol: [32]i64, prioractivationnodes: [64]i64, prioractivationeffects: [64]i64, prioractivationordinals: [64]i64, prioractivationkeys: [64]i64, prioractivationarms: [64]i64, prioractivationdenotations: [64]i64, prioractivationtags: [64]i64, receiptnodescontext: [64]i64, receiptdenotations: [64]i64, receiptoutcomes: [64]i64, receiptactivationscontext: [64]i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodesevidence: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivationsevidence: [64]i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, statecells: [4096]i64, statestorecounts: [32]i64, stateseeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64 } -> { streamcontrol: [32]i64, prioractivationnodes: [64]i64, prioractivationeffects: [64]i64, prioractivationordinals: [64]i64, prioractivationkeys: [64]i64, prioractivationarms: [64]i64, prioractivationdenotations: [64]i64, prioractivationtags: [64]i64, receiptnodescontext: [64]i64, receiptdenotations: [64]i64, receiptoutcomes: [64]i64, receiptactivationscontext: [64]i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodesevidence: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivationsevidence: [64]i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, statecells: [4096]i64, statestorecounts: [32]i64, stateseeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64 }
compact-stream-state = ctl(xs: streamcontrol, index: 1): nextgeneration
    |> ctl(xs: streamcontrol, index: 2): priorcount
    |> ctl(xs: streamcontrol, index: 3): receiptcount
    |> ctl(xs: streamcontrol, index: 6): evalfailurecount
    |> ctl(xs: streamcontrol, index: 7): stop
    |> ctl(xs: streamcontrol, index: 9): failureclass
    |> pass64(n: nextgeneration - 1): keepkey
    |> if(stop == 1 and failureclass == 0 and evalfailurecount == 0 and keepkey >= 0)
        | then |> compact-activations-key(keepkey, count: priorcount, inputnodes: prioractivationnodes, inputeffects: prioractivationeffects, inputordinals: prioractivationordinals, inputkeys: prioractivationkeys, inputarms: prioractivationarms, inputdenotations: prioractivationdenotations, inputtags: prioractivationtags): ac
            |> compact-receipts-key(keepkey, count: receiptcount, inputnodes: receiptnodescontext, inputdenotations: receiptdenotations, inputoutcomes: receiptoutcomes, inputactivations: receiptactivationscontext): rc
            |> set-control(xs: streamcontrol, index: 2, value: ac.count): ccompact
            |> set-control(xs: ccompact, index: 3, value: rc.count): ccompact2 -> { streamcontrol: ccompact2, prioractivationnodes: ac.nodes, prioractivationeffects: ac.effects, prioractivationordinals: ac.ordinals, prioractivationkeys: ac.keys, prioractivationarms: ac.arms, prioractivationdenotations: ac.denotations, prioractivationtags: ac.tags, receiptnodescontext: rc.nodes, receiptdenotations: rc.denotations, receiptoutcomes: rc.outcomes, receiptactivationscontext: rc.activations, invocationnodes, invocationcaps, invocationactivations, receiptnodesevidence, receiptkinds, receiptplainints, receiptactivationsevidence, evalfailurenodes, evalfailureclasses, statecells, statestorecounts, stateseeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations }
        | else -> { streamcontrol, prioractivationnodes, prioractivationeffects, prioractivationordinals, prioractivationkeys, prioractivationarms, prioractivationdenotations, prioractivationtags, receiptnodescontext, receiptdenotations, receiptoutcomes, receiptactivationscontext, invocationnodes, invocationcaps, invocationactivations, receiptnodesevidence, receiptkinds, receiptplainints, receiptactivationsevidence, evalfailurenodes, evalfailureclasses, statecells, statestorecounts, stateseeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations }

// Compiler-owned streaming admission tor. The first four input fields are the
// substrate delivery plane; every remaining input is driver state projected
// through the generated `stream-admission-stream` wrapper. Control scalars are
// packed in fixed row order: 0 watermark, 1 next generation, 2 prior activation
// count, 3 receipt-context count, 4 invocation count, 5 receipt-evidence count,
// 6 evaluator failure count, 7 drain stop, 8/9/10 driver failure node/class/
// activation, 11 first-window flag. The tor validates the one-delivery window,
// drains every due generation-local handler through the membrane before
// returning, and compacts completed generations to their newest key row.
[admission]pub tor stream-admission { effect: i64, ordinal: i64, kind: i64, plainint: i64, source: string, scope: string, captext: string, producernode: i64, streamcontrol: [32]i64, prioractivationnodes: [64]i64, prioractivationeffects: [64]i64, prioractivationordinals: [64]i64, prioractivationkeys: [64]i64, prioractivationarms: [64]i64, prioractivationdenotations: [64]i64, prioractivationtags: [64]i64, receiptnodescontext: [64]i64, receiptdenotations: [64]i64, receiptoutcomes: [64]i64, receiptactivationscontext: [64]i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodesevidence: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivationsevidence: [64]i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, statecells: [4096]i64, statestorecounts: [32]i64, stateseeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64 } -> { source: string, scope: string, captext: string, producernode: i64, streamcontrol: [32]i64, prioractivationnodes: [64]i64, prioractivationeffects: [64]i64, prioractivationordinals: [64]i64, prioractivationkeys: [64]i64, prioractivationarms: [64]i64, prioractivationdenotations: [64]i64, prioractivationtags: [64]i64, receiptnodescontext: [64]i64, receiptdenotations: [64]i64, receiptoutcomes: [64]i64, receiptactivationscontext: [64]i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodesevidence: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivationsevidence: [64]i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, statecells: [4096]i64, statestorecounts: [32]i64, stateseeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64 }
stream-admission = ctl(xs: streamcontrol, index: 0): watermarkin
    |> ctl(xs: streamcontrol, index: 9): failurein
    |> pass64(n: if(failurein != 0) 1 else 0): hardstop
    |> pass64(n: if(hardstop == 0 and (kind != 1 or ordinal != watermarkin)) 1 else 0): invalid
    |> pass64(n: invalid * (1 - hardstop)): badadmission
    |> pass64(n: hardstop + badadmission): newstop
    |> pass64(n: failurein * (1 - badadmission) + 3 * badadmission): newfailure
    |> pass64(n: if(badadmission == 1) producernode else 0): failurenodecandidate
    |> pass64(n: if(badadmission == 1) -1 else 0): failureactivationcandidate
    |> set-control(xs: streamcontrol, index: 7, value: newstop): cv0
    |> set-control(xs: cv0, index: 8, value: failurenodecandidate): cv1
    |> set-control(xs: cv1, index: 9, value: newfailure): cv2
    |> set-control(xs: cv2, index: 10, value: failureactivationcandidate): cv3
    |> set-control(xs: cv3, index: 11, value: 1): cvalidated
    |> aburo/lowering:lower(source, mode: 1): l
    |> aburo/vocabulary:derive(manifest: captext): vocab
    |> aburo/contract:derive(manifest: captext, source, vocab.capcount, l.armcount, l.armoverflow, l.armitems, l.armkinds, armnamestarts: l.namestarts, armnameends: l.nameends, l.nodecount, l.nodeitems, l.nodearms, l.nodeverbstarts, l.nodeverbends): derived
    |> stream-drain(depth: 0, effect, ordinal, kind, plainint, producernode, source, scope, captext, vocab.capcount, vocab.capnamestarts, vocab.capnameends, vocab.capfieldbase, vocab.capfieldcounts, vocab.fieldnamestarts, vocab.fieldnameends, derived.armoutcomes, derived.armeffects, streamcontrol: cvalidated, prioractivationnodes, prioractivationeffects, prioractivationordinals, prioractivationkeys, prioractivationarms, prioractivationdenotations, prioractivationtags, receiptnodescontext, receiptdenotations, receiptoutcomes, receiptactivationscontext, invocationnodes, invocationcaps, invocationactivations, receiptnodesevidence, receiptkinds, receiptplainints, receiptactivationsevidence, evalfailurenodes, evalfailureclasses, statecells, statestorecounts, stateseeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations): drained0
    |> compact-stream-state(drained0.streamcontrol, drained0.prioractivationnodes, drained0.prioractivationeffects, drained0.prioractivationordinals, drained0.prioractivationkeys, drained0.prioractivationarms, drained0.prioractivationdenotations, drained0.prioractivationtags, drained0.receiptnodescontext, drained0.receiptdenotations, drained0.receiptoutcomes, drained0.receiptactivationscontext, drained0.invocationnodes, drained0.invocationcaps, drained0.invocationactivations, drained0.receiptnodesevidence, drained0.receiptkinds, drained0.receiptplainints, drained0.receiptactivationsevidence, drained0.evalfailurenodes, drained0.evalfailureclasses, drained0.statecells, drained0.statestorecounts, drained0.stateseeded, drained0.mutationcount, drained0.mutationnodes, drained0.mutationactivations, drained0.mutationblocks, drained0.mutationroots, drained0.mutationordinals, drained0.mutationdenotations): compacted -> { source, scope, captext, producernode, compacted.streamcontrol, compacted.prioractivationnodes, compacted.prioractivationeffects, compacted.prioractivationordinals, compacted.prioractivationkeys, compacted.prioractivationarms, compacted.prioractivationdenotations, compacted.prioractivationtags, compacted.receiptnodescontext, compacted.receiptdenotations, compacted.receiptoutcomes, compacted.receiptactivationscontext, compacted.invocationnodes, compacted.invocationcaps, compacted.invocationactivations, compacted.receiptnodesevidence, compacted.receiptkinds, compacted.receiptplainints, compacted.receiptactivationsevidence, compacted.evalfailurenodes, compacted.evalfailureclasses, compacted.statecells, compacted.statestorecounts, compacted.stateseeded, compacted.mutationcount, compacted.mutationnodes, compacted.mutationactivations, compacted.mutationblocks, compacted.mutationroots, compacted.mutationordinals, compacted.mutationdenotations }

// The loop owns only selection/correlation. Evaluation owns schedule order;
// the membrane owns invocation. `driverfailure` class 1 is duplicate dispatch
// instance-key evidence, class 2 is fixed receipt-capacity exhaustion, and
// classes 3/4/5/6 are malformed-ordinal, duplicate-ordinal, uncorrelated,
// and delivery-capacity admission refusals; class 7 is expression-plane
// incompleteness before evaluation. All are lane-internal integer encodings,
// not final public vocabulary.
tor driver-loop { source: string, scope: string, captext: string, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, capfieldtext: string, fieldnamestarts: [8]i64, fieldnameends: [8]i64, armoutcomes: [32]i64, deliverycount: i64, deliverynodes: [32]i64, deliveryeffects: [32]i64, deliveryordinals: [32]i64, deliverydenotations: [32]i64, deliverytags: [32]i64, armeffects: [32]i64, parseverdict: i64, loweringnodecount: i64, receiptcount: i64, receiptnodescontext: [64]i64, receiptdenotations: [64]i64, receiptoutcomes: [64]i64, receiptactivationscontext: [64]i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodesevidence: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivationsevidence: [64]i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
driver-loop = aburo/evaluator:evaluate(source, mode: 1, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, capfieldtext, fieldnamestarts, fieldnameends, receiptcount, receiptnodes: receiptnodescontext, receiptdenotations, receiptoutcomes, armoutcomes, deliverycount, deliverynodes, deliveryeffects, deliveryordinals, deliverydenotations, deliverytags, armeffects, receiptactivations: receiptactivationscontext): e
    |> first-duplicate-key-row(row: 0, e.dispatchcount, e.dispatchnodes, e.dispatchactivations): duplicate-row
    |> select-dispatch-row(row: 0, e.dispatchcount, e.dispatchnodes, e.dispatchactivations, receiptcount, receiptnodes: receiptnodescontext, receiptactivations: receiptactivationscontext): selected
    |> if(duplicate-row >= 0)
        | then |> cap64(n: duplicate-row): dr
            |> at64(t: e.dispatchnodes, i: dr): badnode
            |> at64(t: e.dispatchactivations, i: dr): badkey
            |> terminal(parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, invocationactivations, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, e.failurecount, selected: -1, failurenodes64: e.failurenodes, failureclasses64: e.failureclasses, driverfailurecount: 1, driverfailurenode: badnode, driverfailureclass: 1, driverfailureactivation: badkey): unruly -> unruly
        | else |> if(selected >= 0 and receiptcount < 64)
            | then |> zero8(): zf
                |> zero8(): zp
                |> cap64(n: selected): sr
                |> at64(t: e.dispatchcaps, i: sr): capability
                |> at8(t: capfieldbase, i: capability): fieldbase
                |> collect-args(e.dargcount, index: 0, dispatchrow: selected, fieldbase, e.dargdispatch, e.dargfieldrows, e.dargdenotations, outcount: 0, fieldrows: zf, plainints: zp): args
                |> ones8(): kinds
                |> at64(t: e.dispatchnodes, i: sr): node
                |> at64(t: e.dispatchactivations, i: sr): generation
                |> aburo/membrane:invoke(scope, node, capability, argcount: args.count, args.fieldrows, kinds, args.plainints): receipt
                |> correlated-fit(receiptnode: receipt.node, node): correlated
                |> admit-batch(producernode: node, batchcount: receipt.deliverycount, batcheffects: receipt.deliveryeffects, batchordinals: receipt.deliveryordinals, batchkinds: receipt.deliverykinds, batchplainints: receipt.deliveryplainints, correlated, deliverycount, deliverynodes, deliveryeffects, deliveryordinals, deliverydenotations, deliverytags): admitted
                |> set64(xs: invocationnodes, index: invocationcount, value: node): invocationnodes2
                |> set64(xs: invocationcaps, index: invocationcount, value: capability): invocationcaps2
                |> set64(xs: invocationactivations, index: invocationcount, value: generation): invocationactivations2
                |> if(admitted.failureclass != 0)
                    | then |> terminal(parseverdict, loweringnodecount, invocationcount: invocationcount + 1, invocationnodes: invocationnodes2, invocationcaps: invocationcaps2, invocationactivations: invocationactivations2, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, e.failurecount, selected, failurenodes64: e.failurenodes, failureclasses64: e.failureclasses, driverfailurecount: 1, driverfailurenode: node, driverfailureclass: admitted.failureclass, driverfailureactivation: generation): admissionstop -> admissionstop
                    | else |> set64(xs: receiptnodescontext, index: receiptcount, value: receipt.node): receiptnodescontext2
                        |> set64(xs: receiptdenotations, index: receiptcount, value: receipt.plainint): receiptdenotations2
                        |> set64(xs: receiptoutcomes, index: receiptcount, value: receipt.outcome): receiptoutcomes2
                        |> set64(xs: receiptactivationscontext, index: receiptcount, value: generation): receiptactivationscontext2
                        |> set64(xs: receiptnodesevidence, index: receiptcount, value: receipt.node): receiptnodesevidence2
                        |> set64(xs: receiptkinds, index: receiptcount, value: receipt.kind): receiptkinds2
                        |> set64(xs: receiptplainints, index: receiptcount, value: receipt.plainint): receiptplainints2
                        |> set64(xs: receiptactivationsevidence, index: receiptcount, value: generation): receiptactivationsevidence2
                        |> driver-loop(source, scope, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, capfieldtext, fieldnamestarts, fieldnameends, armoutcomes, deliverycount: admitted.count, deliverynodes: admitted.nodes, deliveryeffects: admitted.effects, deliveryordinals: admitted.ordinals, deliverydenotations: admitted.denotations, deliverytags: admitted.tags, armeffects, parseverdict, loweringnodecount, receiptcount: receiptcount + 1, receiptnodescontext: receiptnodescontext2, receiptdenotations: receiptdenotations2, receiptoutcomes: receiptoutcomes2, receiptactivationscontext: receiptactivationscontext2, invocationcount: invocationcount + 1, invocationnodes: invocationnodes2, invocationcaps: invocationcaps2, invocationactivations: invocationactivations2, receiptnodesevidence: receiptnodesevidence2, receiptkinds: receiptkinds2, receiptplainints: receiptplainints2, receiptactivationsevidence: receiptactivationsevidence2): continued -> continued
            | else |> if(selected >= 0)
                | then |> cap64(n: selected): csr
                    |> at64(t: e.dispatchnodes, i: csr): capacitynode
                    |> at64(t: e.dispatchactivations, i: csr): capacitykey
                    |> terminal(parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, invocationactivations, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, e.failurecount, selected, failurenodes64: e.failurenodes, failureclasses64: e.failureclasses, driverfailurecount: 1, driverfailurenode: capacitynode, driverfailureclass: 2, driverfailureactivation: capacitykey): capacitystop -> capacitystop
                | else |> terminal(parseverdict, loweringnodecount, invocationcount, invocationnodes, invocationcaps, invocationactivations, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, e.failurecount, selected, failurenodes64: e.failurenodes, failureclasses64: e.failureclasses, driverfailurecount: 0, driverfailurenode: 0, driverfailureclass: 0, driverfailureactivation: -1): done -> done


tor arr32id { xs: [32]i64 } -> [32]i64
arr32id -> xs

tor any-effect-arm { row: i64, armeffects: [32]i64 } -> i64
any-effect-arm = switch()
| [row >= 32] -> 0
| default |> at32d(t: armeffects, i: row): effect
    |> if(effect >= 0)
        | then -> 1
        | else |> any-effect-arm(row: row + 1, armeffects): found -> found

// Initial streaming-driver state. Row zero of invocation and receipt evidence
// is reserved for the producing invocation before its wrapper starts; handler
// rows admitted synchronously therefore begin at row one even though the
// producer terminal receipt is written back into row zero only when the
// generated stream wrapper returns.
tor initial-stream-state { } -> { streamcontrol: [32]i64, prioractivationnodes: [64]i64, prioractivationeffects: [64]i64, prioractivationordinals: [64]i64, prioractivationkeys: [64]i64, prioractivationarms: [64]i64, prioractivationdenotations: [64]i64, prioractivationtags: [64]i64, receiptnodescontext: [64]i64, receiptdenotations: [64]i64, receiptoutcomes: [64]i64, receiptactivationscontext: [64]i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodesevidence: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivationsevidence: [64]i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, statecells: [4096]i64, statestorecounts: [32]i64, stateseeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64 }
initial-stream-state = zero32(): c0
    |> set-control(xs: c0, index: 4, value: 1): c1
    |> set-control(xs: c1, index: 5, value: 1): c2
    |> set-control(xs: c2, index: 11, value: 1): streamcontrol
    |> zero64(): prioractivationnodes
    |> zero64(): prioractivationeffects
    |> zero64(): prioractivationordinals
    |> zero64(): prioractivationkeys
    |> zero64(): prioractivationarms
    |> zero64(): prioractivationdenotations
    |> zero64(): prioractivationtags
    |> zero64(): receiptnodescontext
    |> zero64(): receiptdenotations
    |> negative64(): receiptoutcomes
    |> negative64(): receiptactivationscontext
    |> zero64(): invocationnodes
    |> zero64(): invocationcaps
    |> negative64(): invocationactivations
    |> zero64(): receiptnodesevidence
    |> zero64(): receiptkinds
    |> zero64(): receiptplainints
    |> negative64(): receiptactivationsevidence
    |> zero64(): evalfailurenodes
    |> zero64(): evalfailureclasses
    |> zeroc(): zstatecells
    |> zero32(): zstatecounts
    |> zero32(): zstateseeded
    |> zero64(): zmut -> { streamcontrol, prioractivationnodes, prioractivationeffects, prioractivationordinals, prioractivationkeys, prioractivationarms, prioractivationdenotations, prioractivationtags, receiptnodescontext, receiptdenotations, receiptoutcomes, receiptactivationscontext, invocationnodes, invocationcaps, invocationactivations, receiptnodesevidence, receiptkinds, receiptplainints, receiptactivationsevidence, evalfailurenodes, evalfailureclasses, statecells: zstatecells, statestorecounts: zstatecounts, stateseeded: zstateseeded, mutationcount: 0, mutationnodes: zmut, mutationactivations: zmut, mutationblocks: zmut, mutationroots: zmut, mutationordinals: zmut, mutationdenotations: zmut }

// Tail of a streaming execution after the generated admission wrapper returns.
// The producer terminal receipt is first written into the reserved evidence row
// zero and appended to evaluator receipt context; after that only activationless
// schedule instances may be invoked here. Generation-local rows left due at this
// boundary are evidence that admission did not drain them and refuse loudly.
tor driver-stream-tail { parseverdict: i64, loweringnodecount: i64, source: string, scope: string, captext: string, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, fieldnamestarts: [8]i64, fieldnameends: [8]i64, armoutcomes: [32]i64, armeffects: [32]i64, producerpending: i64, producernode: i64, terminalkind: i64, terminalplainint: i64, terminaloutcome: i64, streamcontrol: [32]i64, prioractivationnodes: [64]i64, prioractivationeffects: [64]i64, prioractivationordinals: [64]i64, prioractivationkeys: [64]i64, prioractivationarms: [64]i64, prioractivationdenotations: [64]i64, prioractivationtags: [64]i64, receiptnodescontext: [64]i64, receiptdenotations: [64]i64, receiptoutcomes: [64]i64, receiptactivationscontext: [64]i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodesevidence: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivationsevidence: [64]i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, statecells: [4096]i64, statestorecounts: [32]i64, stateseeded: [32]i64, mutationcount: i64, mutationnodes: [64]i64, mutationactivations: [64]i64, mutationblocks: [64]i64, mutationroots: [64]i64, mutationordinals: [64]i64, mutationdenotations: [64]i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
driver-stream-tail = ctl(xs: streamcontrol, index: 0): watermarkin
    |> ctl(xs: streamcontrol, index: 2): priorcountin
    |> ctl(xs: streamcontrol, index: 3): receiptcountin
    |> ctl(xs: streamcontrol, index: 4): invocationcountin
    |> ctl(xs: streamcontrol, index: 5): receiptevidencecountin
    |> ctl(xs: streamcontrol, index: 9): admittedfailureclass
    |> if(producerpending == 1)
        | then |> set64(xs: receiptnodescontext, index: receiptcountin, value: producernode): receiptnodescontextp
            |> set64(xs: receiptdenotations, index: receiptcountin, value: terminalplainint): receiptdenotationsp
            |> set64(xs: receiptoutcomes, index: receiptcountin, value: terminaloutcome): receiptoutcomesp
            |> set64(xs: receiptactivationscontext, index: receiptcountin, value: -1): receiptactivationscontextp
            |> set64(xs: receiptnodesevidence, index: 0, value: producernode): receiptnodesevidencep
            |> set64(xs: receiptkinds, index: 0, value: terminalkind): receiptkindsp
            |> set64(xs: receiptplainints, index: 0, value: terminalplainint): receiptplainintsp
            |> set64(xs: receiptactivationsevidence, index: 0, value: -1): receiptactivationsevidencep
            |> set-control(xs: streamcontrol, index: 3, value: receiptcountin + 1): cproducer
            |> driver-stream-tail(parseverdict, loweringnodecount, source, scope, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, fieldnamestarts, fieldnameends, armoutcomes, armeffects, producerpending: 0, producernode, terminalkind, terminalplainint, terminaloutcome, streamcontrol: cproducer, prioractivationnodes, prioractivationeffects, prioractivationordinals, prioractivationkeys, prioractivationarms, prioractivationdenotations, prioractivationtags, receiptnodescontext: receiptnodescontextp, receiptdenotations: receiptdenotationsp, receiptoutcomes: receiptoutcomesp, receiptactivationscontext: receiptactivationscontextp, invocationnodes, invocationcaps, invocationactivations, receiptnodesevidence: receiptnodesevidencep, receiptkinds: receiptkindsp, receiptplainints: receiptplainintsp, receiptactivationsevidence: receiptactivationsevidencep, evalfailurenodes, evalfailureclasses, statecells, statestorecounts, stateseeded, mutationcount, mutationnodes, mutationactivations, mutationblocks, mutationroots, mutationordinals, mutationdenotations): continued -> continued
        | else |> zero32(): windownodes
            |> zero32(): windoweffects
            |> zero32(): windowordinals
            |> zero32(): windowdenotations
            |> zero32(): windowtags
            |> aburo/lowering:lowerexecution(source, mode: 1): lx
            |> aburo/evaluator:evaluate-stream(source, mode: 1, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, capfieldtext: captext, fieldnamestarts, fieldnameends, receiptcount: receiptcountin, receiptnodes: receiptnodescontext, receiptdenotations, receiptoutcomes, armoutcomes, prioractivationcount: priorcountin, prioractivationnodes, prioractivationeffects, prioractivationordinals, prioractivationkeys, prioractivationarms, prioractivationdenotations, prioractivationtags, streamwatermark: watermarkin, deliverycount: 0, deliverynodes: windownodes, deliveryeffects: windoweffects, deliveryordinals: windowordinals, deliverydenotations: windowdenotations, deliverytags: windowtags, armeffects, receiptactivations: receiptactivationscontext, lx.staterootcount, lx.staterootnodes, lx.staterootkinds, lx.storecapacities, lx.staterootfieldcounts, lx.staterootseedexprs, lx.exprcount, lx.expropers, lx.exprlefts, lx.exprrights, lx.exprleafkinds, lx.exprleafstarts, lx.exprleafends, lx.exprleafroots, lx.exprleafslots, lx.exprleafindexexprs, lx.writecount, lx.writenodes, lx.writeordinals, lx.writeroots, lx.writepathkinds, lx.writepathslots, lx.writeindexexprs, lx.writerhsexprs, lx.writeblocks, priorcells: statecells, priorstorecounts: statestorecounts, priorseeded: stateseeded, lx.writeitems, lx.writepathstarts, startmutationcount: mutationcount, startmutationnodes: mutationnodes, startmutationactivations: mutationactivations, startmutationblocks: mutationblocks, startmutationroots: mutationroots, startmutationordinals: mutationordinals, startmutationdenotations: mutationdenotations, lx.seedrowcount, lx.seedrowcaptures, lx.seedrowordinals, lx.seedrowexprs): e
            |> ctl(xs: streamcontrol, index: 6): failureaccumin
            |> append-failures(wcount: e.failurecount, index: 0, accumulated: failureaccumin, dedupstatic: 1, sourcenodes: e.failurenodes, sourceclasses: e.failureclasses, sourceactivations: e.failureactivations, outnodes: evalfailurenodes, outclasses: evalfailureclasses): tfmerged
            |> first-duplicate-key-row(row: 0, e.dispatchcount, e.dispatchnodes, e.dispatchactivations): duplicate-row
            |> select-dispatch-row(row: 0, e.dispatchcount, e.dispatchnodes, e.dispatchactivations, receiptcount: receiptcountin, receiptnodes: receiptnodescontext, receiptactivations: receiptactivationscontext): selected
            |> if(admittedfailureclass != 0)
                | then |> ctl(xs: streamcontrol, index: 8): admittedfailurenode
                    |> ctl(xs: streamcontrol, index: 10): admittedfailureactivation
                    |> terminal(parseverdict, loweringnodecount, invocationcount: invocationcountin, invocationnodes, invocationcaps, invocationactivations, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, failurecount: tfmerged.count, selected, failurenodes64: tfmerged.nodes, failureclasses64: tfmerged.classes, driverfailurecount: 1, driverfailurenode: admittedfailurenode, driverfailureclass: admittedfailureclass, driverfailureactivation: admittedfailureactivation): stopped -> stopped
                | else |> if(duplicate-row >= 0)
                    | then |> cap64(n: duplicate-row): dr
                        |> at64(t: e.dispatchnodes, i: dr): badnode
                        |> at64(t: e.dispatchactivations, i: dr): badkey
                        |> terminal(parseverdict, loweringnodecount, invocationcount: invocationcountin, invocationnodes, invocationcaps, invocationactivations, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, failurecount: tfmerged.count, selected, failurenodes64: tfmerged.nodes, failureclasses64: tfmerged.classes, driverfailurecount: 1, driverfailurenode: badnode, driverfailureclass: 1, driverfailureactivation: badkey): unruly -> unruly
                    | else |> if(selected >= 0)
                        | then |> cap64(n: selected): sr
                            |> at64(t: e.dispatchactivations, i: sr): generation
                            |> at64(t: e.dispatchnodes, i: sr): node
                            |> if(generation == -1)
                                | then |> if(receiptcountin < 64)
                                    | then |> zero8(): zf
                                        |> zero8(): zp
                                        |> at64(t: e.dispatchcaps, i: sr): capability
                                        |> at8(t: capfieldbase, i: capability): fieldbase
                                        |> collect-args(e.dargcount, index: 0, dispatchrow: selected, fieldbase, e.dargdispatch, e.dargfieldrows, e.dargdenotations, outcount: 0, fieldrows: zf, plainints: zp): args
                                        |> ones8(): kinds
                                        |> aburo/membrane:invoke(scope, node, capability, argcount: args.count, args.fieldrows, kinds, args.plainints): receipt
                                        |> correlated-fit(receiptnode: receipt.node, node): correlated
                                        |> pass64(n: if(correlated == 1 and receipt.deliverycount == 0) 0 else 5): invokefailure
                                        |> pass64(n: if(invocationcountin < 64) 1 else 0): invocationwrite
                                        |> set64-fit(xs: invocationnodes, index: invocationcountin, value: node, fit: invocationwrite): invocationnodes2
                                        |> set64-fit(xs: invocationcaps, index: invocationcountin, value: capability, fit: invocationwrite): invocationcaps2
                                        |> set64-fit(xs: invocationactivations, index: invocationcountin, value: generation, fit: invocationwrite): invocationactivations2
                                        |> pass64(n: invocationcountin + 1): invocationcount2
                                        |> if(invokefailure != 0)
                                            | then |> terminal(parseverdict, loweringnodecount, invocationcount: invocationcount2, invocationnodes: invocationnodes2, invocationcaps: invocationcaps2, invocationactivations: invocationactivations2, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, failurecount: tfmerged.count, selected, failurenodes64: tfmerged.nodes, failureclasses64: tfmerged.classes, driverfailurecount: 1, driverfailurenode: node, driverfailureclass: invokefailure, driverfailureactivation: generation): invokestopped -> invokestopped
                                            | else |> pass64(n: if(receiptevidencecountin < 64) 1 else 0): receiptwrite
                                                |> set64(xs: receiptnodescontext, index: receiptcountin, value: receipt.node): receiptnodescontext2
                                                |> set64(xs: receiptdenotations, index: receiptcountin, value: receipt.plainint): receiptdenotations2
                                                |> set64(xs: receiptoutcomes, index: receiptcountin, value: receipt.outcome): receiptoutcomes2
                                                |> set64(xs: receiptactivationscontext, index: receiptcountin, value: generation): receiptactivationscontext2
                                                |> set64-fit(xs: receiptnodesevidence, index: receiptevidencecountin, value: receipt.node, fit: receiptwrite): receiptnodesevidence2
                                                |> set64-fit(xs: receiptkinds, index: receiptevidencecountin, value: receipt.kind, fit: receiptwrite): receiptkinds2
                                                |> set64-fit(xs: receiptplainints, index: receiptevidencecountin, value: receipt.plainint, fit: receiptwrite): receiptplainints2
                                                |> set64-fit(xs: receiptactivationsevidence, index: receiptevidencecountin, value: generation, fit: receiptwrite): receiptactivationsevidence2
                                                |> set-control(xs: streamcontrol, index: 3, value: receiptcountin + 1): ct0
                                                |> set-control(xs: ct0, index: 4, value: invocationcount2): ct1
                                                |> set-control(xs: ct1, index: 5, value: receiptevidencecountin + 1): ct2
                                                |> driver-stream-tail(parseverdict, loweringnodecount, source, scope, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, fieldnamestarts, fieldnameends, armoutcomes, armeffects, producerpending: 0, producernode, terminalkind, terminalplainint, terminaloutcome, streamcontrol: ct2, prioractivationnodes, prioractivationeffects, prioractivationordinals, prioractivationkeys, prioractivationarms, prioractivationdenotations, prioractivationtags, receiptnodescontext: receiptnodescontext2, receiptdenotations: receiptdenotations2, receiptoutcomes: receiptoutcomes2, receiptactivationscontext: receiptactivationscontext2, invocationnodes: invocationnodes2, invocationcaps: invocationcaps2, invocationactivations: invocationactivations2, receiptnodesevidence: receiptnodesevidence2, receiptkinds: receiptkinds2, receiptplainints: receiptplainints2, receiptactivationsevidence: receiptactivationsevidence2, evalfailurenodes, evalfailureclasses, statecells: e.cells, statestorecounts: e.storecounts, stateseeded: e.seeded, e.mutationcount, e.mutationnodes, e.mutationactivations, e.mutationblocks, e.mutationroots, e.mutationordinals, e.mutationdenotations): continued -> continued
                                    | else |> terminal(parseverdict, loweringnodecount, invocationcount: invocationcountin, invocationnodes, invocationcaps, invocationactivations, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, failurecount: tfmerged.count, selected, failurenodes64: tfmerged.nodes, failureclasses64: tfmerged.classes, driverfailurecount: 1, driverfailurenode: node, driverfailureclass: 2, driverfailureactivation: generation): capacitystop -> capacitystop
                                | else |> terminal(parseverdict, loweringnodecount, invocationcount: invocationcountin, invocationnodes, invocationcaps, invocationactivations, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, failurecount: tfmerged.count, selected, failurenodes64: tfmerged.nodes, failureclasses64: tfmerged.classes, driverfailurecount: 1, driverfailurenode: node, driverfailureclass: 5, driverfailureactivation: generation): residualstop -> residualstop
                        | else |> terminal(parseverdict, loweringnodecount, invocationcount: invocationcountin, invocationnodes, invocationcaps, invocationactivations, receiptnodes: receiptnodesevidence, receiptkinds, receiptplainints, receiptactivations: receiptactivationsevidence, failurecount: tfmerged.count, selected, failurenodes64: tfmerged.nodes, failureclasses64: tfmerged.classes, driverfailurecount: 0, driverfailurenode: 0, driverfailureclass: 0, driverfailureactivation: -1): done -> done

// Streaming topology entry. The first activationless row is the producing
// invocation. It is invoked only through the compiler-generated admission
// wrapper; every emission is synchronously admitted and drained before the
// wrapper terminal receipt is visible to the outer driver.
tor run-streaming { source: string, scope: string, captext: string, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, fieldnamestarts: [8]i64, fieldnameends: [8]i64, armoutcomes: [32]i64, armeffects: [32]i64, parseverdict: i64, loweringnodecount: i64 } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
run-streaming = initial-stream-state(): st
    |> zero32(): windownodes
    |> zero32(): windoweffects
    |> zero32(): windowordinals
    |> zero32(): windowdenotations
    |> zero32(): windowtags
    |> aburo/lowering:lowerexecution(source, mode: 1): lx
    |> aburo/evaluator:evaluate-stream(source, mode: 1, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, capfieldtext: captext, fieldnamestarts, fieldnameends, receiptcount: 0, receiptnodes: st.receiptnodescontext, st.receiptdenotations, st.receiptoutcomes, armoutcomes, prioractivationcount: 0, st.prioractivationnodes, st.prioractivationeffects, st.prioractivationordinals, st.prioractivationkeys, st.prioractivationarms, st.prioractivationdenotations, st.prioractivationtags, streamwatermark: 0, deliverycount: 0, deliverynodes: windownodes, deliveryeffects: windoweffects, deliveryordinals: windowordinals, deliverydenotations: windowdenotations, deliverytags: windowtags, armeffects, receiptactivations: st.receiptactivationscontext, lx.staterootcount, lx.staterootnodes, lx.staterootkinds, lx.storecapacities, lx.staterootfieldcounts, lx.staterootseedexprs, lx.exprcount, lx.expropers, lx.exprlefts, lx.exprrights, lx.exprleafkinds, lx.exprleafstarts, lx.exprleafends, lx.exprleafroots, lx.exprleafslots, lx.exprleafindexexprs, lx.writecount, lx.writenodes, lx.writeordinals, lx.writeroots, lx.writepathkinds, lx.writepathslots, lx.writeindexexprs, lx.writerhsexprs, lx.writeblocks, priorcells: st.statecells, priorstorecounts: st.statestorecounts, priorseeded: st.stateseeded, lx.writeitems, lx.writepathstarts, startmutationcount: st.mutationcount, startmutationnodes: st.mutationnodes, startmutationactivations: st.mutationactivations, startmutationblocks: st.mutationblocks, startmutationroots: st.mutationroots, startmutationordinals: st.mutationordinals, startmutationdenotations: st.mutationdenotations, lx.seedrowcount, lx.seedrowcaptures, lx.seedrowordinals, lx.seedrowexprs): e
    |> first-duplicate-key-row(row: 0, e.dispatchcount, e.dispatchnodes, e.dispatchactivations): duplicate-row
    |> select-dispatch-row(row: 0, e.dispatchcount, e.dispatchnodes, e.dispatchactivations, receiptcount: 0, receiptnodes: st.receiptnodescontext, receiptactivations: st.receiptactivationscontext): selected
    |> if(duplicate-row >= 0)
        | then |> cap64(n: duplicate-row): dr
            |> at64(t: e.dispatchnodes, i: dr): badnode
            |> at64(t: e.dispatchactivations, i: dr): badkey
            |> terminal(parseverdict, loweringnodecount, invocationcount: 0, st.invocationnodes, st.invocationcaps, st.invocationactivations, receiptnodes: st.receiptnodesevidence, st.receiptkinds, st.receiptplainints, receiptactivations: st.receiptactivationsevidence, e.failurecount, selected, failurenodes64: e.failurenodes, failureclasses64: e.failureclasses, driverfailurecount: 1, driverfailurenode: badnode, driverfailureclass: 1, driverfailureactivation: badkey): unruly -> unruly
        | else |> if(selected >= 0)
            | then |> cap64(n: selected): sr
                |> at64(t: e.dispatchactivations, i: sr): generation
                |> at64(t: e.dispatchnodes, i: sr): node
                |> if(generation == -1)
                    | then |> zero8(): zf
                        |> zero8(): zp
                        |> at64(t: e.dispatchcaps, i: sr): capability
                        |> at8(t: capfieldbase, i: capability): fieldbase
                        |> collect-args(e.dargcount, index: 0, dispatchrow: selected, fieldbase, e.dargdispatch, e.dargfieldrows, e.dargdenotations, outcount: 0, fieldrows: zf, plainints: zp): args
                        |> ones8(): kinds
                        |> set64(xs: st.invocationnodes, index: 0, value: node): invocationnodes1
                        |> set64(xs: st.invocationcaps, index: 0, value: capability): invocationcaps1
                        |> set64(xs: st.invocationactivations, index: 0, value: generation): invocationactivations1
                        |> stream-admission-stream(scope, capability, argcount: args.count, args.fieldrows, kinds, args.plainints, source, captext, producernode: node, st.streamcontrol, st.prioractivationnodes, st.prioractivationeffects, st.prioractivationordinals, st.prioractivationkeys, st.prioractivationarms, st.prioractivationdenotations, st.prioractivationtags, st.receiptnodescontext, st.receiptdenotations, st.receiptoutcomes, st.receiptactivationscontext, invocationnodes: invocationnodes1, invocationcaps: invocationcaps1, invocationactivations: invocationactivations1, st.receiptnodesevidence, st.receiptkinds, st.receiptplainints, st.receiptactivationsevidence, st.evalfailurenodes, st.evalfailureclasses, st.statecells, st.statestorecounts, st.stateseeded, e.mutationcount, e.mutationnodes, e.mutationactivations, e.mutationblocks, e.mutationroots, e.mutationordinals, e.mutationdenotations): sw
                        |> driver-stream-tail(parseverdict, loweringnodecount, source, scope, captext, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, fieldnamestarts, fieldnameends, armoutcomes, armeffects, producerpending: 1, producernode: node, terminalkind: sw.kind, terminalplainint: sw.plainint, terminaloutcome: sw.outcome, sw.streamcontrol, sw.prioractivationnodes, sw.prioractivationeffects, sw.prioractivationordinals, sw.prioractivationkeys, sw.prioractivationarms, sw.prioractivationdenotations, sw.prioractivationtags, sw.receiptnodescontext, sw.receiptdenotations, sw.receiptoutcomes, sw.receiptactivationscontext, sw.invocationnodes, sw.invocationcaps, sw.invocationactivations, sw.receiptnodesevidence, sw.receiptkinds, sw.receiptplainints, sw.receiptactivationsevidence, sw.evalfailurenodes, sw.evalfailureclasses, sw.statecells, sw.statestorecounts, sw.stateseeded, sw.mutationcount, sw.mutationnodes, sw.mutationactivations, sw.mutationblocks, sw.mutationroots, sw.mutationordinals, sw.mutationdenotations): executed -> executed
                    | else |> terminal(parseverdict, loweringnodecount, invocationcount: 0, st.invocationnodes, st.invocationcaps, st.invocationactivations, receiptnodes: st.receiptnodesevidence, st.receiptkinds, st.receiptplainints, receiptactivations: st.receiptactivationsevidence, e.failurecount, selected, failurenodes64: e.failurenodes, failureclasses64: e.failureclasses, driverfailurecount: 1, driverfailurenode: node, driverfailureclass: 5, driverfailureactivation: generation): badstreamroot -> badstreamroot
            | else |> terminal(parseverdict, loweringnodecount, invocationcount: 0, st.invocationnodes, st.invocationcaps, st.invocationactivations, receiptnodes: st.receiptnodesevidence, st.receiptkinds, st.receiptplainints, receiptactivations: st.receiptactivationsevidence, e.failurecount, selected, failurenodes64: e.failurenodes, failureclasses64: e.failureclasses, driverfailurecount: 0, driverfailurenode: 0, driverfailureclass: 0, driverfailureactivation: -1): done -> done

// Execution-input refusal ordering. Vocabulary scan failure precedes all
// contract-row evidence; expression-plane incompleteness precedes contract-row
// refusals because the lowered execution input is not complete enough to
// validate as a program. Class 7 is lane-internal expression-table capacity
// exhaustion; no evaluation or invocation is attempted after it.
tor execution-input-failure { vocabfailure: i64, contractfailure: i64, exproverflow: i64 } -> i64
execution-input-failure = switch()
| [vocabfailure != 0] -> vocabfailure
| [exproverflow != 0] -> 7
| [contractfailure != 0] -> contractfailure
| default -> 0

pub tor run { source: string, scope: string } -> { complete: i64, parseverdict: i64, loweringnodecount: i64, invocationcount: i64, invocationnodes: [64]i64, invocationcaps: [64]i64, invocationactivations: [64]i64, receiptnodes: [64]i64, receiptkinds: [64]i64, receiptplainints: [64]i64, receiptactivations: [64]i64, evalfailurecount: i64, evalfailurenodes: [64]i64, evalfailureclasses: [64]i64, driverfailurecount: i64, driverfailurenodes: [64]i64, driverfailureclasses: [64]i64, driverfailureactivations: [64]i64 }
run = aburo/parse_api:parse(source, mode: 1): p
    |> if(p.verdict == 0)
        | then |> aburo/lowering:lower(source, mode: 1): l
            |> aburo/lowering:lowerexecution(source, mode: 1): lx
            |> std/runtime:scope-manifest(name: scope)
                | ok manifest |> aburo/vocabulary:derive(manifest): vocab
                    |> aburo/contract:derive(manifest, source, vocab.capcount, l.armcount, l.armoverflow, l.armitems, l.armkinds, armnamestarts: l.namestarts, armnameends: l.nameends, l.nodecount, l.nodeitems, l.nodearms, l.nodeverbstarts, l.nodeverbends): derived
                    |> execution-input-failure(vocabfailure: vocab.failureclass, contractfailure: derived.failureclass, lx.exproverflow): inputfailure
                    |> any-effect-arm(row: 0, derived.armeffects): streamingeffects
                    |> if(inputfailure == 0)
                        | then |> if(streamingeffects == 1)
                            | then |> run-streaming(source, scope, captext: manifest, vocab.capcount, vocab.capnamestarts, vocab.capnameends, vocab.capfieldbase, vocab.capfieldcounts, vocab.fieldnamestarts, vocab.fieldnameends, derived.armoutcomes, derived.armeffects, parseverdict: p.verdict, loweringnodecount: l.nodecount): streamed -> streamed
                            | else |> zero64(): receiptnodescontext0
                                |> zero64(): receiptdenotations0
                                |> negative64(): receiptoutcomes0
                                |> negative64(): receiptactivationscontext0
                                |> zero64(): invocationnodes0
                                |> zero64(): invocationcaps0
                                |> negative64(): invocationactivations0
                                |> zero64(): receiptnodesevidence0
                                |> zero64(): receiptkinds0
                                |> zero64(): receiptplainints0
                                |> negative64(): receiptactivationsevidence0
                                |> zero32(): deliverynodes0
                                |> zero32(): deliveryeffects0
                                |> zero32(): deliveryordinals0
                                |> zero32(): deliverydenotations0
                                |> zero32(): deliverytags0
                                |> driver-loop(source, scope, captext: manifest, vocab.capcount, vocab.capnamestarts, vocab.capnameends, vocab.capfieldbase, vocab.capfieldcounts, capfieldtext: manifest, vocab.fieldnamestarts, vocab.fieldnameends, derived.armoutcomes, deliverycount: 0, deliverynodes: deliverynodes0, deliveryeffects: deliveryeffects0, deliveryordinals: deliveryordinals0, deliverydenotations: deliverydenotations0, deliverytags: deliverytags0, derived.armeffects, parseverdict: p.verdict, loweringnodecount: l.nodecount, receiptcount: 0, receiptnodescontext: receiptnodescontext0, receiptdenotations: receiptdenotations0, receiptoutcomes: receiptoutcomes0, receiptactivationscontext: receiptactivationscontext0, invocationcount: 0, invocationnodes: invocationnodes0, invocationcaps: invocationcaps0, invocationactivations: invocationactivations0, receiptnodesevidence: receiptnodesevidence0, receiptkinds: receiptkinds0, receiptplainints: receiptplainints0, receiptactivationsevidence: receiptactivationsevidence0): executed -> executed
                        | else |> contract-refusal(parseverdict: p.verdict, loweringnodecount: l.nodecount, failureclass: inputfailure): refused -> refused
                | not-found |> contract-refusal(parseverdict: p.verdict, loweringnodecount: l.nodecount, failureclass: 20): missing -> missing
        | else |> zero64(): zn0
            |> zero64(): zn1
            |> negative64(): za0
            |> zero64(): zn2
            |> zero64(): zn3
            |> zero64(): zn4
            |> negative64(): za1
            |> zero64(): zn5
            |> zero64(): zn6
            |> zero64(): zd0
            |> zero64(): zd1
            |> negative64(): zd2
            |> evidence(complete: 0, parseverdict: p.verdict, loweringnodecount: 0, invocationcount: 0, invocationnodes: zn0, invocationcaps: zn1, invocationactivations: za0, receiptnodes: zn2, receiptkinds: zn3, receiptplainints: zn4, receiptactivations: za1, evalfailurecount: 0, evalfailurenodes: zn5, evalfailureclasses: zn6, driverfailurecount: 0, driverfailurenodes: zd0, driverfailureclasses: zd1, driverfailureactivations: zd2): refused -> refused
