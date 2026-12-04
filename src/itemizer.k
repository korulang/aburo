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
// verbs are kebab-case identifiers. Argument interiors carry the typed named-
// argument protocol slice: a named field types as ordered arglabel/argsep/
// argref-or-argaccess nodes with exact spans, comma-separated repetitions
// recurse through callargs with explicit argcomma evidence, and nested
// invocation structure is RECOGNIZED grammatically (argnest) so its ruled
// illegality is separable from malformed structure; plain non-negative integer
// literals are one closed argint terminal, not expression grammar — the projection seam
// owns the refusal. Untyped argument text still falls through to the flat
// `[^()\n]+` placeholder. Nested delimiters still affect itemization through
// the scanner, but full invocation grammar is later evaluator/parser work.
//
// mode: 1 = complete-program, 0 = partial/session.
// refusal: 0 none, 1 malformed-structural-line.
// verdict: 0 complete, 1 partial-composition-boundary, 2 refused-incomplete.

import std/parser
import std/string

// Revised 2026-11-30 against the semantic-parse-red oracle: productions no
// longer end in `->` selections that discard needed children, and the flat
// terminals are split so semantic units carry their own exact spans:
//   * call exposes the verb as its own head leaf; `(`/`)` are kidless lits
//     and non-empty argument text is a callargs child;
//   * binding is the exact result-name leaf; the colon and its surrounding
//     whitespace live in a separate bindsep node;
//   * invocation/tail/armbody keep every part they bind, so chain structure
//     survives as ordered pipe/call/binding/tail children. Explicit result
//     disposition is grammatical on every producer, not only the chain head.
//     tail has no always-empty terminal: a bare invocation keeps exactly one
//     child, and recursion terminates on the non-recursive pipe alternatives
//     or trailing ws;
//   * armhead splits the marker kind leaf from the branch-name leaf; the
//     payload binding is an exact armbind node.
// One measured parser-upstream constraint shapes the tree: a chain step can
// only consume variable text through a headed part or a sub-rule, and both
// become kids — only lit() is kidless, and lit is fixed text. Required or
// optional whitespace therefore appears as explicit ws/bindsep/pipe-node
// evidence rather than vanishing, so exact child indices differ from the
// frozen oracle probe's whitespace-free expectation; every semantic unit
// itself carries an exact span.
// L02/L03 capture-skeleton line shapes and native-position integer
// expression productions below (provisional spellings, green-lit in
// capabilities/aoc-day1-native/SPELLING-PROPOSALS.md). These are per-line
// shape recognitions only: multi-line block membership, seed/write context,
// qualification, and the unqualified-write/collision refusals are projection
// and lowering context, never this grammar's call. `capturehead` sits after
// invocation because `capture(acc)` alone is still invocation-shaped; only
// the trailing ` {` distinguishes the capture-block head, and complete-input
// matching makes that separation exact. `fieldline` recognizes both capture
// seeds (`count: 0`) and structured writes (`acc.count: acc.count + 1`).
// The expression productions are stratified right-recursive chains: `*`,
// `/`, and `%` share the multiplicative stratum and bind tighter than
// binary `+`/`-`; below additive come `<<`/`>>`, then `&`, then `^`, then
// `|` (the traditional bit-manipulation strata); parentheses override,
// unary negative is literal spelling only. Expression positions in this
// slice are line/delimiter closed, never pipe-terminated, so infix `|` is
// unambiguous here. The chain shape is parse-owned acceptance evidence;
// left-associative binary tree shape is projected structurally downstream.
std/parser:grammar(aburo-line)
! value v |> std/parser:match(v)
    | capturehead c -> c
    | capturedhead c -> c
    | storedhead c -> c
    | storehead c -> c
    | inserthead c -> c
    | closechain c -> c
    | closebrace c -> c
    | forblockline f -> f
    | forline f -> f
    | fieldline f -> f
    | invocation i -> i
    | guardarm g -> g
    | arm a -> a
