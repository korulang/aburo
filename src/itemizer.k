// Aburo structural itemizer — pure Koru, parse-only.
//
// This module deliberately separates two layers:
//   * std/parser is the strict complete-input shape oracle for one physical
//     structural line in the initial machine-readable slice;
//   * the capture-fold below is Aburo's itemization/recovery layer. It owns
//     newline sibling boundaries, leading arm attachment, delimiter/string
//     opacity, partial-tail classification, and per-item recovery state.
//
// The strict grammar is intentionally a slice, not the final Aburo grammar:
// verbs are kebab-case identifiers and call arguments are flat text without
// nested parentheses. Nested delimiters still affect itemization through the
// scanner, but full invocation grammar is later evaluator/parser work.
//
// mode: 1 = complete-program, 0 = partial/session.
// refusal: 0 none, 1 malformed-structural-line.
// verdict: 0 complete, 1 partial-composition-boundary, 2 refused-incomplete.

import std/io
import std/parser
import std/string

std/parser:grammar(aburo-line)
! value v |> std/parser:match(v)
    | invocation i -> i
    | arm a -> a
! invocation v |> std/parser:match(v)
    | call c |> std/parser:sub(binding): b |> std/parser:sub(tail): t -> c
    | call c |> std/parser:sub(tail): t -> c
! call c |> std/parser:match(c)
    | `[a-z][a-z-]*\([^()\n]*\)` x -> x
! binding b |> std/parser:match(b)
    | `[ \t]*:[ \t]*[a-z_][a-z0-9_]*` x -> x
! pipe p |> std/parser:match(p)
    | `[ \t]*\|>[ \t]*` x -> x
! tail t |> std/parser:match(t)
    | pipe p |> std/parser:sub(call): c |> std/parser:sub(tail): r -> c
    | `[ \t]*` x -> x
! arm a |> std/parser:match(a)
    | armhead h |> std/parser:sub(armtail): t -> h
! armhead h |> std/parser:match(h)
    | `[|!][ \t]*[a-z][a-z-]*` x -> x
! armtail t |> std/parser:match(t)
    | `[ \t]+[a-z_][a-z0-9_]*` b |> std/parser:sub(armbody): x -> b
    | `[ \t]*` e |> std/parser:sub(armbody): x -> e
! armbody b |> std/parser:match(b)
    | pipe p |> std/parser:sub(call): c |> std/parser:sub(tail): t -> c
    | `[ \t]*` x -> x

pub tor shape-code { s: string } -> i64
shape-code = std/parser:parse(s, grammar: aburo-line)
| value _ -> 0
| parse-error _ -> 1

// Opacity-aware trailing-pipe detection, imported from the itemizer-a
// scanner evidence per the 2026-11-30 judgment. A `|>` is composition syntax
// only at delimiter depth zero outside any string; bytes inside quotes or
// unclosed delimiters are opaque, so a line whose final bytes are `|>` inside
// an unterminated string is malformed/open lexical state, never partial
// composition continuation. `open` reports quote/delimiter opacity still open
// at end-of-line; the itemizer's cumulative closed-state already owns the
// cross-line consequences of that.
tor tpipe-walk { s: string, end: i64, i: i64, quote: i64, escape: i64, depth: i64, candidate: i64 } -> { trailing: i64, open: i64 }

tpipe-walk = if(i >= end)
| then -> { trailing: candidate, open: quote + depth }
| else |> if(quote == 1)
    | then |> tpipe-in-string(s, end, i, quote, escape, depth, candidate): r -> { r.trailing, r.open }
    | else |> tpipe-outside(s, end, i, quote, escape, depth, candidate): r -> { r.trailing, r.open }

tor tpipe-in-string { s: string, end: i64, i: i64, quote: i64, escape: i64, depth: i64, candidate: i64 } -> { trailing: i64, open: i64 }

tpipe-in-string = if(escape == 1)
| then |> tpipe-walk(s, end, i: i + 1, quote, escape: 0, depth, candidate): r -> { r.trailing, r.open }
| else |> if(s[@intCast(i)] == 92)
    | then |> tpipe-walk(s, end, i: i + 1, quote, escape: 1, depth, candidate): r -> { r.trailing, r.open }
    | else |> if(s[@intCast(i)] == 34)
        | then |> tpipe-walk(s, end, i: i + 1, quote: 0, escape: 0, depth, candidate): r -> { r.trailing, r.open }
        | else |> tpipe-walk(s, end, i: i + 1, quote, escape: 0, depth, candidate): r -> { r.trailing, r.open }

tor tpipe-outside { s: string, end: i64, i: i64, quote: i64, escape: i64, depth: i64, candidate: i64 } -> { trailing: i64, open: i64 }