! capturehead c |> std/parser:match(c)
    | `capture[ \t]*\([ \t]*` h |> std/parser:sub(capturename): r |> std/parser:sub(capopen): o
! capturename r |> std/parser:match(r)
    | `[a-z_][a-z0-9_]*` x -> x
! capopen o |> std/parser:match(o)
    | `[ \t]*\)[ \t]*\{[ \t]*` x -> x
! capturedhead c |> std/parser:match(c)
    | `captured[ \t]*\{[ \t]*` x -> x
! closebrace c |> std/parser:match(c)
    | `[ \t]*\}[ \t]*` x -> x
! closechain c |> std/parser:match(c)
    | `[ \t]*\}` x |> std/parser:sub(pipe): p |> std/parser:sub(armblock): k
! storedhead c |> std/parser:match(c)
    | `stored[ \t]*\{[ \t]*` x -> x
! storehead s |> std/parser:match(s)
    | `store[ \t]*\([ \t]*` h |> std/parser:sub(capturename): r |> std/parser:sub(storemid): m |> std/parser:sub(argint): c |> std/parser:sub(storeopen): o
! storemid m |> std/parser:match(m)
    | `[ \t]*,[ \t]*capacity[ \t]*:[ \t]*` x -> x
! storeopen o |> std/parser:match(o)
    | `[ \t]*\)[ \t]*\{[ \t]*` x -> x
! inserthead s |> std/parser:match(s)
    | `insert[ \t]*\([ \t]*` h |> std/parser:sub(capturename): r |> std/parser:sub(storeopen): o
! forblockline f |> std/parser:match(f)
    | `for[ \t]*\([ \t]*` h |> std/parser:sub(expr): lo |> std/parser:sub(rangedots): d |> std/parser:sub(expr): hi |> std/parser:sub(forblockopen): c
! forblockopen c |> std/parser:match(c)
    | `[ \t]*\)[ \t]*\{[ \t]*` x -> x
! forline f |> std/parser:match(f)
    | `[ \t]*for[ \t]*\([ \t]*` h |> std/parser:sub(expr): lo |> std/parser:sub(rangedots): d |> std/parser:sub(expr): hi |> std/parser:sub(forclose): c
! rangedots d |> std/parser:match(d)
    | `[ \t]*\.\.[ \t]*` x -> x
! forclose c |> std/parser:match(c)
    | `[ \t]*\)[ \t]*` x -> x
! guardarm g |> std/parser:match(g)
    | `[ \t]*[|]` k |> std/parser:sub(ws): w |> std/parser:sub(guardopen): o |> std/parser:sub(cmpexpr): c |> std/parser:sub(guardclose): x |> std/parser:sub(armbody): b
! guardopen o |> std/parser:match(o)
    | `\[[ \t]*` x -> x
! guardclose x |> std/parser:match(x)
    | `[ \t]*\][ \t]*` x -> x
! cmpexpr c |> std/parser:match(c)
    | expr e |> std/parser:sub(cmpop): o |> std/parser:sub(expr): e2
! cmpop o |> std/parser:match(o)
    | `[ \t]*==[ \t]*` x -> x
    | `[ \t]*>[ \t]*` x -> x
    | `[ \t]*<[ \t]*` x -> x
! armblock k |> std/parser:match(k)
    | `captured[ \t]*\{[ \t]*` x -> x
    | `stored[ \t]*\{[ \t]*` x -> x
    | `insert[ \t]*\([ \t]*` h |> std/parser:sub(capturename): r |> std/parser:sub(storeopen): o
! fieldline f |> std/parser:match(f)
    | `[ \t]*` w |> std/parser:sub(exprpath): p |> std/parser:sub(argsep): s |> std/parser:sub(expr): e
! expr e |> std/parser:match(e)
    | bitxor x |> std/parser:sub(exprrest): r
! exprrest r |> std/parser:match(r)
    | `[ \t]*` w |> std/parser:sub(orop): o |> std/parser:sub(bitxor): x |> std/parser:sub(exprrest): r2
    | `[ \t]*` w -> w
! orop o |> std/parser:match(o)
    | `[|][ \t]*` x -> x
! bitxor x |> std/parser:match(x)
    | bitand a |> std/parser:sub(bitxorrest): r
! bitxorrest r |> std/parser:match(r)
    | `[ \t]*` w |> std/parser:sub(xorop): o |> std/parser:sub(bitand): a |> std/parser:sub(bitxorrest): r2
    | `[ \t]*` w -> w
! xorop o |> std/parser:match(o)
    | `\^[ \t]*` x -> x
! bitand a |> std/parser:match(a)
    | shiftexpr s |> std/parser:sub(bitandrest): r
! bitandrest r |> std/parser:match(r)
    | `[ \t]*` w |> std/parser:sub(andop): o |> std/parser:sub(shiftexpr): s |> std/parser:sub(bitandrest): r2
    | `[ \t]*` w -> w
! andop o |> std/parser:match(o)
    | `&[ \t]*` x -> x
! shiftexpr s |> std/parser:match(s)
    | addexpr a |> std/parser:sub(shiftrest): r
! shiftrest r |> std/parser:match(r)
    | `[ \t]*` w |> std/parser:sub(shiftop): o |> std/parser:sub(addexpr): a |> std/parser:sub(shiftrest): r2
    | `[ \t]*` w -> w
! shiftop o |> std/parser:match(o)
    | `<<[ \t]*` x -> x
    | `>>[ \t]*` x -> x
! addexpr a |> std/parser:match(a)
    | term t |> std/parser:sub(addexprrest): r
! addexprrest r |> std/parser:match(r)
    | `[ \t]*` w |> std/parser:sub(addop): o |> std/parser:sub(term): t |> std/parser:sub(addexprrest): r2
    | `[ \t]*` w -> w
! addop o |> std/parser:match(o)
    | `[+\-][ \t]*` x -> x
! term t |> std/parser:match(t)
    | factor f |> std/parser:sub(termrest): r
! termrest r |> std/parser:match(r)
    | `[ \t]*` w |> std/parser:sub(mulop): o |> std/parser:sub(factor): f |> std/parser:sub(termrest): r2
    | `[ \t]*` w -> w
! mulop o |> std/parser:match(o)
    | `[*/%][ \t]*` x -> x
! factor f |> std/parser:match(f)
    | `-?[0-9]+` n -> n
    | exprpath p -> p
    | `\([ \t]*` l |> std/parser:sub(expr): e |> std/parser:sub(closeparen): x -> e
! closeparen c |> std/parser:match(c)
    | `[ \t]*\)` x -> x
! exprpath p |> std/parser:match(p)
    | `[a-z_][a-z0-9_]*` r |> std/parser:sub(exprindex): x |> std/parser:sub(exprpathrest): t
    | `[a-z_][a-z0-9_]*` r |> std/parser:sub(exprindex): x
    | `[a-z_][a-z0-9_]*` r |> std/parser:sub(exprpathrest): t
    | `[a-z_][a-z0-9_]*` r -> r
! exprindex x |> std/parser:match(x)
    | `\[[ \t]*` l |> std/parser:sub(expr): e |> std/parser:sub(closeidx): c
! closeidx c |> std/parser:match(c)
    | `[ \t]*\]` x -> x
! exprpathrest t |> std/parser:match(t)
    | `\.[a-z_][a-z0-9_]*` f |> std/parser:sub(exprpathrest): r
    | `\.[a-z_][a-z0-9_]*` f -> f
! invocation v |> std/parser:match(v)
    | call c |> std/parser:sub(bindsep): s |> std/parser:sub(binding): b |> std/parser:sub(tail): t
    | call c |> std/parser:sub(bindsep): s |> std/parser:sub(binding): b
    | call c |> std/parser:sub(tail): t
    | call c