tpipe-outside = if(s[@intCast(i)] == 34)
| then |> tpipe-walk(s, end, i: i + 1, quote: 1, escape: 0, depth, candidate: 0): r -> { r.trailing, r.open }
| else |> if(s[@intCast(i)] == 40 or s[@intCast(i)] == 91 or s[@intCast(i)] == 123)
    | then |> tpipe-walk(s, end, i: i + 1, quote, escape: 0, depth: depth + 1, candidate: 0): r -> { r.trailing, r.open }
    | else |> if(s[@intCast(i)] == 41 or s[@intCast(i)] == 93 or s[@intCast(i)] == 125)
        | then |> tpipe-walk(s, end, i: i + 1, quote, escape: 0, depth: @max(0, depth - 1), candidate: 0): r -> { r.trailing, r.open }
        | else |> if(s[@intCast(i)] == 124)
            | then |> if(i + 1 < end and s[@intCast(i + 1)] == 62 and depth == 0)
                | then |> tpipe-walk(s, end, i: i + 2, quote, escape: 0, depth, candidate: 1): r -> { r.trailing, r.open }
                | else |> tpipe-walk(s, end, i: i + 1, quote, escape: 0, depth, candidate: 0): r -> { r.trailing, r.open }
            | else |> if(s[@intCast(i)] == 32 or s[@intCast(i)] == 9 or s[@intCast(i)] == 13)
                | then |> tpipe-walk(s, end, i: i + 1, quote, escape: 0, depth, candidate): r -> { r.trailing, r.open }
                | else |> tpipe-walk(s, end, i: i + 1, quote, escape: 0, depth, candidate: 0): r -> { r.trailing, r.open }

tor tpipe { s: string, start: i64, end: i64 } -> { trailing: i64, open: i64 }

tpipe = tpipe-walk(s, end, i: start, quote: 0, escape: 0, depth: 0, candidate: 0): r -> { r.trailing, r.open }

pub tor trailing-pipe { line: string } -> i64
trailing-pipe = tpipe(s: line, start: 0, end: @as(i64, @intCast(line.len))): t -> t.trailing

// class: 0 blank, 1 invocation-start, 2 outcome-arm, 3 effect-arm,
// 4 whitespace-led/open-layout. The tens digit is trailing-pipe.
pub tor classify-line { line: string } -> i64
classify-line = trailing-pipe(line): t |> if(line.len == 0)
| then -> 0
| else |> if(line[0] == '|')
    | then -> 2 + t * 10
    | else |> if(line[0] == '!')
        | then -> 3 + t * 10
        | else |> if(line[0] == ' ' or line[0] == '\t')
            | then -> 4 + t * 10
            | else -> 1 + t * 10

pub tor closed-state { paren: i64, brace: i64, bracket: i64, quote: i64, backtick: i64 } -> i64
closed-state = if(paren == 0 and brace == 0 and bracket == 0 and quote == 0 and backtick == 0)
| then -> 1
| else -> 0

pub tor boundary-for { cls: i64, closed: i64, cur: i64 } -> i64
boundary-for = if(@mod(cls, 10) == 1 and (cur < 0 or closed == 1))
| then -> 1
| else -> 0

pub tor next-cur { cur: i64, boundary: i64 } -> i64
next-cur -> cur + boundary

pub tor slot-for { nc: i64 } -> i64
slot-for = if(nc < 0)
| then -> 0
| else |> if(nc > 15)
    | then -> 15
    | else -> nc

pub tor touch-for { cls: i64, cur: i64, boundary: i64 } -> i64
touch-for = if(boundary == 1)
| then -> 1
| else |> if(cur >= 0 and @mod(cls, 10) >= 1 and @mod(cls, 10) <= 3)
    | then -> 1
    | else -> 0

pub tor line-refusal { shape: i64, cls: i64, touch: i64 } -> i64
line-refusal = if(touch == 1 and shape == 1 and @divTrunc(cls, 10) == 0)
| then -> 1
| else -> 0

pub tor open-inc { cls: i64, pos: i64, source_len: i64 } -> i64
open-inc = if(@mod(cls, 10) == 4 or (@mod(cls, 10) == 0 and pos < source_len))
| then -> 1
| else -> 0

pub tor verdict-for { mode: i64, closed: i64, tail_partial: i64 } -> i64
verdict-for = if(closed == 0 or tail_partial == 1)
| then |> if(mode == 1)
    | then -> 2
    | else -> 1
| else -> 0

// Itemize one source turn and print the machine-inspectable record stream.
// The fixed 16-item table is an explicit conformance-slice bound; overflow is
// counted and printed rather than silently dropped.
pub tor itemize { source: string, mode: i64 }