! call c |> std/parser:match(c)
    | `[a-z][a-z0-9-]*` x |> std/parser:lit("(") |> std/parser:sub(callargs): a |> std/parser:lit(")")
    | `[a-z][a-z0-9-]*` x |> std/parser:lit("()")
! callargs a |> std/parser:match(a)
    | arglabel l |> std/parser:sub(argsep): s |> std/parser:sub(argnest): n |> std/parser:sub(argcomma): c |> std/parser:sub(callargs): rest
    | arglabel l |> std/parser:sub(argsep): s |> std/parser:sub(argaccess): f |> std/parser:sub(argcomma): c |> std/parser:sub(callargs): rest
    | arglabel l |> std/parser:sub(argsep): s |> std/parser:sub(argref): r |> std/parser:sub(argcomma): c |> std/parser:sub(callargs): rest
    | arglabel l |> std/parser:sub(argsep): s |> std/parser:sub(argint): i |> std/parser:sub(argcomma): c |> std/parser:sub(callargs): rest
    | arglabel l |> std/parser:sub(argsep): s |> std/parser:sub(argnest): n
    | arglabel l |> std/parser:sub(argsep): s |> std/parser:sub(argaccess): f
    | arglabel l |> std/parser:sub(argsep): s |> std/parser:sub(argref): r
    | arglabel l |> std/parser:sub(argsep): s |> std/parser:sub(argint): i
    | `[^()\n]+` x -> x
! argcomma c |> std/parser:match(c)
    | `[ \t]*,[ \t]*` x -> x
! arglabel l |> std/parser:match(l)
    | `[a-z][a-z0-9-]*` x -> x
! argsep s |> std/parser:match(s)
    | `[ \t]*:[ \t]*` x -> x
! argref r |> std/parser:match(r)
    | `[a-z_][a-z0-9_]*` x -> x
! argint i |> std/parser:match(i)
    | `[0-9]+` x -> x
! argaccess f |> std/parser:match(f)
    | argref r |> std/parser:sub(argdot): d |> std/parser:sub(argfield): n |> std/parser:sub(argaccesstail): t
    | argref r |> std/parser:sub(argdot): d |> std/parser:sub(argfield): n
! argaccesstail t |> std/parser:match(t)
    | argdot d |> std/parser:sub(argfield): n |> std/parser:sub(argaccesstail): r
    | argdot d |> std/parser:sub(argfield): n
! argdot d |> std/parser:match(d)
    | `\.` x -> x
! argfield n |> std/parser:match(n)
    | `[a-z_][a-z0-9_]*` x -> x
! argnest n |> std/parser:match(n)
    | `[a-z][a-z0-9-]*` x |> std/parser:lit("(") |> std/parser:sub(callargs): a |> std/parser:lit(")")
    | `[a-z][a-z0-9-]*` x |> std/parser:lit("()")
! bindsep s |> std/parser:match(s)
    | `[ \t]*:[ \t]*` x -> x
! binding b |> std/parser:match(b)
    | `[a-z_][a-z0-9_]*` x -> x
! pipe p |> std/parser:match(p)
    | `[ \t]*\|>[ \t]*` x -> x
! ws w |> std/parser:match(w)
    | `[ \t]+` x -> x
! tail t |> std/parser:match(t)
    | pipe p |> std/parser:sub(call): c |> std/parser:sub(bindsep): s |> std/parser:sub(binding): b |> std/parser:sub(tail): r
    | pipe p |> std/parser:sub(call): c |> std/parser:sub(bindsep): s |> std/parser:sub(binding): b
    | pipe p |> std/parser:sub(call): c |> std/parser:sub(tail): r
    | pipe p |> std/parser:sub(call): c
    | ws w -> w
! arm a |> std/parser:match(a)
    | armhead h |> std/parser:sub(ws): w |> std/parser:sub(armbind): b |> std/parser:sub(armbody): x
    | armhead h |> std/parser:sub(armbody): x
! armhead h |> std/parser:match(h)
    | `[ \t]*[|!]` k |> std/parser:sub(ws): w |> std/parser:sub(armname): n
    | `[ \t]*[|!]` k |> std/parser:sub(armname): n
! armname n |> std/parser:match(n)
    | `[a-z][a-z0-9-]*` x -> x
! armbind b |> std/parser:match(b)
    | `[a-z_][a-z0-9_]*` x -> x
! armbody b |> std/parser:match(b)
    | pipe p |> std/parser:sub(forline): f
    | pipe p |> std/parser:sub(armblock): k
    | pipe p |> std/parser:sub(call): c |> std/parser:sub(bindsep): s |> std/parser:sub(binding): n |> std/parser:sub(tail): t
    | pipe p |> std/parser:sub(call): c |> std/parser:sub(bindsep): s |> std/parser:sub(binding): n
    | pipe p |> std/parser:sub(call): c |> std/parser:sub(tail): t
    | pipe p |> std/parser:sub(call): c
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

tpipe-walk = switch()
| [i >= end] -> { trailing: candidate, open: quote + depth }
| [quote == 1] |> tpipe-in-string(s, end, i, quote, escape, depth, candidate): r -> { r.trailing, r.open }
| default |> tpipe-outside(s, end, i, quote, escape, depth, candidate): r -> { r.trailing, r.open }

tor tpipe-in-string { s: string, end: i64, i: i64, quote: i64, escape: i64, depth: i64, candidate: i64 } -> { trailing: i64, open: i64 }

tpipe-in-string = switch()
| [escape == 1] |> tpipe-walk(s, end, i: i + 1, quote, escape: 0, depth, candidate): r -> { r.trailing, r.open }
| [s[@intCast(i)] == 92] |> tpipe-walk(s, end, i: i + 1, quote, escape: 1, depth, candidate): r -> { r.trailing, r.open }
| [s[@intCast(i)] == 34] |> tpipe-walk(s, end, i: i + 1, quote: 0, escape: 0, depth, candidate): r -> { r.trailing, r.open }
| default |> tpipe-walk(s, end, i: i + 1, quote, escape: 0, depth, candidate): r -> { r.trailing, r.open }

tor tpipe-outside { s: string, end: i64, i: i64, quote: i64, escape: i64, depth: i64, candidate: i64 } -> { trailing: i64, open: i64 }

tpipe-outside = switch()
| [s[@intCast(i)] == 34] |> tpipe-walk(s, end, i: i + 1, quote: 1, escape: 0, depth, candidate: 0): r -> { r.trailing, r.open }
| [s[@intCast(i)] == 40 or s[@intCast(i)] == 91 or s[@intCast(i)] == 123] |> tpipe-walk(s, end, i: i + 1, quote, escape: 0, depth: depth + 1, candidate: 0): r -> { r.trailing, r.open }
| [s[@intCast(i)] == 41 or s[@intCast(i)] == 93 or s[@intCast(i)] == 125] |> tpipe-walk(s, end, i: i + 1, quote, escape: 0, depth: @max(0, depth - 1), candidate: 0): r -> { r.trailing, r.open }
| [s[@intCast(i)] == 124 and i + 1 < end and s[@intCast(i + 1)] == 62 and depth == 0] |> tpipe-walk(s, end, i: i + 2, quote, escape: 0, depth, candidate: 1): r -> { r.trailing, r.open }
| [s[@intCast(i)] == 124] |> tpipe-walk(s, end, i: i + 1, quote, escape: 0, depth, candidate: 0): r -> { r.trailing, r.open }
| [s[@intCast(i)] == 32 or s[@intCast(i)] == 9 or s[@intCast(i)] == 13] |> tpipe-walk(s, end, i: i + 1, quote, escape: 0, depth, candidate): r -> { r.trailing, r.open }
| default |> tpipe-walk(s, end, i: i + 1, quote, escape: 0, depth, candidate: 0): r -> { r.trailing, r.open }

tor tpipe { s: string, start: i64, end: i64 } -> { trailing: i64, open: i64 }