itemize = capture {
    pos: 0[i64], cur: -1[i64], count: 0[i64], tail_partial: 0[i64], open_layout: 0[i64], overflow: 0[i64],
    paren: 0[i64], brace: 0[i64], bracket: 0[i64], quote: 0[i64], esc: 0[i64], backtick: 0[i64],
    starts: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    ends: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    arms: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    refusals: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    partials: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
}
! as a |> std/string:split(s: source, sep: "\n")
    ! piece line |> classify-line(line): cls
        |> shape-code(s: line): shape
        |> closed-state(a.paren, a.brace, a.bracket, a.quote, a.backtick): closed
        |> boundary-for(cls, closed, a.cur): boundary
        |> next-cur(a.cur, boundary): nc
        |> slot-for(nc): slot
        |> touch-for(cls, a.cur, boundary): touch
        |> line-refusal(shape, cls, touch): lineref
        |> open-inc(cls, a.pos, source_len: @as(i64, @intCast(source.len))): openinc
        |> captured {
            pos: a.pos + @as(i64, @intCast(line.len)) + 1,
            cur: nc,
            count: a.count * (1 - boundary) + (nc + 1) * boundary,
            tail_partial: a.tail_partial * (1 - touch) + @divTrunc(cls, 10) * touch,
            open_layout: a.open_layout + openinc,
            overflow: a.overflow + @as(i64, @intFromBool(nc >= 16)) * boundary,
            starts[@as(usize, @intCast(slot))]: a.starts[@as(usize, @intCast(slot))] * (1 - boundary) + a.pos * boundary,
            ends[@as(usize, @intCast(slot))]: a.ends[@as(usize, @intCast(slot))] * (1 - touch) + (a.pos + @as(i64, @intCast(line.len))) * touch,
            arms[@as(usize, @intCast(slot))]: a.arms[@as(usize, @intCast(slot))] + @as(i64, @intFromBool(@mod(cls, 10) == 2 or @mod(cls, 10) == 3)) * touch,
            refusals[@as(usize, @intCast(slot))]: a.refusals[@as(usize, @intCast(slot))] + @as(i64, @intFromBool(a.refusals[@as(usize, @intCast(slot))] == 0)) * lineref,
            partials[@as(usize, @intCast(slot))]: a.partials[@as(usize, @intCast(slot))] + (1 - a.partials[@as(usize, @intCast(slot))]) * @divTrunc(cls, 10) * touch
        }
        |> for(line)
            ! each ch |> captured {
                paren: a.paren + (1 - @as(i64, @intFromBool(a.quote != 0))) * (1 - a.backtick) * @as(i64, @intFromBool(@as(i64, ch) == 40)) - (1 - @as(i64, @intFromBool(a.quote != 0))) * (1 - a.backtick) * @as(i64, @intFromBool(@as(i64, ch) == 41)),
                brace: a.brace + (1 - @as(i64, @intFromBool(a.quote != 0))) * (1 - a.backtick) * @as(i64, @intFromBool(@as(i64, ch) == 123)) - (1 - @as(i64, @intFromBool(a.quote != 0))) * (1 - a.backtick) * @as(i64, @intFromBool(@as(i64, ch) == 125)),
                bracket: a.bracket + (1 - @as(i64, @intFromBool(a.quote != 0))) * (1 - a.backtick) * @as(i64, @intFromBool(@as(i64, ch) == 91)) - (1 - @as(i64, @intFromBool(a.quote != 0))) * (1 - a.backtick) * @as(i64, @intFromBool(@as(i64, ch) == 93)),
                quote: a.quote * (1 - @as(i64, @intFromBool(a.quote != 0)) * (1 - a.esc) * @as(i64, @intFromBool(@as(i64, ch) == a.quote))) + (1 - @as(i64, @intFromBool(a.quote != 0))) * (1 - a.backtick) * 34 * @as(i64, @intFromBool(@as(i64, ch) == 34)),
                esc: @as(i64, @intFromBool(a.quote != 0)) * (1 - a.esc) * @as(i64, @intFromBool(@as(i64, ch) == 92)),
                backtick: a.backtick * @as(i64, @intFromBool(@as(i64, ch) != 96)) + (1 - @as(i64, @intFromBool(a.quote != 0))) * (1 - a.backtick) * @as(i64, @intFromBool(@as(i64, ch) == 96))
            }
    | done _ |> _
| captured r |> closed-state(r.paren, r.brace, r.bracket, r.quote, r.backtick): finalclosed
    |> verdict-for(mode, closed: finalclosed, r.tail_partial): verdict
    |> for(0..@as(usize, @intCast(r.count)))
        ! each i |> print-item(index: @as(i64, @intCast(i)), start: r.starts[i], end: r.ends[i], arms: r.arms[i], refusal: r.refusals[i], partial: r.partials[i])
    | done |> print-summary(items: r.count, verdict, r.open_layout, r.overflow)

pub tor print-item { index: i64, start: i64, end: i64, arms: i64, refusal: i64, partial: i64 }
print-item = std/io:print.ln("item {{ index:d }} span={{ start:d }}..{{ end:d }} arms={{ arms:d }} refusal={{ refusal:d }} partial={{ partial:d }}")

pub tor print-summary { items: i64, verdict: i64, open_layout: i64, overflow: i64 }
print-summary = std/io:print.ln("summary items={{ items:d }} verdict={{ verdict:d }} open_layout={{ open_layout:d }} overflow={{ overflow:d }}")