tpipe = tpipe-walk(s, end, i: start, quote: 0, escape: 0, depth: 0, candidate: 0): r -> { r.trailing, r.open }

pub tor trailing-pipe { line: string } -> i64
trailing-pipe = tpipe(s: line, start: 0, end: @as(i64, @intCast(line.len))): t -> t.trailing

tor first-nonws-walk { line: string, end: i64, i: i64 } -> i64
first-nonws-walk = switch()
| [i >= end] -> end
| [line[@intCast(i)] == 32 or line[@intCast(i)] == 9] |> first-nonws-walk(line, end, i: i + 1): n -> n
| default -> i

// class: 0 blank, 1 invocation-start, 2 outcome-arm, 3 effect-arm,
// 4 whitespace-led/open-layout. The tens digit is trailing-pipe.
// Nested arm recognition is indentation-transparent at this seam: exact
// four-space ownership is lowering/control structure, while itemization only
// refuses to drop indented arm evidence silently.
pub tor classify-line { line: string } -> i64
classify-line = trailing-pipe(line): t
    |> first-nonws-walk(line, end: @as(i64, @intCast(line.len)), i: 0): fw
    |> if(line.len == 0)
        | then -> 0
        | else |> if(fw < line.len and line[@intCast(fw)] == '|')
            | then -> 2 + t * 10
            | else |> if(fw < line.len and line[@intCast(fw)] == '!')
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
slot-for = switch()
| [nc < 0] -> 0
| [nc > 15] -> 15
| default -> nc

// 1 when the current item ordinal names a real row in the fixed 16-row item
// table, else 0. Writes for items beyond capacity are no-ops through the
// clamped slot; this flag is what keeps them no-ops instead of silent
// overwrites of row 15. The clamped slot above remains only as mechanical
// in-bounds indexing for those no-op writes.
pub tor item-fit { nc: i64 } -> i64
item-fit = switch()
| [nc < 0] -> 0
| [nc > 15] -> 0
| default -> 1

// Number of valid rows in the fixed item tables for a run of `count` total
// items: the lesser of count and the 16-row capacity. count itself stays the
// honest total; items beyond capacity are evidence only through overflow.
pub tor table-rows { count: i64 } -> i64
table-rows = switch()
| [count < 0] -> 0
| [count > 16] -> 16
| default -> count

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

// 1 when this line is an outcome/effect arm line that attaches to a current
// item — the arm-ownership evidence condition.
pub tor arm-flag { cls: i64, touch: i64 } -> i64
arm-flag = if(touch == 1 and (@mod(cls, 10) == 2 or @mod(cls, 10) == 3))
| then -> 1
| else -> 0

// Arm table slot, capped at the fixed 32-slot arm-evidence bound.
pub tor arm-slot-for { armcount: i64 } -> i64
arm-slot-for = switch()
| [armcount < 0] -> 0
| [armcount > 31] -> 31
| default -> armcount

pub tor arm-overflow-inc { armflag: i64, armcount: i64 } -> i64
arm-overflow-inc = if(armflag == 1 and armcount >= 32)
| then -> 1
| else -> 0

pub tor verdict-for { mode: i64, closed: i64, tail_partial: i64 } -> i64
verdict-for = switch()
| [(closed == 0 or tail_partial == 1) and mode == 1] -> 2
| [closed == 0 or tail_partial == 1] -> 1
| default -> 0

// The consumable machine itemization record. `count` is the honest total
// number of sibling items; starts/ends/arms/refusals/partials carry rows
// 0..min(count,16)-1 (fixed 16-item slice bound). Items beyond capacity write
// no row — they never overwrite row 15 — and each is counted once in
// `overflow`, so total = in-table rows + overflow stays explicit rather than
// silently dropped. `armcount` attached arm lines occupy armstarts/armends/armitems
// slots 0..armcount-1 in source order (fixed 32-slot bound, overflow counted
// in armoverflow); armitems[n] is the owning item index of arm n, so arm
// ownership joins line spans to items without duplicating itemization.
// Itemize one source turn, print the machine-inspectable record stream, and
// return the same evidence as a consumable record. The fixed 16-item table
// is an explicit conformance-slice bound; overflow is counted and printed
// rather than silently dropped.
pub tor itemize { source: string, mode: i64 } -> { count: i64, starts: [16]i64, ends: [16]i64, arms: [16]i64, refusals: [16]i64, partials: [16]i64, armcount: i64, armstarts: [32]i64, armends: [32]i64, armitems: [32]i64, armoverflow: i64, verdict: i64, open_layout: i64, overflow: i64 }

itemize = capture {
    pos: 0[i64], cur: -1[i64], count: 0[i64], tail_partial: 0[i64], open_layout: 0[i64], overflow: 0[i64],
    armcount: 0[i64], armoverflow: 0[i64],
    paren: 0[i64], brace: 0[i64], bracket: 0[i64], quote: 0[i64], esc: 0[i64], backtick: 0[i64],
    starts: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    ends: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    arms: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    refusals: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    partials: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    armstarts: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    armends: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    armitems: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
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
        |> arm-flag(cls, touch): armflag
        |> arm-slot-for(a.armcount): aslot
        |> arm-overflow-inc(armflag, a.armcount): armoverinc
        |> item-fit(nc): fits
        |> captured {
            pos: a.pos + @as(i64, @intCast(line.len)) + 1,
            cur: nc,
            count: a.count * (1 - boundary) + (nc + 1) * boundary,
            tail_partial: a.tail_partial * (1 - touch) + @divTrunc(cls, 10) * touch,
            open_layout: a.open_layout + openinc,
            overflow: a.overflow + @as(i64, @intFromBool(nc >= 16)) * boundary,
            armcount: a.armcount + armflag,
            armoverflow: a.armoverflow + armoverinc,
            starts[@as(usize, @intCast(slot))]: a.starts[@as(usize, @intCast(slot))] * (1 - boundary * fits) + a.pos * boundary * fits,
            ends[@as(usize, @intCast(slot))]: a.ends[@as(usize, @intCast(slot))] * (1 - touch * fits) + (a.pos + @as(i64, @intCast(line.len))) * touch * fits,
            arms[@as(usize, @intCast(slot))]: a.arms[@as(usize, @intCast(slot))] + @as(i64, @intFromBool(@mod(cls, 10) == 2 or @mod(cls, 10) == 3)) * touch * fits,
            refusals[@as(usize, @intCast(slot))]: a.refusals[@as(usize, @intCast(slot))] + @as(i64, @intFromBool(a.refusals[@as(usize, @intCast(slot))] == 0)) * lineref * fits,
            partials[@as(usize, @intCast(slot))]: a.partials[@as(usize, @intCast(slot))] + (1 - a.partials[@as(usize, @intCast(slot))]) * @divTrunc(cls, 10) * touch * fits,
            armstarts[@as(usize, @intCast(aslot))]: a.armstarts[@as(usize, @intCast(aslot))] * (1 - armflag * (1 - armoverinc)) + a.pos * armflag * (1 - armoverinc),
            armends[@as(usize, @intCast(aslot))]: a.armends[@as(usize, @intCast(aslot))] * (1 - armflag * (1 - armoverinc)) + (a.pos + @as(i64, @intCast(line.len))) * armflag * (1 - armoverinc),
            armitems[@as(usize, @intCast(aslot))]: a.armitems[@as(usize, @intCast(aslot))] * (1 - armflag * (1 - armoverinc)) + nc * armflag * (1 - armoverinc)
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
    |> verdict-for(mode, closed: finalclosed, r.tail_partial): verdict -> { r.count, r.starts, r.ends, r.arms, r.refusals, r.partials, r.armcount, r.armstarts, r.armends, r.armitems, r.armoverflow, verdict, r.open_layout, r.overflow }
