// Aburo parse API — pure Koru semantic projection over itemization.
//
// The public surface is one flat record of scalar verdict/count evidence plus
// homogeneous fixed parallel integer tables. Spans are source-global,
// end-exclusive byte offsets into the caller's source. -1 is the explicit
// absent/not-applicable sentinel; in invocationitems it also means ownership
// is unknown rather than clamped when item-table overflow removes boundary
// evidence. Stable integer rows carry ordering. No token strings,
// heterogeneous AST, evaluator, bridge dispatch,
// durable memory, or execution semantics are exposed here.
//
// Layer boundary: aburo/itemizer owns sibling item spans, arm attachment,
// opacity, partial-tail classification, malformed recovery, and mode verdicts.
// The strict line grammar remains the acceptance oracle. This module joins
// that evidence with a byte-level projection of the same strict line shapes
// and rebases every line-local offset into source-global coordinates. The
// scanner never accepts a shape independently: complete lines project only
// when std/parser accepts them; trailing-pipe lines project their completed
// call evidence under the itemizer's ruled partial-composition behavior.

import aburo/itemizer
import std/parser
import std/string

// Ordered fixed-table clamps. Overflow is counted by the caller rather than
// silently dropping evidence; these clamps only keep conditional writes in
// bounds while the overflow row is counted.
tor cap16 { n: i64 } -> i64
cap16 = switch()
| [n < 0] -> 0
| [n > 15] -> 15
| default -> n

tor cap32 { n: i64 } -> i64
cap32 = switch()
| [n < 0] -> 0
| [n > 31] -> 31
| default -> n

tor cap64 { n: i64 } -> i64
cap64 = switch()
| [n < 0] -> 0
| [n > 63] -> 63
| default -> n

tor at64 { t: [64]i64, i: i64 } -> i64
at64 -> t[@as(usize, @intCast(i))]

tor cap128 { n: i64 } -> i64
cap128 = switch()
| [n < 0] -> 0
| [n > 127] -> 127
| default -> n

tor pass64 { n: i64 } -> i64
pass64 -> n

tor cape { n: i64 } -> i64
cape = switch()
| [n < 0] -> 0
| [n > 511] -> 511
| default -> n

tor ate { t: [512]i64, i: i64 } -> i64
ate -> t[@as(usize, @intCast(i))]

// Map close-chain block evidence onto the ctl pass's open-block kind.
// Keeping this in a tor avoids nested integer `if` values in the scan fold.
tor closechain-storekind { blockkind: i64 } -> i64
closechain-storekind = switch()
| [blockkind == 8] -> 4
| [blockkind == 5] -> 5
| default -> 0

// 1 when a line begins an item according to the itemizer's source-global
// starts table, else 0. The itemizer remains the sole owner of that decision.
tor item-hit { pos: i64, next: i64, count: i64, start: i64 } -> i64
item-hit = switch()
| [next < count and pos == start] -> 1
| default -> 0

tor first-nonws { line: string } -> i64
first-nonws = skip-ws(line, start: 0): n -> n

tor arm-line { line: string } -> i64
arm-line = first-nonws(line): fw
    |> if(fw < line.len and (line[@intCast(fw)] == '|' or line[@intCast(fw)] == '!'))
        | then -> 1
        | else -> 0

tor arm-kind-for { ch: i64, indent: i64 } -> i64
arm-kind-for = switch()
| [ch == 33 and indent == 0] -> 1
| [ch == 33] -> 3
| [ch == 124 and indent == 0] -> 0
| [ch == 124] -> 2
| default -> -1

// Arm kind is marker evidence plus layout evidence. Column-zero arms keep the
// bridge protocol kinds 0/1. Indented arms are language-owned nested-control
// arms: 2 outcome-shaped, 3 effect-shaped. They are not host contract rows.
tor arm-kind { line: string } -> i64
arm-kind = first-nonws(line): fw
    |> if(fw >= line.len)
        | then -> -1
        | else |> arm-kind-for(ch: @as(i64, line[@intCast(fw)]), indent: fw): k -> k

// Nested-invocation recognition. SPEC §10.1 rules nested invocation illegal
// inside argument expressions as a language-shaping rule, distinct from
// malformed structure. The strict grammar RECOGNIZES the nested shape as
// grammatical structure (argnest), so the refusal class is separable from
// structural noise.
//
// The legacy tree-walk helpers below are retained for the earlier single-row
// projection seam, but nested suppression itself uses delimiter depth. That
// byte test is exact in this strict slice: typed values contain no
// parentheses, untyped fallback excludes parentheses, and every parenthesis
// below invocation depth is therefore invocation structure rather than opaque
// trivia. The ruled illegality remains projection suppression, never
// malformed-structure reclassification.
tor tree-call-nested { text: string } -> i64
tree-call-nested = std/parser:parse(text, grammar: aburo-line)
| call c |> if(c.kids.len == 2 and c.kids[1].tag == "callargs" and c.kids[1].kids.len == 3 and c.kids[1].kids[2].tag == "argnest")
    | then -> 1
    | else -> 0
| parse-error _ -> 0

tor tree-tail-nested { text: string } -> i64
tree-tail-nested = std/parser:parse(text, grammar: aburo-line)
| tail t |> if(t.kids.len >= 2)
    | then |> tree-call-nested(text: t.kids[1].text): hit
        |> if(hit == 1)
            | then -> 1
            | else |> if(t.kids.len == 3 and t.kids[2].tag == "tail")
                | then |> tree-tail-nested(text: t.kids[2].text): r -> r
                | else |> if(t.kids.len == 5 and t.kids[4].tag == "tail")
                    | then |> tree-tail-nested(text: t.kids[4].text): r -> r
                    | else -> 0
    | else -> 0
| parse-error _ -> 0

// Return -1 when the line is outside the strict grammatical shape, 0/1 when
// tree structure decides. Because every strict alternative is covered here,
// no grammatical line falls through to byte evidence.
tor tree-nested-line { line: string } -> i64
tree-nested-line = std/parser:parse(line, grammar: aburo-line)
| value v |> if(v.kids.len == 1 and v.kids[0].tag == "invocation" and v.kids[0].kids.len >= 1)
    | then |> tree-call-nested(text: v.kids[0].kids[0].text): roothit
        |> if(roothit == 1)
            | then -> 1
            | else |> if(v.kids[0].kids.len == 2 and v.kids[0].kids[1].tag == "tail")
                | then |> tree-tail-nested(text: v.kids[0].kids[1].text): r -> r
                | else |> if(v.kids[0].kids.len == 4 and v.kids[0].kids[3].tag == "tail")
                    | then |> tree-tail-nested(text: v.kids[0].kids[3].text): r -> r
                    | else -> 0
    | else |> if(v.kids.len == 1 and v.kids[0].tag == "arm" and v.kids[0].kids.len == 4 and v.kids[0].kids[3].tag == "armbody")
        | then |> tree-tail-nested(text: v.kids[0].kids[3].text): r -> r
        | else |> if(v.kids.len == 1 and v.kids[0].tag == "arm" and v.kids[0].kids.len == 2 and v.kids[0].kids[1].tag == "armbody")
            | then |> tree-tail-nested(text: v.kids[0].kids[1].text): r -> r
            | else -> 0
| parse-error _ -> -1

// Byte-depth evidence is the nested-invocation test for this strict slice.
// It is not a general expression-language scanner: typed values contain no
// parentheses and the untyped fallback excludes them, so depth exactly
// recognizes the grammatical nested-invocation surface admitted by argnest.
tor nest-walk { line: string, end: i64, i: i64, depth: i64 } -> i64
nest-walk = switch()
| [i >= end] -> 0
| [line[@intCast(i)] == 40 and depth >= 1] -> 1
| [line[@intCast(i)] == 40] |> nest-walk(line, end, i: i + 1, depth: depth + 1): r -> r
| [line[@intCast(i)] == 41] |> nest-walk(line, end, i: i + 1, depth: @max(0, depth - 1)): r -> r
| default |> nest-walk(line, end, i: i + 1, depth): r -> r

tor nested-invocation { line: string } -> i64
nested-invocation = nest-walk(line, end: @as(i64, @intCast(line.len)), i: 0, depth: 0): r -> r

// Complete strict lines project. Trailing-pipe lines also project completed
// prefix calls because itemization explicitly classifies that tail as a
// partial composition boundary rather than malformed structure. Lines carrying
// nested invocation structure never project: the shape is grammatical but
// ruled illegal (SPEC §10.1), so executable rows would be a lie about what
// may run.
tor scan-ok { shape: i64, cls: i64, nested: i64, capkind: i64 } -> i64
scan-ok = switch()
| [nested == 1] -> 0
| [capkind != 0] -> 0
| [shape == 0] -> 1
| [@divTrunc(cls, 10) == 1] -> 1
| default -> 0

// Arm rows are structural ownership evidence, not executable invocation
// rows. The itemizer has already attached this line as an arm; scanok gates
// only call/argument projection inside the body. Withholding the arm row for
// a body the strict invocation slice cannot project leaves the counted row at
// its zero-initialized kind/spans, which contract derivation then misreads as
// a column-zero terminal arm.
tor arm-write-fit { armhit: i64, next: i64 } -> i64
arm-write-fit = switch()
| [armhit == 1 and next < 32] -> 1
| default -> 0

// Recursive whitespace/token scanners used by the strict line projection.
// They return end-exclusive line-local byte positions and never copy text.
tor skip-ws-walk { line: string, end: i64, i: i64 } -> i64
skip-ws-walk = switch()
| [i >= end] -> i
| [line[@intCast(i)] == 32 or line[@intCast(i)] == 9] |> skip-ws-walk(line, end, i: i + 1): n -> n
| default -> i

tor skip-ws { line: string, start: i64 } -> i64
skip-ws = skip-ws-walk(line, end: @as(i64, @intCast(line.len)), i: start): n -> n

tor arm-name-end-walk { line: string, end: i64, i: i64 } -> i64
arm-name-end-walk = switch()
| [i >= end] -> i
| [(line[@intCast(i)] >= 97 and line[@intCast(i)] <= 122) or (line[@intCast(i)] >= 48 and line[@intCast(i)] <= 57) or line[@intCast(i)] == 45] |> arm-name-end-walk(line, end, i: i + 1): n -> n
| default -> i

tor arm-name-end { line: string, start: i64 } -> i64
arm-name-end = arm-name-end-walk(line, end: @as(i64, @intCast(line.len)), i: start): n -> n

tor payload-end-walk { line: string, end: i64, i: i64 } -> i64
payload-end-walk = switch()
| [i >= end] -> i
| [(line[@intCast(i)] >= 97 and line[@intCast(i)] <= 122) or (line[@intCast(i)] >= 48 and line[@intCast(i)] <= 57) or line[@intCast(i)] == 95] |> payload-end-walk(line, end, i: i + 1): n -> n
| default -> i

tor payload-end { line: string, start: i64 } -> i64
payload-end = payload-end-walk(line, end: @as(i64, @intCast(line.len)), i: start): n -> n

// Typed argument-interior projection. The owning-argument walkers use
// parse-tree topology/tags/spans from std/parser. Because pure Koru tor
// parameters cannot carry the anonymous parse-node type, recursive descent
// transports exact node text plus the already-known node base and re-parses
// under the same grammar rule. A strict grammatical line is the only input
// that can produce present=1. kind: 1 binding-reference, 2 plain-integer literal (the
// closed argint terminal only), 3 field-access. Recursive segment
// rows below are a bounded re-slice of an already-accepted argaccess node:
// they never decide acceptance, never scan untyped argument text, and never
// cross the tree-projected value boundary.
tor absent-argument { } -> { present: i64, labelstart: i64, labelend: i64, separatorstart: i64, separatorend: i64, valuekind: i64, valuestart: i64, valueend: i64, referencestart: i64, referenceend: i64, dotstart: i64, dotend: i64, fieldstart: i64, fieldend: i64, fieldcount: i64 }
absent-argument -> { present: 0, labelstart: -1, labelend: -1, separatorstart: -1, separatorend: -1, valuekind: 0, valuestart: -1, valueend: -1, referencestart: -1, referenceend: -1, dotstart: -1, dotend: -1, fieldstart: -1, fieldend: -1, fieldcount: 0 }

tor access-tail-count { text: string } -> i64
access-tail-count = std/parser:parse(text, grammar: aburo-line)
| argaccesstail t |> if(t.kids.len == 3)
    | then |> access-tail-count(text: t.kids[2].text): n -> 1 + n
    | else |> if(t.kids.len == 2)
        | then -> 1
        | else -> 0
| parse-error _ -> 0

tor access-count { text: string } -> i64
access-count = std/parser:parse(text, grammar: aburo-line)
| argaccess f |> if(f.kids.len == 4)
    | then |> access-tail-count(text: f.kids[3].text): n -> 1 + n
    | else |> if(f.kids.len == 3)
        | then -> 1
        | else -> 0
| parse-error _ -> 0

// Segment-span projection inside one strict argaccess node. The node has
// already been accepted by std/parser; these walkers only re-slice its exact,
// whitespace-free field/dot layout within the projected value span. They never
// decide acceptance and never inspect bytes outside [firststart, accessend).
tor field-end-walk { line: string, end: i64, i: i64 } -> i64
field-end-walk = switch()
| [i >= end] -> end
| [line[@intCast(i)] == 46] -> i
| default |> field-end-walk(line, end, i: i + 1): n -> n

tor field-span-walk { line: string, end: i64, start: i64, ordinal: i64 } -> { start: i64, end: i64 }
field-span-walk = switch()
| [ordinal <= 0] |> field-end-walk(line, end, i: start): e -> { start, end: e }
| default |> field-end-walk(line, end, i: start): e
    |> field-span-walk(line, end, start: e + 1, ordinal: ordinal - 1): r -> r

tor segment-write-fit { row: i64 } -> i64
segment-write-fit = switch()
| [row >= 0 and row < 64] -> 1
| default -> 0

// Append one access's segments to the normalized scan-ordered table. The
// logical count advances for every segment; fixed rows receive only the first
// 64 and overflow counts every row past capacity. Owner is the logical flat
// argument row. Spans enter this helper line-local and are rebased by the
// caller's linestart when written into the source-global table.
tor project-access-segments { line: string, linestart: i64, owner: i64, accesscount: i64, accessend: i64, firststart: i64, segmentcount: i64, segmentoverflow: i64, arguments: [64]i64, ordinals: [64]i64, starts: [64]i64, ends: [64]i64 } -> { count: i64, overflow: i64, arguments: [64]i64, ordinals: [64]i64, starts: [64]i64, ends: [64]i64 }
project-access-segments = capture { count: segmentcount, overflow: segmentoverflow, arguments, ordinals, starts, ends }
    ! as a |> for(0..@as(usize, @intCast(accesscount)))
        ! each ui |> cap64(n: (a.count)): row
            |> segment-write-fit(row: a.count): fit
            |> field-span-walk(line, end: accessend, start: firststart, ordinal: @as(i64, @intCast(ui))): span
            |> captured {
                count: (a.count) + 1,
                overflow: (a.overflow) + (1 - fit),
                arguments[@as(usize, @intCast(row))]: a.arguments[@as(usize, @intCast(row))] * (1 - fit) + owner * fit,
                ordinals[@as(usize, @intCast(row))]: a.ordinals[@as(usize, @intCast(row))] * (1 - fit) + @as(i64, @intCast(ui)) * fit,
                starts[@as(usize, @intCast(row))]: a.starts[@as(usize, @intCast(row))] * (1 - fit) + (linestart + span.start) * fit,
                ends[@as(usize, @intCast(row))]: a.ends[@as(usize, @intCast(row))] * (1 - fit) + (linestart + span.end) * fit
            }
    | captured r -> { r.count, r.overflow, r.arguments, r.ordinals, r.starts, r.ends }

tor segment-count-for { valuekind: i64, fieldcount: i64 } -> i64
segment-count-for = switch()
| [valuekind == 3] -> fieldcount
| default -> 0

// Project one exact call node. `base` is the call node's line-local start;
// child spans produced by reparsing the exact call text are therefore rebased
// structurally rather than rediscovered by byte scanning.
tor tree-call-argument { text: string, base: usize } -> { present: i64, labelstart: i64, labelend: i64, separatorstart: i64, separatorend: i64, valuekind: i64, valuestart: i64, valueend: i64, referencestart: i64, referenceend: i64, dotstart: i64, dotend: i64, fieldstart: i64, fieldend: i64, fieldcount: i64 }
tree-call-argument = std/parser:parse(text, grammar: aburo-line)
| call c |> if(c.kids.len == 2 and c.kids[1].tag == "callargs" and c.kids[1].kids.len == 3 and c.kids[1].kids[2].tag == "argref")
    | then -> { present: 1, labelstart: @as(i64, @intCast(base + c.kids[1].kids[0].start)), labelend: @as(i64, @intCast(base + c.kids[1].kids[0].end)), separatorstart: @as(i64, @intCast(base + c.kids[1].kids[1].start)), separatorend: @as(i64, @intCast(base + c.kids[1].kids[1].end)), valuekind: 1, valuestart: @as(i64, @intCast(base + c.kids[1].kids[2].start)), valueend: @as(i64, @intCast(base + c.kids[1].kids[2].end)), referencestart: @as(i64, @intCast(base + c.kids[1].kids[2].start)), referenceend: @as(i64, @intCast(base + c.kids[1].kids[2].end)), dotstart: -1, dotend: -1, fieldstart: -1, fieldend: -1, fieldcount: 0 }
    | else |> if(c.kids.len == 2 and c.kids[1].tag == "callargs" and c.kids[1].kids.len == 3 and c.kids[1].kids[2].tag == "argaccess")
        | then |> access-count(text: c.kids[1].kids[2].text): fc -> { present: 1, labelstart: @as(i64, @intCast(base + c.kids[1].kids[0].start)), labelend: @as(i64, @intCast(base + c.kids[1].kids[0].end)), separatorstart: @as(i64, @intCast(base + c.kids[1].kids[1].start)), separatorend: @as(i64, @intCast(base + c.kids[1].kids[1].end)), valuekind: 3, valuestart: @as(i64, @intCast(base + c.kids[1].kids[2].start)), valueend: @as(i64, @intCast(base + c.kids[1].kids[2].end)), referencestart: @as(i64, @intCast(base + c.kids[1].kids[2].kids[0].start)), referenceend: @as(i64, @intCast(base + c.kids[1].kids[2].kids[0].end)), dotstart: @as(i64, @intCast(base + c.kids[1].kids[2].kids[1].start)), dotend: @as(i64, @intCast(base + c.kids[1].kids[2].kids[1].end)), fieldstart: @as(i64, @intCast(base + c.kids[1].kids[2].kids[2].start)), fieldend: @as(i64, @intCast(base + c.kids[1].kids[2].kids[2].end)), fieldcount: fc }
        | else |> absent-argument(): r -> r
| parse-error _ |> absent-argument(): r -> r

// Find a call inside a recursive chain tail. base is the line-local start of
// the exact tail text being reparsed.
tor tree-tail-argument { text: string, base: usize, target: usize } -> { present: i64, labelstart: i64, labelend: i64, separatorstart: i64, separatorend: i64, valuekind: i64, valuestart: i64, valueend: i64, referencestart: i64, referenceend: i64, dotstart: i64, dotend: i64, fieldstart: i64, fieldend: i64, fieldcount: i64 }
tree-tail-argument = std/parser:parse(text, grammar: aburo-line)
| tail t |> if(t.kids.len >= 2 and t.kids[1].tag == "call" and base + t.kids[1].start == target)
    | then |> tree-call-argument(text: t.kids[1].text, base: base + t.kids[1].start): r -> r
    | else |> if(t.kids.len == 3 and t.kids[2].tag == "tail")
        | then |> tree-tail-argument(text: t.kids[2].text, base: base + t.kids[2].start, target): r -> r
        | else |> if(t.kids.len == 5 and t.kids[4].tag == "tail")
            | then |> tree-tail-argument(text: t.kids[4].text, base: base + t.kids[4].start, target): r -> r
            | else |> absent-argument(): r -> r
| parse-error _ |> absent-argument(): r -> r

// Arm bodies begin with pipe evidence and then carry a call plus optional
// recursive tail. This mirrors the tail walk without treating arm payload or
// branch-name bytes as invocation interiors.
tor tree-armbody-argument { text: string, base: usize, target: usize } -> { present: i64, labelstart: i64, labelend: i64, separatorstart: i64, separatorend: i64, valuekind: i64, valuestart: i64, valueend: i64, referencestart: i64, referenceend: i64, dotstart: i64, dotend: i64, fieldstart: i64, fieldend: i64, fieldcount: i64 }
tree-armbody-argument = std/parser:parse(text, grammar: aburo-line)
| armbody b |> if(b.kids.len >= 2 and b.kids[1].tag == "call" and base + b.kids[1].start == target)
    | then |> tree-call-argument(text: b.kids[1].text, base: base + b.kids[1].start): r -> r
    | else |> if(b.kids.len == 3 and b.kids[2].tag == "tail")
        | then |> tree-tail-argument(text: b.kids[2].text, base: base + b.kids[2].start, target): r -> r
        | else |> if(b.kids.len == 5 and b.kids[4].tag == "tail")
            | then |> tree-tail-argument(text: b.kids[4].text, base: base + b.kids[4].start, target): r -> r
            | else |> absent-argument(): r -> r
| parse-error _ |> absent-argument(): r -> r

// Find the invocation row selected by the byte-projection's close event in a
// strict line. Root invocations, recursive root tails, and arm bodies are
// covered. Non-grammatical trailing-pipe partial lines return absent here:
// std/parser has no partial-line tree to project honestly yet.
tor tree-line-argument { line: string, target: usize } -> { present: i64, labelstart: i64, labelend: i64, separatorstart: i64, separatorend: i64, valuekind: i64, valuestart: i64, valueend: i64, referencestart: i64, referenceend: i64, dotstart: i64, dotend: i64, fieldstart: i64, fieldend: i64, fieldcount: i64 }
tree-line-argument = std/parser:parse(line, grammar: aburo-line)
| value v |> if(v.kids.len == 1 and v.kids[0].tag == "invocation" and v.kids[0].kids.len >= 1 and v.kids[0].kids[0].tag == "call" and v.kids[0].kids[0].start == target)
    | then |> tree-call-argument(text: v.kids[0].kids[0].text, base: v.kids[0].kids[0].start): r -> r
    | else |> if(v.kids.len == 1 and v.kids[0].tag == "invocation" and v.kids[0].kids.len == 2 and v.kids[0].kids[1].tag == "tail")
        | then |> tree-tail-argument(text: v.kids[0].kids[1].text, base: v.kids[0].kids[1].start, target): r -> r
        | else |> if(v.kids.len == 1 and v.kids[0].tag == "invocation" and v.kids[0].kids.len == 4 and v.kids[0].kids[3].tag == "tail")
            | then |> tree-tail-argument(text: v.kids[0].kids[3].text, base: v.kids[0].kids[3].start, target): r -> r
            | else |> if(v.kids.len == 1 and v.kids[0].tag == "arm" and v.kids[0].kids.len == 4 and v.kids[0].kids[3].tag == "armbody")
                | then |> tree-armbody-argument(text: v.kids[0].kids[3].text, base: v.kids[0].kids[3].start, target): r -> r
                | else |> if(v.kids.len == 1 and v.kids[0].tag == "arm" and v.kids[0].kids.len == 2 and v.kids[0].kids[1].tag == "armbody")
                    | then |> tree-armbody-argument(text: v.kids[0].kids[1].text, base: v.kids[0].kids[1].start, target): r -> r
                    | else |> absent-argument(): r -> r
| parse-error _ |> absent-argument(): r -> r

tor line-argument-at { line: string, target: usize, enabled: i64 } -> { present: i64, labelstart: i64, labelend: i64, separatorstart: i64, separatorend: i64, valuekind: i64, valuestart: i64, valueend: i64, referencestart: i64, referenceend: i64, dotstart: i64, dotend: i64, fieldstart: i64, fieldend: i64, fieldcount: i64 }
line-argument-at = switch()
| [enabled == 0] |> absent-argument(): r -> r
| default |> tree-line-argument(line, target): r -> r

tor argument-write-fit { closeev: i64, present: i64, count: i64 } -> i64
argument-write-fit = switch()
| [closeev == 1 and present == 1 and count < 64] -> 1
| default -> 0

tor argument-write-overflow { closeev: i64, present: i64, count: i64 } -> i64
argument-write-overflow = switch()
| [closeev == 1 and present == 1 and count >= 64] -> 1
| default -> 0

// After the arm name and whitespace: an identifier before the body pipe is
// the payload binding. Otherwise payload is absent and the body starts at the
// end of the branch name, including its whitespace/pipe bytes.
tor arm-tail { line: string, end: i64, nend: i64, at: i64 } -> { payloadstart: i64, payloadend: i64, bodystart: i64 }
arm-tail = switch()
| [at >= end or line[@intCast(at)] == 124] -> { payloadstart: -1, payloadend: -1, bodystart: nend }
| default |> payload-end(line, start: at): pe -> { payloadstart: at, payloadend: pe, bodystart: pe }

tor absent-arm { } -> { kindstart: i64, kindend: i64, namestart: i64, nameend: i64, payloadstart: i64, payloadend: i64, bodystart: i64 }
absent-arm -> { kindstart: -1, kindend: -1, namestart: -1, nameend: -1, payloadstart: -1, payloadend: -1, bodystart: -1 }

tor scan-arm { line: string } -> { kindstart: i64, kindend: i64, namestart: i64, nameend: i64, payloadstart: i64, payloadend: i64, bodystart: i64 }
scan-arm = skip-ws(line, start: 0): marker
    |> if(line.len == 0 or marker >= line.len or (line[@intCast(marker)] != '|' and line[@intCast(marker)] != '!'))
        | then |> absent-arm(): r -> r
        | else |> skip-ws(line, start: marker + 1): ns
            |> arm-name-end(line, start: ns): ne
            |> skip-ws(line, start: ne): aw
            |> arm-tail(line, end: @as(i64, @intCast(line.len)), nend: ne, at: aw): t -> { kindstart: marker, kindend: marker + 1, namestart: ns, nameend: ne, t.payloadstart, t.payloadend, t.bodystart }

// Binding scanner positioned immediately after one invocation's closing
// parenthesis. Phases: 0 consume optional whitespace and require the colon,
// 1 consume post-colon whitespace and require a binding-start byte, 2 consume
// the binding. Anything else means this invocation has no explicit binding;
// strict grammatical acceptance remains owned by std/parser, never by this
// scanner.
tor bind-after-walk { line: string, end: i64, i: i64, phase: i64, start: i64 } -> { start: i64, end: i64 }
bind-after-walk = switch()
| [i >= end and phase == 2] -> { start, end: i }
| [i >= end] -> { start: -1, end: -1 }
| [phase == 0 and (line[@intCast(i)] == 32 or line[@intCast(i)] == 9)] |> bind-after-walk(line, end, i: i + 1, phase: 0, start): r -> { r.start, r.end }
| [phase == 0 and line[@intCast(i)] == 58] |> bind-after-walk(line, end, i: i + 1, phase: 1, start): r -> { r.start, r.end }
| [phase == 0] -> { start: -1, end: -1 }
| [phase == 1 and (line[@intCast(i)] == 32 or line[@intCast(i)] == 9)] |> bind-after-walk(line, end, i: i + 1, phase: 1, start): r -> { r.start, r.end }
| [phase == 1 and ((line[@intCast(i)] >= 97 and line[@intCast(i)] <= 122) or line[@intCast(i)] == 95)] |> bind-after-walk(line, end, i: i + 1, phase: 2, start: i): r -> { r.start, r.end }
| [phase == 1] -> { start: -1, end: -1 }
| [phase == 2 and ((line[@intCast(i)] >= 97 and line[@intCast(i)] <= 122) or (line[@intCast(i)] >= 48 and line[@intCast(i)] <= 57) or line[@intCast(i)] == 95)] |> bind-after-walk(line, end, i: i + 1, phase: 2, start): r -> { r.start, r.end }
| [phase == 2] -> { start, end: i }
| default -> { start: -1, end: -1 }

tor scan-binding-after { line: string, start: i64 } -> { start: i64, end: i64 }
scan-binding-after = bind-after-walk(line, end: @as(i64, @intCast(line.len)), i: start, phase: 0, start: -1): r -> { r.start, r.end }

// Typed multi-argument interior scanners. These scanners do not decide line
// acceptance: std/parser has already accepted the containing line before the
// projection runs. They re-slice the accepted, parenthesis-free typed interior
// into exact label/separator/value/comma rows. An interior that only matches
// the legacy untyped callargs fallback — including a mixed typed/untyped comma
// text — yields no typed rows rather than partially inventing rows.
tor scan-typed-separator { line: string, start: i64 } -> { present: i64, start: i64, end: i64 }
scan-typed-separator = skip-ws(line, start): colonat
|> if(colonat < @as(i64, @intCast(line.len)) and line[@intCast(colonat)] == 58)
    | then |> skip-ws(line, start: colonat + 1): e -> { present: 1, start, end: e }
    | else -> { present: 0, start: -1, end: -1 }

tor ref-start-char { ch: i64 } -> i64
ref-start-char = switch()
| [ch >= 97 and ch <= 122] -> 1
| [ch == 95] -> 1
| default -> 0

// Count additional `.field` segments after the first field. Scanning stops at
// the first non-dot byte; whether that byte legally ends the value is decided
// by the enclosing list walker, keeping value recognition local and exact.
tor scan-access-rest-walk { line: string, i: i64, count: i64 } -> { valid: i64, count: i64, end: i64 }
scan-access-rest-walk = switch()
| [i >= @as(i64, @intCast(line.len))] -> { valid: 1, count, end: i }
| [line[@intCast(i)] != 46] -> { valid: 1, count, end: i }
| [i + 1 >= @as(i64, @intCast(line.len))] -> { valid: 0, count, end: i }
| [((line[@intCast(i + 1)] < 97 or line[@intCast(i + 1)] > 122) and line[@intCast(i + 1)] != 95)] -> { valid: 0, count, end: i }
| default |> payload-end(line, start: i + 1): fieldend
    |> scan-access-rest-walk(line, i: fieldend, count: count + 1): r -> r

tor absent-scanned-value { } -> { present: i64, valuekind: i64, valueend: i64, referenceend: i64, dotstart: i64, dotend: i64, fieldstart: i64, fieldend: i64, fieldcount: i64 }
absent-scanned-value -> { present: 0, valuekind: 0, valueend: -1, referenceend: -1, dotstart: -1, dotend: -1, fieldstart: -1, fieldend: -1, fieldcount: 0 }

tor digit-end-walk { line: string, end: i64, i: i64 } -> i64
digit-end-walk = switch()
| [i >= end] -> i
| [line[@intCast(i)] >= 48 and line[@intCast(i)] <= 57] |> digit-end-walk(line, end, i: i + 1): n -> n
| default -> i

tor digit-end { line: string, start: i64 } -> i64
digit-end = digit-end-walk(line, end: @as(i64, @intCast(line.len)), i: start): n -> n

tor scan-typed-value { line: string, start: i64 } -> { present: i64, valuekind: i64, valueend: i64, referenceend: i64, dotstart: i64, dotend: i64, fieldstart: i64, fieldend: i64, fieldcount: i64 }
scan-typed-value = switch()
| [start < @as(i64, @intCast(line.len)) and line[@intCast(start)] >= 48 and line[@intCast(start)] <= 57] |> digit-end(line, start): intend
    |> if(intend > start)
        | then -> { present: 1, valuekind: 2, valueend: intend, referenceend: -1, dotstart: -1, dotend: -1, fieldstart: -1, fieldend: -1, fieldcount: 0 }
        | else |> absent-scanned-value(): r -> r
| [start >= @as(i64, @intCast(line.len)) or ((line[@intCast(start)] < 97 or line[@intCast(start)] > 122) and line[@intCast(start)] != 95)] |> absent-scanned-value(): r -> r
| default |> payload-end(line, start): referenceend
    |> if(referenceend < @as(i64, @intCast(line.len)) and line[@intCast(referenceend)] == 46)
        | then |> if(referenceend + 1 < @as(i64, @intCast(line.len)) and ((line[@intCast(referenceend + 1)] >= 97 and line[@intCast(referenceend + 1)] <= 122) or line[@intCast(referenceend + 1)] == 95))
            | then |> payload-end(line, start: referenceend + 1): firstfieldend
                |> scan-access-rest-walk(line, i: firstfieldend, count: 0): rest
                |> if(rest.valid == 1)
                    | then -> { present: 1, valuekind: 3, valueend: (rest.end), referenceend, dotstart: referenceend, dotend: referenceend + 1, fieldstart: referenceend + 1, fieldend: firstfieldend, fieldcount: 1 + rest.count }
                    | else |> absent-scanned-value(): r -> r
            | else |> absent-scanned-value(): r -> r
        | else -> { present: 1, valuekind: 1, valueend: referenceend, referenceend, dotstart: -1, dotend: -1, fieldstart: -1, fieldend: -1, fieldcount: 0 }

tor absent-scanned-argument { } -> { present: i64, labelstart: i64, labelend: i64, separatorstart: i64, separatorend: i64, valuekind: i64, valuestart: i64, valueend: i64, referencestart: i64, referenceend: i64, dotstart: i64, dotend: i64, fieldstart: i64, fieldend: i64, fieldcount: i64, commastart: i64, commaend: i64 }
absent-scanned-argument -> { present: 0, labelstart: -1, labelend: -1, separatorstart: -1, separatorend: -1, valuekind: 0, valuestart: -1, valueend: -1, referencestart: -1, referenceend: -1, dotstart: -1, dotend: -1, fieldstart: -1, fieldend: -1, fieldcount: 0, commastart: -1, commaend: -1 }

tor ref-start-for { valuekind: i64, start: i64 } -> i64
ref-start-for = switch()
| [valuekind == 1 or valuekind == 3] -> start
| default -> -1

tor scan-typed-argument { line: string, end: i64, start: i64 } -> { present: i64, labelstart: i64, labelend: i64, separatorstart: i64, separatorend: i64, valuekind: i64, valuestart: i64, valueend: i64, referencestart: i64, referenceend: i64, dotstart: i64, dotend: i64, fieldstart: i64, fieldend: i64, fieldcount: i64, commastart: i64, commaend: i64 }
scan-typed-argument = arm-name-end(line, start): labelend
|> if(start < end and labelend > start)
    | then |> scan-typed-separator(line, start: labelend): sep
        |> if(sep.present == 1)
            | then |> scan-typed-value(line, start: sep.end): value
                |> ref-start-for(value.valuekind, start: sep.end): refstart
                |> if(value.present == 1)
                    | then -> { present: 1, labelstart: start, labelend, separatorstart: sep.start, separatorend: sep.end, valuekind: (value.valuekind), valuestart: sep.end, valueend: (value.valueend), referencestart: refstart, referenceend: (value.referenceend), dotstart: (value.dotstart), dotend: (value.dotend), fieldstart: (value.fieldstart), fieldend: (value.fieldend), fieldcount: (value.fieldcount), commastart: -1, commaend: -1 }
                    | else |> absent-scanned-argument(): r -> r
            | else |> absent-scanned-argument(): r -> r
    | else |> absent-scanned-argument(): r -> r

// Scan the whitespace-admitting comma separator whose owned span begins exactly
// at the preceding value end. This mirrors the grammar regex `[ \t]*,[ \t]*`.
tor scan-argument-comma { line: string, start: i64 } -> { present: i64, start: i64, end: i64 }
scan-argument-comma = skip-ws(line, start): commaat
|> if(commaat < @as(i64, @intCast(line.len)) and line[@intCast(commaat)] == 44)
    | then |> skip-ws(line, start: commaat + 1): e -> { present: 1, start, end: e }
    | else -> { present: 0, start: -1, end: -1 }

// Validate and count one complete typed comma-separated list inside
// [start,end). Mixed or malformed lists are not partial row evidence: they are
// the legacy untyped interior for projection purposes unless the strict typed
// grammar can account for every argument.
tor scan-typed-list-count { line: string, end: i64, start: i64 } -> { valid: i64, count: i64 }
scan-typed-list-count = scan-typed-argument(line, end, start): arg
|> switch()
| [arg.present == 0] -> { valid: 0, count: 0 }
| [arg.valueend == end] -> { valid: 1, count: 1 }
| default |> scan-argument-comma(line, start: (arg.valueend)): comma
    |> if(comma.present == 1 and comma.end < end)
        | then |> scan-typed-list-count(line, end, start: comma.end): rest
            |> if(rest.valid == 1)
                | then -> { valid: 1, count: 1 + rest.count }
                | else -> { valid: 0, count: 0 }
        | else -> { valid: 0, count: 0 }

// Return the ordinal-th argument in an already validated list and attach the
// comma that follows it. The final argument keeps comma -1. This function does
// not revalidate the list; scan-typed-list-count owns that gate.
tor scan-typed-argument-at { line: string, end: i64, start: i64, ordinal: i64 } -> { present: i64, labelstart: i64, labelend: i64, separatorstart: i64, separatorend: i64, valuekind: i64, valuestart: i64, valueend: i64, referencestart: i64, referenceend: i64, dotstart: i64, dotend: i64, fieldstart: i64, fieldend: i64, fieldcount: i64, commastart: i64, commaend: i64 }
scan-typed-argument-at = scan-typed-argument(line, end, start): arg
|> if(ordinal <= 0)
    | then |> scan-argument-comma(line, start: (arg.valueend)): comma
        |> if(comma.present == 1 and comma.end <= end)
            | then -> { present: (arg.present), labelstart: (arg.labelstart), labelend: (arg.labelend), separatorstart: (arg.separatorstart), separatorend: (arg.separatorend), valuekind: (arg.valuekind), valuestart: (arg.valuestart), valueend: (arg.valueend), referencestart: (arg.referencestart), referenceend: (arg.referenceend), dotstart: (arg.dotstart), dotend: (arg.dotend), fieldstart: (arg.fieldstart), fieldend: (arg.fieldend), fieldcount: (arg.fieldcount), commastart: comma.start, commaend: comma.end }
            | else -> { present: (arg.present), labelstart: (arg.labelstart), labelend: (arg.labelend), separatorstart: (arg.separatorstart), separatorend: (arg.separatorend), valuekind: (arg.valuekind), valuestart: (arg.valuestart), valueend: (arg.valueend), referencestart: (arg.referencestart), referenceend: (arg.referenceend), dotstart: (arg.dotstart), dotend: (arg.dotend), fieldstart: (arg.fieldstart), fieldend: (arg.fieldend), fieldcount: (arg.fieldcount), commastart: (arg.commastart), commaend: (arg.commaend) }
    | else |> scan-argument-comma(line, start: (arg.valueend)): comma
        |> scan-typed-argument-at(line, end, start: comma.end, ordinal: ordinal - 1): rest -> { present: (rest.present), labelstart: (rest.labelstart), labelend: (rest.labelend), separatorstart: (rest.separatorstart), separatorend: (rest.separatorend), valuekind: (rest.valuekind), valuestart: (rest.valuestart), valueend: (rest.valueend), referencestart: (rest.referencestart), referenceend: (rest.referenceend), dotstart: (rest.dotstart), dotend: (rest.dotend), fieldstart: (rest.fieldstart), fieldend: (rest.fieldend), fieldcount: (rest.fieldcount), commastart: (rest.commastart), commaend: (rest.commaend) }

// Project every typed argument owned by one closing invocation. The strict
// grammar owns acceptance; scan-typed-list-count gates out legacy untyped or
// mixed interiors. Rows are scan-ordered, ordinals are zero-based within the
// invocation, and comma evidence attaches to the argument it follows.
tor project-typed-arguments { line: string, linestart: i64, invocationrow: i64, openpos: i64, closepos: i64, enabled: i64, count: i64, overflow: i64, segmentcount: i64, segmentoverflow: i64, invocations: [64]i64, ordinals: [64]i64, labelstarts: [64]i64, labelends: [64]i64, separatorstarts: [64]i64, separatorends: [64]i64, valuekinds: [64]i64, valuestarts: [64]i64, valueends: [64]i64, referencestarts: [64]i64, referenceends: [64]i64, commastarts: [64]i64, commaends: [64]i64, dotstarts: [64]i64, dotends: [64]i64, fieldstarts: [64]i64, fieldends: [64]i64, fieldcounts: [64]i64, segmentarguments: [64]i64, segmentordinals: [64]i64, segmentstarts: [64]i64, segmentends: [64]i64 } -> { count: i64, overflow: i64, segmentcount: i64, segmentoverflow: i64, invocations: [64]i64, ordinals: [64]i64, labelstarts: [64]i64, labelends: [64]i64, separatorstarts: [64]i64, separatorends: [64]i64, valuekinds: [64]i64, valuestarts: [64]i64, valueends: [64]i64, referencestarts: [64]i64, referenceends: [64]i64, commastarts: [64]i64, commaends: [64]i64, dotstarts: [64]i64, dotends: [64]i64, fieldstarts: [64]i64, fieldends: [64]i64, fieldcounts: [64]i64, segmentarguments: [64]i64, segmentordinals: [64]i64, segmentstarts: [64]i64, segmentends: [64]i64 }
project-typed-arguments = switch()
| [enabled == 0] -> { count, overflow, segmentcount, segmentoverflow, invocations, ordinals, labelstarts, labelends, separatorstarts, separatorends, valuekinds, valuestarts, valueends, referencestarts, referenceends, commastarts, commaends, dotstarts, dotends, fieldstarts, fieldends, fieldcounts, segmentarguments, segmentordinals, segmentstarts, segmentends }
| default |> scan-typed-list-count(line, end: closepos, start: openpos + 1): list
    |> capture { count, overflow, segmentcount, segmentoverflow, invocations, ordinals, labelstarts, labelends, separatorstarts, separatorends, valuekinds, valuestarts, valueends, referencestarts, referenceends, commastarts, commaends, dotstarts, dotends, fieldstarts, fieldends, fieldcounts, segmentarguments, segmentordinals, segmentstarts, segmentends }
    ! as a |> for(0..@as(usize, @intCast(list.count * list.valid)))
        ! each ui |> scan-typed-argument-at(line, end: closepos, start: openpos + 1, ordinal: @as(i64, @intCast(ui))): arg
            |> argument-write-fit(closeev: 1, present: (arg.present), count: (a.count)): fit
            |> argument-write-overflow(closeev: 1, present: (arg.present), count: (a.count)): over
            |> cap64(n: (a.count)): row
            |> segment-count-for(arg.valuekind, arg.fieldcount): accesssegmentcount
            |> project-access-segments(line, linestart, owner: (a.count), accesscount: accesssegmentcount, accessend: arg.valueend, firststart: arg.referenceend + 1, segmentcount: (a.segmentcount), segmentoverflow: (a.segmentoverflow), arguments: a.segmentarguments, ordinals: a.segmentordinals, starts: a.segmentstarts, ends: a.segmentends): segs
            |> captured {
                count: (a.count) + arg.present,
                overflow: (a.overflow) + over,
                segmentcount: segs.count,
                segmentoverflow: segs.overflow,
                segmentarguments: segs.arguments,
                segmentordinals: segs.ordinals,
                segmentstarts: segs.starts,
                segmentends: segs.ends,
                invocations[@as(usize, @intCast(row))]: a.invocations[@as(usize, @intCast(row))] * (1 - fit) + invocationrow * fit,
                ordinals[@as(usize, @intCast(row))]: a.ordinals[@as(usize, @intCast(row))] * (1 - fit) + @as(i64, @intCast(ui)) * fit,
                labelstarts[@as(usize, @intCast(row))]: a.labelstarts[@as(usize, @intCast(row))] * (1 - fit) + (linestart + arg.labelstart) * fit,
                labelends[@as(usize, @intCast(row))]: a.labelends[@as(usize, @intCast(row))] * (1 - fit) + (linestart + arg.labelend) * fit,
                separatorstarts[@as(usize, @intCast(row))]: a.separatorstarts[@as(usize, @intCast(row))] * (1 - fit) + (linestart + arg.separatorstart) * fit,
                separatorends[@as(usize, @intCast(row))]: a.separatorends[@as(usize, @intCast(row))] * (1 - fit) + (linestart + arg.separatorend) * fit,
                valuekinds[@as(usize, @intCast(row))]: a.valuekinds[@as(usize, @intCast(row))] * (1 - fit) + arg.valuekind * fit,
                valuestarts[@as(usize, @intCast(row))]: a.valuestarts[@as(usize, @intCast(row))] * (1 - fit) + (linestart + arg.valuestart) * fit,
                valueends[@as(usize, @intCast(row))]: a.valueends[@as(usize, @intCast(row))] * (1 - fit) + (linestart + arg.valueend) * fit,
                referencestarts[@as(usize, @intCast(row))]: a.referencestarts[@as(usize, @intCast(row))] * (1 - fit) + (linestart + arg.referencestart) * fit,
                referenceends[@as(usize, @intCast(row))]: a.referenceends[@as(usize, @intCast(row))] * (1 - fit) + (linestart + arg.referenceend) * fit,
                commastarts[@as(usize, @intCast(row))]: a.commastarts[@as(usize, @intCast(row))] * (1 - fit) + (if(arg.commastart == -1) -1 else linestart + arg.commastart) * fit,
                commaends[@as(usize, @intCast(row))]: a.commaends[@as(usize, @intCast(row))] * (1 - fit) + (if(arg.commaend == -1) -1 else linestart + arg.commaend) * fit,
                dotstarts[@as(usize, @intCast(row))]: a.dotstarts[@as(usize, @intCast(row))] * (1 - fit) + (if(arg.dotstart == -1) -1 else linestart + arg.dotstart) * fit,
                dotends[@as(usize, @intCast(row))]: a.dotends[@as(usize, @intCast(row))] * (1 - fit) + (if(arg.dotend == -1) -1 else linestart + arg.dotend) * fit,
                fieldstarts[@as(usize, @intCast(row))]: a.fieldstarts[@as(usize, @intCast(row))] * (1 - fit) + (if(arg.fieldstart == -1) -1 else linestart + arg.fieldstart) * fit,
                fieldends[@as(usize, @intCast(row))]: a.fieldends[@as(usize, @intCast(row))] * (1 - fit) + (if(arg.fieldend == -1) -1 else linestart + arg.fieldend) * fit,
                fieldcounts[@as(usize, @intCast(row))]: a.fieldcounts[@as(usize, @intCast(row))] * (1 - fit) + arg.fieldcount * fit
            }
    | captured r -> { r.count, r.overflow, r.segmentcount, r.segmentoverflow, r.invocations, r.ordinals, r.labelstarts, r.labelends, r.separatorstarts, r.separatorends, r.valuekinds, r.valuestarts, r.valueends, r.referencestarts, r.referenceends, r.commastarts, r.commaends, r.dotstarts, r.dotends, r.fieldstarts, r.fieldends, r.fieldcounts, r.segmentarguments, r.segmentordinals, r.segmentstarts, r.segmentends }

// Character-class and row-event helpers for the ordered byte projection.
tor token-char { ch: i64 } -> i64
token-char = switch()
| [ch >= 97 and ch <= 122] -> 1
| [ch >= 48 and ch <= 57] -> 1
| [ch == 45] -> 1
| default -> 0

tor open-call { ch: i64, tokactive: i64, incall: i64, scanok: i64 } -> i64
open-call = switch()
| [ch == 40 and tokactive == 1 and incall == 0 and scanok == 1] -> 1
| default -> 0

tor close-call { ch: i64, incall: i64, scanok: i64 } -> i64
close-call = switch()
| [ch == 41 and incall == 1 and scanok == 1] -> 1
| default -> 0

tor close-fit { closeev: i64, count: i64 } -> i64
close-fit = switch()
| [closeev == 1 and count < 64] -> 1
| default -> 0

tor close-overflow { closeev: i64, count: i64 } -> i64
close-overflow = switch()
| [closeev == 1 and count >= 64] -> 1
| default -> 0

// Ownership past the fixed item-table boundary. The itemizer exposes exact
// rows only through item 15 while count/overflow stay honest; therefore a
// non-arm invocation line after the end of row 15 cannot be joined to an
// exact item boundary here. -1 is explicit unknown ownership, never a clamp
// to item 15. An arm line is exempt only when it hits an in-capacity arm row:
// armitems then carries its owning item ordinal directly, including ordinals
// beyond the item table boundary. Arm-table overflow has no such witness and
// therefore remains unknown rather than inheriting the last arm or item.
tor overflow-owner-unknown { itemoverflow: i64, linestart: i64, end15: i64, isarm: i64, armhit: i64 } -> i64
overflow-owner-unknown = switch()
| [itemoverflow > 0 and linestart >= end15 and (isarm == 0 or armhit == 0)] -> 1
| default -> 0

tor owner-for { owneritem: i64, unknown: i64 } -> i64
owner-for = switch()
| [unknown == 1] -> -1
| default -> owneritem

tor item-flag-fit { owneritem: i64, closefit: i64 } -> i64
item-flag-fit = switch()
| [closefit == 1 and owneritem >= 0 and owneritem < 16] -> 1
| default -> 0

// A chain step after step zero is an unbound-chain crossing when its
// immediate producer invocation had no explicit `: name` binding. The state
// belongs to the consuming step because that is where hidden dataflow would
// cross the pipe; a binding on an earlier row never excuses a later unnamed
// producer. Step zero has no same-chain invocation producer: at root it is
// the chain head, and in an arm body the payload-binding crossing is arm
// evidence rather than this refusal class.
tor chain-state { step: i64, producerbound: i64 } -> i64
chain-state = switch()
| [step > 0 and producerbound == 0] -> 1
| default -> 0

tor zero-tables { } -> { itemunboundchain: [16]i64, invocationitems: [64]i64, invocationsteps: [64]i64, invocationarms: [64]i64, callstarts: [64]i64, callends: [64]i64, verbstarts: [64]i64, verbends: [64]i64, argstarts: [64]i64, argends: [64]i64, bindstarts: [64]i64, bindends: [64]i64, chainstates: [64]i64, armkinds: [32]i64, kindstarts: [32]i64, kindends: [32]i64, namestarts: [32]i64, nameends: [32]i64, payloadstarts: [32]i64, payloadends: [32]i64, bodystarts: [32]i64, bodyends: [32]i64, argumentinvocations: [64]i64, argumentordinals: [64]i64, argumentlabelstarts: [64]i64, argumentlabelends: [64]i64, argumentseparatorstarts: [64]i64, argumentseparatorends: [64]i64, argumentvaluekinds: [64]i64, argumentvaluestarts: [64]i64, argumentvalueends: [64]i64, argumentreferencestarts: [64]i64, argumentreferenceends: [64]i64, argumentcommastarts: [64]i64, argumentcommaends: [64]i64, argumentdotstarts: [64]i64, argumentdotends: [64]i64, argumentfieldstarts: [64]i64, argumentfieldends: [64]i64, argumentfieldcounts: [64]i64, argumentfieldsegmentarguments: [64]i64, argumentfieldsegmentordinals: [64]i64, argumentfieldsegmentstarts: [64]i64, argumentfieldsegmentends: [64]i64 }

zero-tables -> { itemunboundchain: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, invocationitems: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, invocationsteps: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, invocationarms: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, callstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, callends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, verbstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, verbends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, bindstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, bindends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, chainstates: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, armkinds: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, kindstarts: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, kindends: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, namestarts: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, nameends: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, payloadstarts: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, payloadends: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, bodystarts: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, bodyends: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentinvocations: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentordinals: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentlabelstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentlabelends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentseparatorstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentseparatorends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentvaluekinds: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentvaluestarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentvalueends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentreferencestarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentreferenceends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentcommastarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentcommaends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentdotstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentdotends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentfieldstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentfieldends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentfieldcounts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentfieldsegmentarguments: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentfieldsegmentordinals: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentfieldsegmentstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, argumentfieldsegmentends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 } }

// Parse one source turn into the evaluator-facing flat projection. The fixed
// bounds are the conformance-slice bounds measured by the oracle: 16 items,
// 64 invocation rows, and 32 arm rows. Overflow is counted explicitly. When
// item overflow removes root boundary evidence, invocationitems carries -1
// for unknown ownership while call/verb/argument rows remain present; arm
// invocations may still carry exact ordinals because armitems owns that join.

// ===== L02/L03 capture-skeleton and native-expression projection =====
// Second-pass structural projection over capture-block items. The strict
// grammar owns per-line acceptance (capturehead/capturedhead/closebrace/
// fieldline in aburo/itemizer); this pass owns brace-block membership,
// seed/write row evidence, and left-associative binary expression rows
// folded from the accepted right-recursive grammar chains. All spans are
// source-global end-exclusive. Operator identity: 1 `+`, 2 binary `-`,
// 3 `*`; -1 marks a leaf row. Leaf kinds follow the evaluator-state-
// arithmetic design: 1 binding reference, 2 literal, 3 capture-field read.
// Byte classification below only re-slices structure the grammar already
// accepted inside exact spans; it never decides acceptance.


// Bracket detection inside an already grammar-accepted factor text. Re-slice
// only; never acceptance.
tor bracket-walk { text: string, end: i64, i: i64 } -> i64
bracket-walk = switch()
| [i >= end] -> 0
| [text[@intCast(i)] == 91] -> 1
| default |> bracket-walk(text, end, i: i + 1): r -> r

tor bracket-in { text: string } -> i64
bracket-in = bracket-walk(text, end: @as(i64, @intCast(text.len)), i: 0): r -> r

// Indexed store-row read leaf. The index expression is projected into the
// same flat expression table; the leaf row's otherwise-unused left slot
// carries the index tree root row (oper -1 marks leaf rows, so left is free
// on them). leafkind 4 = indexed store-row read.
tor expr-indexed-leaf { source: string, text: string, base: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 } -> { root: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 }
expr-indexed-leaf = std/parser:parse(text, grammar: aburo-line)
| exprpath p |> if(p.kids.len >= 2 and p.kids[1].tag == "exprindex" and p.kids[1].kids.len == 3)
    | then |> expr-project(source, text: p.kids[1].kids[1].text, base: base + @as(i64, @intCast(p.kids[1].kids[1].start)), count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends): xp
        |> expr-emit(source, oper: -1, left: xp.root, right: -1, leafkind: 4, leafstart: base, leafend: base + @as(i64, @intCast(text.len)), xp.count, xp.overflow, xp.opers, xp.lefts, xp.rights, xp.leafkinds, xp.leafstarts, xp.leafends): em -> { root: em.row, em.count, em.overflow, em.opers, em.lefts, em.rights, em.leafkinds, em.leafstarts, em.leafends }
    | else |> expr-emit(source, oper: -1, left: -1, right: -1, leafkind: 4, leafstart: base, leafend: base + @as(i64, @intCast(text.len)), count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends): em -> { root: em.row, em.count, em.overflow, em.opers, em.lefts, em.rights, em.leafkinds, em.leafstarts, em.leafends }
| parse-error _ |> expr-emit(source, oper: -1, left: -1, right: -1, leafkind: 4, leafstart: base, leafend: base + @as(i64, @intCast(text.len)), count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends): em -> { root: em.row, em.count, em.overflow, em.opers, em.lefts, em.rights, em.leafkinds, em.leafstarts, em.leafends }

// Arm-body block-open detection. An arm whose body is `|> captured {` or
// `|> stored {` opens a structured write block owned by later field lines.
// Returns 0 none, 2 captured, 5 stored. Reparse transport only; the line was
// already accepted by the strict grammar.
tor armbody-block-kind { text: string } -> i64
armbody-block-kind = std/parser:parse(text, grammar: aburo-line)
| armbody b |> if(b.kids.len == 2 and b.kids[1].tag == "armblock")
    | then |> if(b.kids[1].text.len > 0 and b.kids[1].text[0] == 99)
        | then -> 2
        | else |> if(b.kids[1].text.len > 0 and b.kids[1].text[0] == 105)
            | then -> 8
            | else -> 5
    | else -> 0
| parse-error _ -> 0

tor armblock-open-kind { line: string } -> i64
armblock-open-kind = std/parser:parse(line, grammar: aburo-line)
| value v |> if(v.kids.len == 1 and v.kids[0].tag == "arm" and v.kids[0].kids.len == 4 and v.kids[0].kids[3].tag == "armbody")
    | then |> armbody-block-kind(text: v.kids[0].kids[3].text): r -> r
    | else |> if(v.kids.len == 1 and v.kids[0].tag == "arm" and v.kids[0].kids.len == 2 and v.kids[0].kids[1].tag == "armbody")
        | then |> armbody-block-kind(text: v.kids[0].kids[1].text): r -> r
        | else |> if(v.kids.len == 1 and v.kids[0].tag == "guardarm" and v.kids[0].kids.len == 6 and v.kids[0].kids[5].tag == "armbody")
            | then |> armbody-block-kind(text: v.kids[0].kids[5].text): r -> r
            | else -> 0
| parse-error _ -> 0

// Arm-opened insert-block root-name evidence. An arm body `|> insert(root) {`
// opens the same insertion block a line-initial inserthead opens; the root
// name span is re-sliced here line-locally from the already strict grammar
// acceptance. isinsert 1 only for the insert armblock shape.
tor armbody-insert-name { text: string } -> { isinsert: i64, namestart: i64, nameend: i64 }
armbody-insert-name = std/parser:parse(text, grammar: aburo-line)
| armbody b |> if(b.kids.len == 2 and b.kids[1].tag == "armblock" and b.kids[1].kids.len == 3)
    | then -> { isinsert: 1, namestart: @as(i64, @intCast(b.kids[1].kids[1].start)), nameend: @as(i64, @intCast(b.kids[1].kids[1].end)) }
    | else -> { isinsert: 0, namestart: -1, nameend: -1 }
| parse-error _ -> { isinsert: 0, namestart: -1, nameend: -1 }

tor armblock-insert-shape { line: string } -> { isinsert: i64, namestart: i64, nameend: i64 }
armblock-insert-shape = std/parser:parse(line, grammar: aburo-line)
| value v |> if(v.kids.len == 1 and v.kids[0].tag == "arm" and v.kids[0].kids.len == 4 and v.kids[0].kids[3].tag == "armbody")
    | then |> armbody-insert-name(text: v.kids[0].kids[3].text): n -> { n.isinsert, namestart: @as(i64, @intCast(v.kids[0].kids[3].start)) + n.namestart, nameend: @as(i64, @intCast(v.kids[0].kids[3].start)) + n.nameend }
    | else |> if(v.kids.len == 1 and v.kids[0].tag == "arm" and v.kids[0].kids.len == 2 and v.kids[0].kids[1].tag == "armbody")
        | then |> armbody-insert-name(text: v.kids[0].kids[1].text): n -> { n.isinsert, namestart: @as(i64, @intCast(v.kids[0].kids[1].start)) + n.namestart, nameend: @as(i64, @intCast(v.kids[0].kids[1].start)) + n.nameend }
        | else |> if(v.kids.len == 1 and v.kids[0].tag == "guardarm" and v.kids[0].kids.len == 6 and v.kids[0].kids[5].tag == "armbody")
            | then |> armbody-insert-name(text: v.kids[0].kids[5].text): n -> { n.isinsert, namestart: @as(i64, @intCast(v.kids[0].kids[5].start)) + n.namestart, nameend: @as(i64, @intCast(v.kids[0].kids[5].start)) + n.nameend }
            | else -> { isinsert: 0, namestart: -1, nameend: -1 }
| parse-error _ -> { isinsert: 0, namestart: -1, nameend: -1 }

// Close-brace continuation evidence. `} |> captured {` / stored / insert
// atomically closes the prior block and opens the next write block on one
// structural line. The line itself owns no field row; later field lines belong
// to the newly opened block. Reparse transport only.
tor closechain-shape { line: string } -> { ischain: i64, blockkind: i64, namestart: i64, nameend: i64 }
closechain-shape = std/parser:parse(line, grammar: aburo-line)
| value v |> if(v.kids.len == 1 and v.kids[0].tag == "closechain" and v.kids[0].kids.len == 3 and v.kids[0].kids[2].tag == "armblock")
    | then |> if(v.kids[0].kids[2].text.len > 0 and v.kids[0].kids[2].text[0] == 99)
        | then -> { ischain: 1, blockkind: 2, namestart: -1, nameend: -1 }
        | else |> if(v.kids[0].kids[2].text.len > 0 and v.kids[0].kids[2].text[0] == 105 and v.kids[0].kids[2].kids.len == 3)
            | then -> { ischain: 1, blockkind: 8, namestart: @as(i64, @intCast(v.kids[0].kids[2].kids[1].start)), nameend: @as(i64, @intCast(v.kids[0].kids[2].kids[1].end)) }
            | else -> { ischain: 1, blockkind: 5, namestart: -1, nameend: -1 }
    | else -> { ischain: 0, blockkind: 0, namestart: -1, nameend: -1 }
| parse-error _ -> { ischain: 0, blockkind: 0, namestart: -1, nameend: -1 }

// Arm-body bounded-for shape. `! outer x |> for(lo..hi)` keeps the arm row
// and also carries one control-producer row; the nested arms indented under
// it belong to that control instance. Spans returned here are line-local.
tor armbody-for-shape { line: string } -> { isfor: i64, lostart: i64, lotext: string, histart: i64, hitext: string }
armbody-for-shape = std/parser:parse(line, grammar: aburo-line)
| value v |> if(v.kids.len == 1 and v.kids[0].tag == "arm" and v.kids[0].kids.len == 4 and v.kids[0].kids[3].tag == "armbody" and v.kids[0].kids[3].kids.len == 2 and v.kids[0].kids[3].kids[1].tag == "forline" and v.kids[0].kids[3].kids[1].kids.len == 5)
    | then -> { isfor: 1, lostart: @as(i64, @intCast(v.kids[0].kids[3].kids[1].kids[1].start)), lotext: v.kids[0].kids[3].kids[1].kids[1].text, histart: @as(i64, @intCast(v.kids[0].kids[3].kids[1].kids[3].start)), hitext: v.kids[0].kids[3].kids[1].kids[3].text }
    | else |> if(v.kids.len == 1 and v.kids[0].tag == "arm" and v.kids[0].kids.len == 2 and v.kids[0].kids[1].tag == "armbody" and v.kids[0].kids[1].kids.len == 2 and v.kids[0].kids[1].kids[1].tag == "forline" and v.kids[0].kids[1].kids[1].kids.len == 5)
        | then -> { isfor: 1, lostart: @as(i64, @intCast(v.kids[0].kids[1].kids[1].kids[1].start)), lotext: v.kids[0].kids[1].kids[1].kids[1].text, histart: @as(i64, @intCast(v.kids[0].kids[1].kids[1].kids[3].start)), hitext: v.kids[0].kids[1].kids[1].kids[3].text }
        | else -> { isfor: 0, lostart: -1, lotext: "", histart: -1, hitext: "" }
| parse-error _ -> { isfor: 0, lostart: -1, lotext: "", histart: -1, hitext: "" }

// Guard arm structure. Reparse transport over an already strict line. cmpoper
// 1 `==`, 2 `>`; spans line-local end-exclusive.
tor absent-guard { } -> { isguard: i64, cmpop: i64, lostart: i64, lotext: string, histart: i64, hitext: string }
absent-guard -> { isguard: 0, cmpop: 0, lostart: -1, lotext: "", histart: -1, hitext: "" }

tor cmpop-of { text: string } -> i64
cmpop-of = switch()
| [text.len == 0] -> 0
| [text[0] == 61] -> 1
| [text[0] == 62] -> 2
| [text[0] == 60] -> 3
| default -> 0

tor guard-shape { line: string } -> { isguard: i64, cmpop: i64, lostart: i64, lotext: string, histart: i64, hitext: string }
guard-shape = std/parser:parse(line, grammar: aburo-line)
| value v |> if(v.kids.len == 1 and v.kids[0].tag == "guardarm" and v.kids[0].kids.len == 6 and v.kids[0].kids[3].kids.len == 3)
    | then |> cmpop-of(text: v.kids[0].kids[3].kids[1].text): cpo -> { isguard: 1, cmpop: cpo, lostart: @as(i64, @intCast(v.kids[0].kids[3].kids[0].start)), lotext: v.kids[0].kids[3].kids[0].text, histart: @as(i64, @intCast(v.kids[0].kids[3].kids[2].start)), hitext: v.kids[0].kids[3].kids[2].text }
    | else |> absent-guard(): r -> r
| parse-error _ |> absent-guard(): r -> r

// Indexed-and-qualified shape of an already-accepted write/store path text.
// qualified means root + index + at least one field segment. Index spans are
// relative to the path text.
tor absent-storepath { } -> { indexedqualified: i64, indexstart: i64, indextext: string }
absent-storepath -> { indexedqualified: 0, indexstart: -1, indextext: "" }

tor storepath-shape { text: string } -> { indexedqualified: i64, indexstart: i64, indextext: string }
storepath-shape = std/parser:parse(text, grammar: aburo-line)
| exprpath p |> if(p.kids.len == 3 and p.kids[1].tag == "exprindex" and p.kids[1].kids.len == 3)
    | then -> { indexedqualified: 1, indexstart: @as(i64, @intCast(p.kids[1].kids[1].start)), indextext: p.kids[1].kids[1].text }
    | else |> absent-storepath(): r -> r
| parse-error _ |> absent-storepath(): r -> r

tor capline-kind { line: string } -> { kind: i64, namestart: i64, nameend: i64, pathstart: i64, pathend: i64, pathtext: string, dotted: i64, exprstart: i64, exprend: i64, exprtext: string, expr2start: i64, expr2end: i64, expr2text: string }
capline-kind = std/parser:parse(line, grammar: aburo-line)
| value v |> if(v.kids.len == 1 and v.kids[0].tag == "capturehead" and v.kids[0].kids.len == 3)
    | then -> { kind: 1, namestart: @as(i64, @intCast(v.kids[0].kids[1].start)), nameend: @as(i64, @intCast(v.kids[0].kids[1].end)), pathstart: -1, pathend: -1, pathtext: "", dotted: 0, exprstart: -1, exprend: -1, exprtext: "", expr2start: -1, expr2end: -1, expr2text: "" }
    | else |> if(v.kids.len == 1 and v.kids[0].tag == "capturedhead")
        | then -> { kind: 2, namestart: -1, nameend: -1, pathstart: -1, pathend: -1, pathtext: "", dotted: 0, exprstart: -1, exprend: -1, exprtext: "", expr2start: -1, expr2end: -1, expr2text: "" }
        | else |> if(v.kids.len == 1 and v.kids[0].tag == "closebrace")
            | then -> { kind: 3, namestart: -1, nameend: -1, pathstart: -1, pathend: -1, pathtext: "", dotted: 0, exprstart: -1, exprend: -1, exprtext: "", expr2start: -1, expr2end: -1, expr2text: "" }
            | else |> if(v.kids.len == 1 and v.kids[0].tag == "fieldline" and v.kids[0].kids.len == 4)
                | then -> { kind: 4, namestart: -1, nameend: -1, pathstart: @as(i64, @intCast(v.kids[0].kids[1].start)), pathend: @as(i64, @intCast(v.kids[0].kids[1].end)), pathtext: v.kids[0].kids[1].text, dotted: @min(1, @as(i64, @intCast(v.kids[0].kids[1].kids.len))), exprstart: @as(i64, @intCast(v.kids[0].kids[3].start)), exprend: @as(i64, @intCast(v.kids[0].kids[3].end)), exprtext: v.kids[0].kids[3].text, expr2start: -1, expr2end: -1, expr2text: "" }
                | else |> if(v.kids.len == 1 and v.kids[0].tag == "forline" and v.kids[0].kids.len == 5)
                    | then -> { kind: 5, namestart: -1, nameend: -1, pathstart: -1, pathend: -1, pathtext: "", dotted: 0, exprstart: @as(i64, @intCast(v.kids[0].kids[1].start)), exprend: @as(i64, @intCast(v.kids[0].kids[1].end)), exprtext: v.kids[0].kids[1].text, expr2start: @as(i64, @intCast(v.kids[0].kids[3].start)), expr2end: @as(i64, @intCast(v.kids[0].kids[3].end)), expr2text: v.kids[0].kids[3].text }
                    | else |> if(v.kids.len == 1 and v.kids[0].tag == "forblockline")
                        | then -> { kind: 6, namestart: -1, nameend: -1, pathstart: -1, pathend: -1, pathtext: "", dotted: 0, exprstart: -1, exprend: -1, exprtext: "", expr2start: -1, expr2end: -1, expr2text: "" }
                        | else |> if(v.kids.len == 1 and v.kids[0].tag == "storehead" and v.kids[0].kids.len == 5)
                            | then -> { kind: 7, namestart: @as(i64, @intCast(v.kids[0].kids[1].start)), nameend: @as(i64, @intCast(v.kids[0].kids[1].end)), pathstart: -1, pathend: -1, pathtext: "", dotted: 0, exprstart: @as(i64, @intCast(v.kids[0].kids[3].start)), exprend: @as(i64, @intCast(v.kids[0].kids[3].end)), exprtext: "", expr2start: -1, expr2end: -1, expr2text: "" }
                            | else |> if(v.kids.len == 1 and v.kids[0].tag == "inserthead" and v.kids[0].kids.len == 3)
                                | then -> { kind: 8, namestart: @as(i64, @intCast(v.kids[0].kids[1].start)), nameend: @as(i64, @intCast(v.kids[0].kids[1].end)), pathstart: -1, pathend: -1, pathtext: "", dotted: 0, exprstart: -1, exprend: -1, exprtext: "", expr2start: -1, expr2end: -1, expr2text: "" }
                                | else |> if(v.kids.len == 1 and v.kids[0].tag == "storedhead")
                                    | then -> { kind: 9, namestart: -1, nameend: -1, pathstart: -1, pathend: -1, pathtext: "", dotted: 0, exprstart: -1, exprend: -1, exprtext: "", expr2start: -1, expr2end: -1, expr2text: "" }
                                    | else |> if(v.kids.len == 1 and v.kids[0].tag == "closechain")
                                        | then -> { kind: 10, namestart: -1, nameend: -1, pathstart: -1, pathend: -1, pathtext: "", dotted: 0, exprstart: -1, exprend: -1, exprtext: "", expr2start: -1, expr2end: -1, expr2text: "" }
                                        | else -> { kind: 0, namestart: -1, nameend: -1, pathstart: -1, pathend: -1, pathtext: "", dotted: 0, exprstart: -1, exprend: -1, exprtext: "", expr2start: -1, expr2end: -1, expr2text: "" }
| parse-error _ -> { kind: 0, namestart: -1, nameend: -1, pathstart: -1, pathend: -1, pathtext: "", dotted: 0, exprstart: -1, exprend: -1, exprtext: "", expr2start: -1, expr2end: -1, expr2text: "" }

tor owner-for-hit { itemhit: i64, nextitem: i64, curitem: i64 } -> i64
owner-for-hit = switch()
| [itemhit == 1] -> nextitem
| default -> curitem

tor kind-is { kind: i64, want: i64 } -> i64
kind-is = switch()
| [kind == want] -> 1
| default -> 0

tor field-in-block { kind: i64, blockkind: i64, wantblock: i64 } -> i64
field-in-block = switch()
| [kind == 4 and blockkind == wantblock] -> 1
| default -> 0

tor fit-under { count: i64, cap: i64 } -> i64
fit-under = switch()
| [count < cap] -> 1
| default -> 0

tor over-at { count: i64, cap: i64 } -> i64
over-at = switch()
| [count >= cap] -> 1
| default -> 0

tor expr-spans-equal { source: string, astart: i64, aend: i64, bstart: i64, bend: i64 } -> i64
expr-spans-equal = switch()
| [astart >= aend and bstart >= bend] -> 1
| [astart >= aend or bstart >= bend] -> 0
| [source[@intCast(astart)] != source[@intCast(bstart)]] -> 0
| default |> expr-spans-equal(source, astart: astart + 1, aend, bstart: bstart + 1, bend): r -> r

// Literal leaves are pure values: one row may witness every occurrence of the
// same integer spelling in one source. Sharing literals keeps expression-row
// capacity proportional to distinct evidence rather than repetition count.
tor expr-literal-find { source: string, leafstart: i64, leafend: i64, row: i64, count: i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 } -> i64
expr-literal-find = switch()
| [leafstart < 0 or leafend <= leafstart] -> -1
| [row >= count or row >= 512] -> -1
| default |> cape(n: row): rc
    |> ate(t: leafkinds, i: rc): lk
    |> ate(t: leafstarts, i: rc): ls
    |> ate(t: leafends, i: rc): le
    |> expr-spans-equal(source, astart: ls, aend: le, bstart: leafstart, bend: leafend): eq
    |> if(lk == 2 and eq == 1)
        | then -> row
        | else |> expr-literal-find(source, leafstart, leafend, row: row + 1, count, leafkinds, leafstarts, leafends): r -> r

tor expr-emit { source: string, oper: i64, left: i64, right: i64, leafkind: i64, leafstart: i64, leafend: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 } -> { row: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 }
expr-emit = expr-literal-find(source, leafstart, leafend, row: 0, count, leafkinds, leafstarts, leafends): existing
    |> pass64(n: if(oper == -1 and leafkind == 2) 1 else 0): litfit
    |> pass64(n: if(litfit == 1) existing else -1): hit
    |> pass64(n: if(hit >= 0) hit else @min(count, 511)): retrow
    |> capture { count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends }
    ! as a |> pass64(n: if(hit >= 0) 1 else 0): dupe
        |> pass64(n: if(hit >= 0) hit else a.count): rawrow
        |> cape(n: rawrow): row
        |> fit-under(a.count, cap: 512): fit0
        |> pass64(n: fit0 + dupe - fit0 * dupe): fit
        |> over-at(a.count, cap: 512): nofit0
        |> pass64(n: nofit0 * (1 - dupe)): nofit
        |> captured {
            count: a.count + 1 - dupe,
            overflow: a.overflow + nofit,
            opers[@as(usize, @intCast(row))]: a.opers[@as(usize, @intCast(row))] * (1 - fit) + oper * fit,
            lefts[@as(usize, @intCast(row))]: a.lefts[@as(usize, @intCast(row))] * (1 - fit) + left * fit,
            rights[@as(usize, @intCast(row))]: a.rights[@as(usize, @intCast(row))] * (1 - fit) + right * fit,
            leafkinds[@as(usize, @intCast(row))]: a.leafkinds[@as(usize, @intCast(row))] * (1 - fit) + leafkind * fit,
            leafstarts[@as(usize, @intCast(row))]: a.leafstarts[@as(usize, @intCast(row))] * (1 - fit) + leafstart * fit,
            leafends[@as(usize, @intCast(row))]: a.leafends[@as(usize, @intCast(row))] * (1 - fit) + leafend * fit
        }
    | captured r -> { row: retrow, r.count, r.overflow, r.opers, r.lefts, r.rights, r.leafkinds, r.leafstarts, r.leafends }

tor op-of { text: string } -> i64
op-of = switch()
| [text[0] == 43] -> 1
| [text[0] == 45] -> 2
| [text[0] == 42] -> 3
| [text[0] == 47] -> 4
| [text[0] == 37] -> 5
| [text[0] == 60] -> 6
| [text[0] == 62] -> 7
| [text[0] == 38] -> 8
| [text[0] == 94] -> 9
| [text[0] == 124] -> 10
| default -> -1

tor dot-walk { text: string, end: i64, i: i64 } -> i64
dot-walk = switch()
| [i >= end] -> 0
| [text[@intCast(i)] == 46] -> 1
| default |> dot-walk(text, end, i: i + 1): r -> r

tor dot-in { text: string } -> i64
dot-in = dot-walk(text, end: @as(i64, @intCast(text.len)), i: 0): r -> r

tor dotted-for { kind: i64, line: string, pathstart: i64, pathend: i64 } -> i64
dotted-for = switch()
| [kind != 4] -> 0
| default |> dot-walk(text: line, end: pathend, i: pathstart): r -> r

tor leaf-class-for { text: string, dotted: i64 } -> i64
leaf-class-for = switch()
| [text.len == 0] -> 0
| [text[0] >= 48 and text[0] <= 57] -> 2
| [text[0] == 45] -> 2
| [dotted == 1] -> 3
| default -> 1

tor expr-factor { source: string, text: string, base: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 } -> { root: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 }
expr-factor = std/parser:parse(text, grammar: aburo-line)
| factor f |> if(text.len > 0 and text[0] == 40)
    | then |> expr-project(source, text: f.kids[0].text, base: base + @as(i64, @intCast(f.kids[0].start)), count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends): r -> r
    | else |> bracket-in(text): brk
        |> if(brk == 1)
            | then |> expr-indexed-leaf(source, text, base, count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends): rr -> rr
            | else |> dot-in(text): dotted
                |> leaf-class-for(text, dotted): lk
                |> expr-emit(source, oper: -1, left: -1, right: -1, leafkind: lk, leafstart: base, leafend: base + @as(i64, @intCast(text.len)), count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends): em -> { root: em.row, em.count, em.overflow, em.opers, em.lefts, em.rights, em.leafkinds, em.leafstarts, em.leafends }
| parse-error _ -> { root: -1, count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends }

tor expr-termrest { source: string, text: string, base: i64, leftrow: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 } -> { root: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 }
expr-termrest = capture { root: leftrow, count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends, resttext: text, restbase: base, active: 1[i64] }
    ! as a |> for(0..512)
        ! each _ |> if(a.active == 1)
            | then |> std/parser:parse(a.resttext, grammar: aburo-line)
                | termrest r |> if(r.kids.len == 4)
                    | then |> op-of(text: r.kids[1].text): oper
                        |> expr-factor(source, text: r.kids[2].text, base: a.restbase + @as(i64, @intCast(r.kids[2].start)), a.count, a.overflow, a.opers, a.lefts, a.rights, a.leafkinds, a.leafstarts, a.leafends): t
                        |> expr-emit(source, oper, left: a.root, right: t.root, leafkind: 0, leafstart: -1, leafend: -1, t.count, t.overflow, t.opers, t.lefts, t.rights, t.leafkinds, t.leafstarts, t.leafends): em
                        |> captured {
                            root: em.row,
                            em.count,
                            em.overflow,
                            em.opers,
                            em.lefts,
                            em.rights,
                            em.leafkinds,
                            em.leafstarts,
                            em.leafends,
                            resttext: r.kids[3].text,
                            restbase: a.restbase + @as(i64, @intCast(r.kids[3].start)),
                            active: 1
                        }
                    | else |> captured {
                        a.root,
                        a.count,
                        a.overflow,
                        a.opers,
                        a.lefts,
                        a.rights,
                        a.leafkinds,
                        a.leafstarts,
                        a.leafends,
                        a.resttext,
                        a.restbase,
                        active: 0
                    }
                | parse-error _ |> captured {
                    a.root,
                    a.count,
                    a.overflow,
                    a.opers,
                    a.lefts,
                    a.rights,
                    a.leafkinds,
                    a.leafstarts,
                    a.leafends,
                    a.resttext,
                    a.restbase,
                    active: 0
                }
            | else |> captured {
                a.root,
                a.count,
                a.overflow,
                a.opers,
                a.lefts,
                a.rights,
                a.leafkinds,
                a.leafstarts,
                a.leafends,
                a.resttext,
                a.restbase,
                a.active
            }
    | captured z -> { z.root, z.count, z.overflow, z.opers, z.lefts, z.rights, z.leafkinds, z.leafstarts, z.leafends }

tor expr-term { source: string, text: string, base: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 } -> { root: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 }
expr-term = std/parser:parse(text, grammar: aburo-line)
| term t |> expr-factor(source, text: t.kids[0].text, base: base + @as(i64, @intCast(t.kids[0].start)), count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends): f
    |> expr-termrest(source, text: t.kids[1].text, base: base + @as(i64, @intCast(t.kids[1].start)), leftrow: f.root, f.count, f.overflow, f.opers, f.lefts, f.rights, f.leafkinds, f.leafstarts, f.leafends): r -> r
| parse-error _ -> { root: -1, count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends }

tor expr-addexprrest { source: string, text: string, base: i64, leftrow: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 } -> { root: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 }
expr-addexprrest = capture { root: leftrow, count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends, resttext: text, restbase: base, active: 1[i64] }
    ! as a |> for(0..512)
        ! each _ |> if(a.active == 1)
            | then |> std/parser:parse(a.resttext, grammar: aburo-line)
                | addexprrest r |> if(r.kids.len == 4)
                    | then |> op-of(text: r.kids[1].text): oper
                        |> expr-term(source, text: r.kids[2].text, base: a.restbase + @as(i64, @intCast(r.kids[2].start)), a.count, a.overflow, a.opers, a.lefts, a.rights, a.leafkinds, a.leafstarts, a.leafends): t
                        |> expr-emit(source, oper, left: a.root, right: t.root, leafkind: 0, leafstart: -1, leafend: -1, t.count, t.overflow, t.opers, t.lefts, t.rights, t.leafkinds, t.leafstarts, t.leafends): em
                        |> captured {
                            root: em.row,
                            em.count,
                            em.overflow,
                            em.opers,
                            em.lefts,
                            em.rights,
                            em.leafkinds,
                            em.leafstarts,
                            em.leafends,
                            resttext: r.kids[3].text,
                            restbase: a.restbase + @as(i64, @intCast(r.kids[3].start)),
                            active: 1
                        }
                    | else |> captured {
                        a.root,
                        a.count,
                        a.overflow,
                        a.opers,
                        a.lefts,
                        a.rights,
                        a.leafkinds,
                        a.leafstarts,
                        a.leafends,
                        a.resttext,
                        a.restbase,
                        active: 0
                    }
                | parse-error _ |> captured {
                    a.root,
                    a.count,
                    a.overflow,
                    a.opers,
                    a.lefts,
                    a.rights,
                    a.leafkinds,
                    a.leafstarts,
                    a.leafends,
                    a.resttext,
                    a.restbase,
                    active: 0
                }
            | else |> captured {
                a.root,
                a.count,
                a.overflow,
                a.opers,
                a.lefts,
                a.rights,
                a.leafkinds,
                a.leafstarts,
                a.leafends,
                a.resttext,
                a.restbase,
                a.active
            }
    | captured z -> { z.root, z.count, z.overflow, z.opers, z.lefts, z.rights, z.leafkinds, z.leafstarts, z.leafends }

tor expr-addexpr { source: string, text: string, base: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 } -> { root: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 }
expr-addexpr = std/parser:parse(text, grammar: aburo-line)
| addexpr t |> expr-term(source, text: t.kids[0].text, base: base + @as(i64, @intCast(t.kids[0].start)), count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends): f
    |> expr-addexprrest(source, text: t.kids[1].text, base: base + @as(i64, @intCast(t.kids[1].start)), leftrow: f.root, f.count, f.overflow, f.opers, f.lefts, f.rights, f.leafkinds, f.leafstarts, f.leafends): r -> r
| parse-error _ -> { root: -1, count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends }

tor expr-shiftrest { source: string, text: string, base: i64, leftrow: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 } -> { root: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 }
expr-shiftrest = capture { root: leftrow, count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends, resttext: text, restbase: base, active: 1[i64] }
    ! as a |> for(0..512)
        ! each _ |> if(a.active == 1)
            | then |> std/parser:parse(a.resttext, grammar: aburo-line)
                | shiftrest r |> if(r.kids.len == 4)
                    | then |> op-of(text: r.kids[1].text): oper
                        |> expr-addexpr(source, text: r.kids[2].text, base: a.restbase + @as(i64, @intCast(r.kids[2].start)), a.count, a.overflow, a.opers, a.lefts, a.rights, a.leafkinds, a.leafstarts, a.leafends): t
                        |> expr-emit(source, oper, left: a.root, right: t.root, leafkind: 0, leafstart: -1, leafend: -1, t.count, t.overflow, t.opers, t.lefts, t.rights, t.leafkinds, t.leafstarts, t.leafends): em
                        |> captured {
                            root: em.row,
                            em.count,
                            em.overflow,
                            em.opers,
                            em.lefts,
                            em.rights,
                            em.leafkinds,
                            em.leafstarts,
                            em.leafends,
                            resttext: r.kids[3].text,
                            restbase: a.restbase + @as(i64, @intCast(r.kids[3].start)),
                            active: 1
                        }
                    | else |> captured {
                        a.root,
                        a.count,
                        a.overflow,
                        a.opers,
                        a.lefts,
                        a.rights,
                        a.leafkinds,
                        a.leafstarts,
                        a.leafends,
                        a.resttext,
                        a.restbase,
                        active: 0
                    }
                | parse-error _ |> captured {
                    a.root,
                    a.count,
                    a.overflow,
                    a.opers,
                    a.lefts,
                    a.rights,
                    a.leafkinds,
                    a.leafstarts,
                    a.leafends,
                    a.resttext,
                    a.restbase,
                    active: 0
                }
            | else |> captured {
                a.root,
                a.count,
                a.overflow,
                a.opers,
                a.lefts,
                a.rights,
                a.leafkinds,
                a.leafstarts,
                a.leafends,
                a.resttext,
                a.restbase,
                a.active
            }
    | captured z -> { z.root, z.count, z.overflow, z.opers, z.lefts, z.rights, z.leafkinds, z.leafstarts, z.leafends }

tor expr-shiftexpr { source: string, text: string, base: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 } -> { root: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 }
expr-shiftexpr = std/parser:parse(text, grammar: aburo-line)
| shiftexpr t |> expr-addexpr(source, text: t.kids[0].text, base: base + @as(i64, @intCast(t.kids[0].start)), count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends): f
    |> expr-shiftrest(source, text: t.kids[1].text, base: base + @as(i64, @intCast(t.kids[1].start)), leftrow: f.root, f.count, f.overflow, f.opers, f.lefts, f.rights, f.leafkinds, f.leafstarts, f.leafends): r -> r
| parse-error _ -> { root: -1, count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends }

tor expr-bitandrest { source: string, text: string, base: i64, leftrow: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 } -> { root: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 }
expr-bitandrest = capture { root: leftrow, count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends, resttext: text, restbase: base, active: 1[i64] }
    ! as a |> for(0..512)
        ! each _ |> if(a.active == 1)
            | then |> std/parser:parse(a.resttext, grammar: aburo-line)
                | bitandrest r |> if(r.kids.len == 4)
                    | then |> op-of(text: r.kids[1].text): oper
                        |> expr-shiftexpr(source, text: r.kids[2].text, base: a.restbase + @as(i64, @intCast(r.kids[2].start)), a.count, a.overflow, a.opers, a.lefts, a.rights, a.leafkinds, a.leafstarts, a.leafends): t
                        |> expr-emit(source, oper, left: a.root, right: t.root, leafkind: 0, leafstart: -1, leafend: -1, t.count, t.overflow, t.opers, t.lefts, t.rights, t.leafkinds, t.leafstarts, t.leafends): em
                        |> captured {
                            root: em.row,
                            em.count,
                            em.overflow,
                            em.opers,
                            em.lefts,
                            em.rights,
                            em.leafkinds,
                            em.leafstarts,
                            em.leafends,
                            resttext: r.kids[3].text,
                            restbase: a.restbase + @as(i64, @intCast(r.kids[3].start)),
                            active: 1
                        }
                    | else |> captured {
                        a.root,
                        a.count,
                        a.overflow,
                        a.opers,
                        a.lefts,
                        a.rights,
                        a.leafkinds,
                        a.leafstarts,
                        a.leafends,
                        a.resttext,
                        a.restbase,
                        active: 0
                    }
                | parse-error _ |> captured {
                    a.root,
                    a.count,
                    a.overflow,
                    a.opers,
                    a.lefts,
                    a.rights,
                    a.leafkinds,
                    a.leafstarts,
                    a.leafends,
                    a.resttext,
                    a.restbase,
                    active: 0
                }
            | else |> captured {
                a.root,
                a.count,
                a.overflow,
                a.opers,
                a.lefts,
                a.rights,
                a.leafkinds,
                a.leafstarts,
                a.leafends,
                a.resttext,
                a.restbase,
                a.active
            }
    | captured z -> { z.root, z.count, z.overflow, z.opers, z.lefts, z.rights, z.leafkinds, z.leafstarts, z.leafends }

tor expr-bitand { source: string, text: string, base: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 } -> { root: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 }
expr-bitand = std/parser:parse(text, grammar: aburo-line)
| bitand t |> expr-shiftexpr(source, text: t.kids[0].text, base: base + @as(i64, @intCast(t.kids[0].start)), count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends): f
    |> expr-bitandrest(source, text: t.kids[1].text, base: base + @as(i64, @intCast(t.kids[1].start)), leftrow: f.root, f.count, f.overflow, f.opers, f.lefts, f.rights, f.leafkinds, f.leafstarts, f.leafends): r -> r
| parse-error _ -> { root: -1, count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends }

tor expr-bitxorrest { source: string, text: string, base: i64, leftrow: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 } -> { root: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 }
expr-bitxorrest = capture { root: leftrow, count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends, resttext: text, restbase: base, active: 1[i64] }
    ! as a |> for(0..512)
        ! each _ |> if(a.active == 1)
            | then |> std/parser:parse(a.resttext, grammar: aburo-line)
                | bitxorrest r |> if(r.kids.len == 4)
                    | then |> op-of(text: r.kids[1].text): oper
                        |> expr-bitand(source, text: r.kids[2].text, base: a.restbase + @as(i64, @intCast(r.kids[2].start)), a.count, a.overflow, a.opers, a.lefts, a.rights, a.leafkinds, a.leafstarts, a.leafends): t
                        |> expr-emit(source, oper, left: a.root, right: t.root, leafkind: 0, leafstart: -1, leafend: -1, t.count, t.overflow, t.opers, t.lefts, t.rights, t.leafkinds, t.leafstarts, t.leafends): em
                        |> captured {
                            root: em.row,
                            em.count,
                            em.overflow,
                            em.opers,
                            em.lefts,
                            em.rights,
                            em.leafkinds,
                            em.leafstarts,
                            em.leafends,
                            resttext: r.kids[3].text,
                            restbase: a.restbase + @as(i64, @intCast(r.kids[3].start)),
                            active: 1
                        }
                    | else |> captured {
                        a.root,
                        a.count,
                        a.overflow,
                        a.opers,
                        a.lefts,
                        a.rights,
                        a.leafkinds,
                        a.leafstarts,
                        a.leafends,
                        a.resttext,
                        a.restbase,
                        active: 0
                    }
                | parse-error _ |> captured {
                    a.root,
                    a.count,
                    a.overflow,
                    a.opers,
                    a.lefts,
                    a.rights,
                    a.leafkinds,
                    a.leafstarts,
                    a.leafends,
                    a.resttext,
                    a.restbase,
                    active: 0
                }
            | else |> captured {
                a.root,
                a.count,
                a.overflow,
                a.opers,
                a.lefts,
                a.rights,
                a.leafkinds,
                a.leafstarts,
                a.leafends,
                a.resttext,
                a.restbase,
                a.active
            }
    | captured z -> { z.root, z.count, z.overflow, z.opers, z.lefts, z.rights, z.leafkinds, z.leafstarts, z.leafends }

tor expr-bitxor { source: string, text: string, base: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 } -> { root: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 }
expr-bitxor = std/parser:parse(text, grammar: aburo-line)
| bitxor t |> expr-bitand(source, text: t.kids[0].text, base: base + @as(i64, @intCast(t.kids[0].start)), count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends): f
    |> expr-bitxorrest(source, text: t.kids[1].text, base: base + @as(i64, @intCast(t.kids[1].start)), leftrow: f.root, f.count, f.overflow, f.opers, f.lefts, f.rights, f.leafkinds, f.leafstarts, f.leafends): r -> r
| parse-error _ -> { root: -1, count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends }

tor expr-exprrest { source: string, text: string, base: i64, leftrow: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 } -> { root: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 }
expr-exprrest = capture { root: leftrow, count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends, resttext: text, restbase: base, active: 1[i64] }
    ! as a |> for(0..512)
        ! each _ |> if(a.active == 1)
            | then |> std/parser:parse(a.resttext, grammar: aburo-line)
                | exprrest r |> if(r.kids.len == 4)
                    | then |> op-of(text: r.kids[1].text): oper
                        |> expr-bitxor(source, text: r.kids[2].text, base: a.restbase + @as(i64, @intCast(r.kids[2].start)), a.count, a.overflow, a.opers, a.lefts, a.rights, a.leafkinds, a.leafstarts, a.leafends): t
                        |> expr-emit(source, oper, left: a.root, right: t.root, leafkind: 0, leafstart: -1, leafend: -1, t.count, t.overflow, t.opers, t.lefts, t.rights, t.leafkinds, t.leafstarts, t.leafends): em
                        |> captured {
                            root: em.row,
                            em.count,
                            em.overflow,
                            em.opers,
                            em.lefts,
                            em.rights,
                            em.leafkinds,
                            em.leafstarts,
                            em.leafends,
                            resttext: r.kids[3].text,
                            restbase: a.restbase + @as(i64, @intCast(r.kids[3].start)),
                            active: 1
                        }
                    | else |> captured {
                        a.root,
                        a.count,
                        a.overflow,
                        a.opers,
                        a.lefts,
                        a.rights,
                        a.leafkinds,
                        a.leafstarts,
                        a.leafends,
                        a.resttext,
                        a.restbase,
                        active: 0
                    }
                | parse-error _ |> captured {
                    a.root,
                    a.count,
                    a.overflow,
                    a.opers,
                    a.lefts,
                    a.rights,
                    a.leafkinds,
                    a.leafstarts,
                    a.leafends,
                    a.resttext,
                    a.restbase,
                    active: 0
                }
            | else |> captured {
                a.root,
                a.count,
                a.overflow,
                a.opers,
                a.lefts,
                a.rights,
                a.leafkinds,
                a.leafstarts,
                a.leafends,
                a.resttext,
                a.restbase,
                a.active
            }
    | captured z -> { z.root, z.count, z.overflow, z.opers, z.lefts, z.rights, z.leafkinds, z.leafstarts, z.leafends }

tor expr-project { source: string, text: string, base: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 } -> { root: i64, count: i64, overflow: i64, opers: [512]i64, lefts: [512]i64, rights: [512]i64, leafkinds: [512]i64, leafstarts: [512]i64, leafends: [512]i64 }
expr-project = std/parser:parse(text, grammar: aburo-line)
| expr e |> expr-bitxor(source, text: e.kids[0].text, base: base + @as(i64, @intCast(e.kids[0].start)), count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends): t
    |> expr-exprrest(source, text: e.kids[1].text, base: base + @as(i64, @intCast(e.kids[1].start)), leftrow: t.root, t.count, t.overflow, t.opers, t.lefts, t.rights, t.leafkinds, t.leafstarts, t.leafends): r -> r
| parse-error _ -> { root: -1, count, overflow, opers, lefts, rights, leafkinds, leafstarts, leafends }



// One capture-structure projection pass over the source lines. Item
// ownership joins the itemizer's starts table exactly as the invocation
// projection does; everything else is owned here. blockkind: 0 outside,
// 1 inside a capture seed block, 2 inside a captured write block. caprow is
// the open seed block's capture row. blockid counts captured-write blocks
// from zero, so writes sharing one update block carry one block identity —
// the evaluator's atomic-snapshot unit. Seeds and writes carry written-order
// ordinals within their blocks. Malformed or out-of-block field lines project
// no rows: block membership is the evidence, never partial invention.
tor cap-second-pass { source: string, itemcount: i64, itemstarts: [16]i64 } -> { capcount: i64, capitems: [32]i64, capnamestarts: [32]i64, capnameends: [32]i64, capoverflow: i64, seedcount: i64, seedcaptures: [128]i64, seedordinals: [128]i64, seedfieldstarts: [128]i64, seedfieldends: [128]i64, seedexprs: [128]i64, seedoverflow: i64, writecount: i64, writeitems: [64]i64, writeblocks: [64]i64, writeordinals: [64]i64, writepathstarts: [64]i64, writepathends: [64]i64, writequalifieds: [64]i64, writerhsexprs: [64]i64, writeoverflow: i64, exprcount: i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exproverflow: i64 }

cap-second-pass = capture {
    pos: 0[i64], curitem: -1[i64], nextitem: 0[i64], blockkind: 0[i64], caprow: -1[i64], blockid: -1[i64], seedseq: 0[i64], writeseq: 0[i64],
    capcount: 0[i64], capoverflow: 0[i64], seedcount: 0[i64], seedoverflow: 0[i64], writecount: 0[i64], writeoverflow: 0[i64], exprcount: 0[i64], exproverflow: 0[i64],
    capitems: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, capnamestarts: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, capnameends: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    seedcaptures: [128]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, seedordinals: [128]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, seedfieldstarts: [128]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, seedfieldends: [128]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, seedexprs: [128]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    writeitems: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeblocks: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writeordinals: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writepathstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writepathends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writequalifieds: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, writerhsexprs: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    expropers: [512]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, exprlefts: [512]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, exprrights: [512]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, exprleafkinds: [512]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, exprleafstarts: [512]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, exprleafends: [512]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
}
! as a |> std/string:split(s: source, sep: "\n")
    ! piece line |> capline-kind(line): lk
        |> armblock-open-kind(line): abk
        |> closechain-shape(line): ccs
        |> cap16(n: a.nextitem): itemcap
        |> item-hit(a.pos, next: a.nextitem, count: itemcount, start: itemstarts[@as(usize, @intCast(itemcap))]): itemhit
        |> owner-for-hit(itemhit, a.nextitem, a.curitem): owneritem
        |> dotted-for(lk.kind, line, lk.pathstart, lk.pathend): realdotted
        |> expr-project(source, text: if(lk.kind == 4 and a.blockkind != 0) lk.exprtext else "", base: a.pos + lk.exprstart, count: a.exprcount, overflow: a.exproverflow, opers: a.expropers, lefts: a.exprlefts, rights: a.exprrights, leafkinds: a.exprleafkinds, leafstarts: a.exprleafstarts, leafends: a.exprleafends): xp
        |> kind-is(lk.kind, want: 1): iscaphead
        |> kind-is(lk.kind, want: 2): iscaptured
        |> field-in-block(lk.kind, a.blockkind, wantblock: 1): seedpresent
        |> field-in-block(lk.kind, a.blockkind, wantblock: 2): writepresent
        |> fit-under(count: a.capcount, cap: 32): capfit
        |> fit-under(count: a.seedcount, cap: 128): seedcapfit
        |> fit-under(count: a.writecount, cap: 64): writecapfit
        |> cap32(n: a.capcount): capslot
        |> cap128(n: a.seedcount): seedslot
        |> cap64(n: a.writecount): writeslot
        |> captured {
            pos: a.pos + @as(i64, @intCast(line.len)) + 1,
            curitem: owneritem,
            nextitem: a.nextitem + itemhit,
            blockkind: if(lk.kind == 1) 1 else if(lk.kind == 2 or abk == 2 or ccs.blockkind == 2) 2 else if(lk.kind == 3 or lk.kind == 10) 0 else a.blockkind,
            caprow: if(lk.kind == 1) a.capcount else if(lk.kind == 2 or lk.kind == 3) -1 else a.caprow,
            blockid: a.blockid + iscaptured + @as(i64, @intFromBool(abk == 2 or ccs.blockkind == 2)),
            seedseq: if(lk.kind == 1) 0 else a.seedseq + seedpresent,
            writeseq: if(lk.kind == 2 or abk == 2 or ccs.blockkind == 2) 0 else a.writeseq + writepresent,
            capcount: a.capcount + iscaphead,
            capoverflow: a.capoverflow + iscaphead * (1 - capfit),
            seedcount: a.seedcount + seedpresent,
            seedoverflow: a.seedoverflow + seedpresent * (1 - seedcapfit),
            writecount: a.writecount + writepresent,
            writeoverflow: a.writeoverflow + writepresent * (1 - writecapfit),
            exprcount: xp.count,
            exproverflow: xp.overflow,
            expropers: xp.opers,
            exprlefts: xp.lefts,
            exprrights: xp.rights,
            exprleafkinds: xp.leafkinds,
            exprleafstarts: xp.leafstarts,
            exprleafends: xp.leafends,
            capitems[@as(usize, @intCast(capslot))]: a.capitems[@as(usize, @intCast(capslot))] * (1 - iscaphead * capfit) + owneritem * iscaphead * capfit,
            capnamestarts[@as(usize, @intCast(capslot))]: a.capnamestarts[@as(usize, @intCast(capslot))] * (1 - iscaphead * capfit) + (a.pos + lk.namestart) * iscaphead * capfit,
            capnameends[@as(usize, @intCast(capslot))]: a.capnameends[@as(usize, @intCast(capslot))] * (1 - iscaphead * capfit) + (a.pos + lk.nameend) * iscaphead * capfit,
            seedcaptures[@as(usize, @intCast(seedslot))]: a.seedcaptures[@as(usize, @intCast(seedslot))] * (1 - seedpresent * seedcapfit) + a.caprow * seedpresent * seedcapfit,
            seedordinals[@as(usize, @intCast(seedslot))]: a.seedordinals[@as(usize, @intCast(seedslot))] * (1 - seedpresent * seedcapfit) + a.seedseq * seedpresent * seedcapfit,
            seedfieldstarts[@as(usize, @intCast(seedslot))]: a.seedfieldstarts[@as(usize, @intCast(seedslot))] * (1 - seedpresent * seedcapfit) + (a.pos + lk.pathstart) * seedpresent * seedcapfit,
            seedfieldends[@as(usize, @intCast(seedslot))]: a.seedfieldends[@as(usize, @intCast(seedslot))] * (1 - seedpresent * seedcapfit) + (a.pos + lk.pathend) * seedpresent * seedcapfit,
            seedexprs[@as(usize, @intCast(seedslot))]: a.seedexprs[@as(usize, @intCast(seedslot))] * (1 - seedpresent * seedcapfit) + xp.root * seedpresent * seedcapfit,
            writeitems[@as(usize, @intCast(writeslot))]: a.writeitems[@as(usize, @intCast(writeslot))] * (1 - writepresent * writecapfit) + owneritem * writepresent * writecapfit,
            writeblocks[@as(usize, @intCast(writeslot))]: a.writeblocks[@as(usize, @intCast(writeslot))] * (1 - writepresent * writecapfit) + a.blockid * writepresent * writecapfit,
            writeordinals[@as(usize, @intCast(writeslot))]: a.writeordinals[@as(usize, @intCast(writeslot))] * (1 - writepresent * writecapfit) + a.writeseq * writepresent * writecapfit,
            writepathstarts[@as(usize, @intCast(writeslot))]: a.writepathstarts[@as(usize, @intCast(writeslot))] * (1 - writepresent * writecapfit) + (a.pos + lk.pathstart) * writepresent * writecapfit,
            writepathends[@as(usize, @intCast(writeslot))]: a.writepathends[@as(usize, @intCast(writeslot))] * (1 - writepresent * writecapfit) + (a.pos + lk.pathend) * writepresent * writecapfit,
            writequalifieds[@as(usize, @intCast(writeslot))]: a.writequalifieds[@as(usize, @intCast(writeslot))] * (1 - writepresent * writecapfit) + realdotted * writepresent * writecapfit,
            writerhsexprs[@as(usize, @intCast(writeslot))]: a.writerhsexprs[@as(usize, @intCast(writeslot))] * (1 - writepresent * writecapfit) + xp.root * writepresent * writecapfit
        }
| captured r -> { r.capcount, r.capitems, r.capnamestarts, r.capnameends, r.capoverflow, r.seedcount, r.seedcaptures, r.seedordinals, r.seedfieldstarts, r.seedfieldends, r.seedexprs, r.seedoverflow, r.writecount, r.writeitems, r.writeblocks, r.writeordinals, r.writepathstarts, r.writepathends, r.writequalifieds, r.writerhsexprs, r.writeoverflow, r.exprcount, r.expropers, r.exprlefts, r.exprrights, r.exprleafkinds, r.exprleafstarts, r.exprleafends, r.exproverflow }


// ===== L04/L06/L08 control/store projection pass =====
// One structural projection pass over the same source lines for the control
// and store surfaces: bounded-for range rows, block-bodied-for refusal
// evidence, switch guard rows, store construction/field rows, insertion
// rows, insert field values, and indexed stored-write rows. The strict
// grammar owns per-line acceptance; block membership, ordinals, exact spans,
// and expression tree projection are owned here. The expression table is
// SEEDED from the capture pass output so all expression rows share one index
// space; rows append in pass order, never scan order — join by row index,
// never by position. Stored-write qualification is exact re-slicing of the
// grammar-accepted path: root + index + at least one field segment. Unindexed
// or unqualified paths project qualified=0 rows; lowering owns the refusal
// and suppression.

pub tor ctl-second-pass { source: string, itemcount: i64, itemstarts: [16]i64, seedexprcount: i64, seedexproverflow: i64, seedexpropers: [512]i64, seedexprlefts: [512]i64, seedexprrights: [512]i64, seedexprleafkinds: [512]i64, seedexprleafstarts: [512]i64, seedexprleafends: [512]i64 } -> { storecount: i64, storefieldcount: i64, insertcount: i64, insertfieldcount: i64, storewritecount: i64, guardcount: i64, forcount: i64, forblockcount: i64, storeoverflow: i64, storefieldoverflow: i64, insertoverflow: i64, insertfieldoverflow: i64, storewriteoverflow: i64, guardoverflow: i64, foroverflow: i64, storeitems: [16]i64, storenamestarts: [16]i64, storenameends: [16]i64, storecapstarts: [16]i64, storecapends: [16]i64, storefieldstores: [64]i64, storefieldordinals: [64]i64, storefieldstarts: [64]i64, storefieldends: [64]i64, insertitems: [16]i64, insertnamestarts: [16]i64, insertnameends: [16]i64, insertfieldinserts: [64]i64, insertfieldordinals: [64]i64, insertfieldstarts: [64]i64, insertfieldends: [64]i64, insertfieldexprs: [64]i64, storewriteitems: [64]i64, storewriteblocks: [64]i64, storewriteordinals: [64]i64, storewritepathstarts: [64]i64, storewritepathends: [64]i64, storewritequalifieds: [64]i64, storewriteindexexprs: [64]i64, storewriterhsexprs: [64]i64, guardlinestarts: [32]i64, guardlineends: [32]i64, guardcmpopers: [32]i64, guardlefts: [32]i64, guardrights: [32]i64, foritems: [16]i64, forlinestarts: [16]i64, forlineends: [16]i64, forloexprs: [16]i64, forhiexprs: [16]i64, exprcount: i64, exproverflow: i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64 }

ctl-second-pass = capture {
    pos: 0[i64], curitem: -1[i64], nextitem: 0[i64], storekind: 0[i64], storerow: -1[i64], insertrow: -1[i64], storeseq: 0[i64], insertseq: 0[i64], storewriteseq: 0[i64], swblockid: -1[i64],
    exprcount: seedexprcount, exproverflow: seedexproverflow,
    storecount: 0[i64],
    storefieldcount: 0[i64],
    insertcount: 0[i64],
    insertfieldcount: 0[i64],
    storewritecount: 0[i64],
    guardcount: 0[i64],
    forcount: 0[i64],
    forblockcount: 0[i64],
    storeoverflow: 0[i64],
    storefieldoverflow: 0[i64],
    insertoverflow: 0[i64],
    insertfieldoverflow: 0[i64],
    storewriteoverflow: 0[i64],
    guardoverflow: 0[i64],
    foroverflow: 0[i64],
    storeitems: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    storenamestarts: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    storenameends: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    storecapstarts: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    storecapends: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    storefieldstores: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    storefieldordinals: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    storefieldstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    storefieldends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    insertitems: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    insertnamestarts: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    insertnameends: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    insertfieldinserts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    insertfieldordinals: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    insertfieldstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    insertfieldends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    insertfieldexprs: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    storewriteitems: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    storewriteblocks: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    storewriteordinals: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    storewritepathstarts: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    storewritepathends: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    storewritequalifieds: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    storewriteindexexprs: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    storewriterhsexprs: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    guardlinestarts: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    guardlineends: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    guardcmpopers: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    guardlefts: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    guardrights: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    foritems: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    forlinestarts: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    forlineends: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    forloexprs: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    forhiexprs: [16]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    expropers: seedexpropers, exprlefts: seedexprlefts, exprrights: seedexprrights, exprleafkinds: seedexprleafkinds, exprleafstarts: seedexprleafstarts, exprleafends: seedexprleafends
}
! as a |> std/string:split(s: source, sep: "\n")
    ! piece line |> capline-kind(line): lk
        |> armblock-open-kind(line): abk
        |> armblock-insert-shape(line): abi
        |> guard-shape(line): gs
        |> closechain-shape(line): ccs
        |> armbody-for-shape(line): abf
        |> closechain-storekind(ccs.blockkind): ccstorekind
        |> cap16(n: a.nextitem): itemcap
        |> item-hit(a.pos, next: a.nextitem, count: itemcount, start: itemstarts[@as(usize, @intCast(itemcap))]): itemhit
        |> owner-for-hit(itemhit, a.nextitem, a.curitem): owneritem
        |> storepath-shape(text: lk.pathtext): sps
        |> kind-is(lk.kind, want: 7): isstorehead
        |> kind-is(lk.kind, want: 8): isinserthead
        |> kind-is(lk.kind, want: 5): isplainforline
        |> pass64(n: isplainforline + abf.isfor): isforline
        |> kind-is(lk.kind, want: 6): isforblock
        |> kind-is(lk.kind, want: 9): isstoredhead
        |> field-in-block(lk.kind, blockkind: a.storekind, wantblock: 3): storefieldpresent
        |> field-in-block(lk.kind, blockkind: a.storekind, wantblock: 4): insertfieldpresent
        |> field-in-block(lk.kind, blockkind: a.storekind, wantblock: 5): storewritepresent
        |> fit-under(count: a.storecount, cap: 16): storefit
        |> fit-under(count: a.storefieldcount, cap: 64): storefieldfit
        |> fit-under(count: a.insertcount, cap: 16): insertfit
        |> fit-under(count: a.insertfieldcount, cap: 64): insertfieldfit
        |> fit-under(count: a.storewritecount, cap: 64): storewritefit
        |> fit-under(count: a.guardcount, cap: 32): guardfit
        |> fit-under(count: a.forcount, cap: 16): forfit
        |> cap16(n: a.storecount): storeslot
        |> cap64(n: a.storefieldcount): storefieldslot
        |> cap16(n: a.insertcount): insertslot
        |> cap64(n: a.insertfieldcount): insertfieldslot
        |> cap64(n: a.storewritecount): storewriteslot
        |> cap32(n: a.guardcount): guardslot
        |> cap16(n: a.forcount): forslot
        |> expr-project(source, text: if(insertfieldpresent == 1 or storewritepresent == 1) lk.exprtext else "", base: a.pos + lk.exprstart, count: a.exprcount, overflow: a.exproverflow, opers: a.expropers, lefts: a.exprlefts, rights: a.exprrights, leafkinds: a.exprleafkinds, leafstarts: a.exprleafstarts, leafends: a.exprleafends): rhsxp
        |> expr-project(source, text: if(storewritepresent == 1 and sps.indexedqualified == 1) sps.indextext else "", base: a.pos + lk.pathstart + sps.indexstart, rhsxp.count, rhsxp.overflow, rhsxp.opers, rhsxp.lefts, rhsxp.rights, rhsxp.leafkinds, rhsxp.leafstarts, rhsxp.leafends): xxp
        |> expr-project(source, text: if(isforline == 1) (if(abf.isfor == 1) abf.lotext else lk.exprtext) else "", base: a.pos + (if(abf.isfor == 1) abf.lostart else lk.exprstart), xxp.count, xxp.overflow, xxp.opers, xxp.lefts, xxp.rights, xxp.leafkinds, xxp.leafstarts, xxp.leafends): loxp
        |> expr-project(source, text: if(isforline == 1) (if(abf.isfor == 1) abf.hitext else lk.expr2text) else "", base: a.pos + (if(abf.isfor == 1) abf.histart else lk.expr2start), loxp.count, loxp.overflow, loxp.opers, loxp.lefts, loxp.rights, loxp.leafkinds, loxp.leafstarts, loxp.leafends): hixp
        |> expr-project(source, text: if(gs.isguard == 1) gs.lotext else "", base: a.pos + gs.lostart, hixp.count, hixp.overflow, hixp.opers, hixp.lefts, hixp.rights, hixp.leafkinds, hixp.leafstarts, hixp.leafends): gloxp
        |> expr-project(source, text: if(gs.isguard == 1) gs.hitext else "", base: a.pos + gs.histart, gloxp.count, gloxp.overflow, gloxp.opers, gloxp.lefts, gloxp.rights, gloxp.leafkinds, gloxp.leafstarts, gloxp.leafends): ghixp
        |> captured {
            pos: a.pos + @as(i64, @intCast(line.len)) + 1,
            curitem: owneritem,
            nextitem: a.nextitem + itemhit,
            storekind: if(lk.kind == 7) 3 else if(lk.kind == 8 or abi.isinsert == 1 or ccs.blockkind == 8) 4 else if(lk.kind == 9 or abk == 5 or ccs.blockkind == 5) 5 else if(lk.kind == 3 or lk.kind == 10) ccstorekind else a.storekind,
            storerow: if(lk.kind == 7) a.storecount else if(lk.kind == 8 or lk.kind == 9 or lk.kind == 3) -1 else a.storerow,
            insertrow: if(lk.kind == 8 or abi.isinsert == 1 or ccs.blockkind == 8) a.insertcount else if(lk.kind == 9 or lk.kind == 3 or lk.kind == 10) -1 else a.insertrow,
            storeseq: if(lk.kind == 7) 0 else a.storeseq + storefieldpresent,
            insertseq: if(lk.kind == 8 or abi.isinsert == 1 or ccs.blockkind == 8) 0 else a.insertseq + insertfieldpresent,
            storewriteseq: if(lk.kind == 9 or abk == 5 or ccs.blockkind == 5) 0 else a.storewriteseq + storewritepresent,
            swblockid: a.swblockid + isstoredhead + @as(i64, @intFromBool(abk == 5 or ccs.blockkind == 5)),
            storecount: a.storecount + isstorehead,
            storeoverflow: a.storeoverflow + isstorehead * (1 - storefit),
            storefieldcount: a.storefieldcount + storefieldpresent,
            storefieldoverflow: a.storefieldoverflow + storefieldpresent * (1 - storefieldfit),
            insertcount: a.insertcount + isinserthead + abi.isinsert + @as(i64, @intFromBool(ccs.blockkind == 8)),
            insertoverflow: a.insertoverflow + (isinserthead + abi.isinsert + @as(i64, @intFromBool(ccs.blockkind == 8))) * (1 - insertfit),
            insertfieldcount: a.insertfieldcount + insertfieldpresent,
            insertfieldoverflow: a.insertfieldoverflow + insertfieldpresent * (1 - insertfieldfit),
            storewritecount: a.storewritecount + storewritepresent,
            storewriteoverflow: a.storewriteoverflow + storewritepresent * (1 - storewritefit),
            guardcount: a.guardcount + gs.isguard,
            guardoverflow: a.guardoverflow + gs.isguard * (1 - guardfit),
            forcount: a.forcount + isforline,
            foroverflow: a.foroverflow + isforline * (1 - forfit),
            forblockcount: a.forblockcount + isforblock,
            exprcount: ghixp.count,
            exproverflow: ghixp.overflow,
            expropers: ghixp.opers,
            exprlefts: ghixp.lefts,
            exprrights: ghixp.rights,
            exprleafkinds: ghixp.leafkinds,
            exprleafstarts: ghixp.leafstarts,
            exprleafends: ghixp.leafends,
            storeitems[@as(usize, @intCast(storeslot))]: a.storeitems[@as(usize, @intCast(storeslot))] * (1 - isstorehead * storefit) + (owneritem) * isstorehead * storefit,
            storenamestarts[@as(usize, @intCast(storeslot))]: a.storenamestarts[@as(usize, @intCast(storeslot))] * (1 - isstorehead * storefit) + (a.pos + lk.namestart) * isstorehead * storefit,
            storenameends[@as(usize, @intCast(storeslot))]: a.storenameends[@as(usize, @intCast(storeslot))] * (1 - isstorehead * storefit) + (a.pos + lk.nameend) * isstorehead * storefit,
            storecapstarts[@as(usize, @intCast(storeslot))]: a.storecapstarts[@as(usize, @intCast(storeslot))] * (1 - isstorehead * storefit) + (a.pos + lk.exprstart) * isstorehead * storefit,
            storecapends[@as(usize, @intCast(storeslot))]: a.storecapends[@as(usize, @intCast(storeslot))] * (1 - isstorehead * storefit) + (a.pos + lk.exprend) * isstorehead * storefit,
            storefieldstores[@as(usize, @intCast(storefieldslot))]: a.storefieldstores[@as(usize, @intCast(storefieldslot))] * (1 - storefieldpresent * storefieldfit) + (a.storerow) * storefieldpresent * storefieldfit,
            storefieldordinals[@as(usize, @intCast(storefieldslot))]: a.storefieldordinals[@as(usize, @intCast(storefieldslot))] * (1 - storefieldpresent * storefieldfit) + (a.storeseq) * storefieldpresent * storefieldfit,
            storefieldstarts[@as(usize, @intCast(storefieldslot))]: a.storefieldstarts[@as(usize, @intCast(storefieldslot))] * (1 - storefieldpresent * storefieldfit) + (a.pos + lk.pathstart) * storefieldpresent * storefieldfit,
            storefieldends[@as(usize, @intCast(storefieldslot))]: a.storefieldends[@as(usize, @intCast(storefieldslot))] * (1 - storefieldpresent * storefieldfit) + (a.pos + lk.pathend) * storefieldpresent * storefieldfit,
            insertitems[@as(usize, @intCast(insertslot))]: a.insertitems[@as(usize, @intCast(insertslot))] * (1 - (isinserthead + abi.isinsert + @as(i64, @intFromBool(ccs.blockkind == 8))) * insertfit) + (owneritem) * (isinserthead + abi.isinsert + @as(i64, @intFromBool(ccs.blockkind == 8))) * insertfit,
            insertnamestarts[@as(usize, @intCast(insertslot))]: a.insertnamestarts[@as(usize, @intCast(insertslot))] * (1 - (isinserthead + abi.isinsert + @as(i64, @intFromBool(ccs.blockkind == 8))) * insertfit) + (a.pos + (if(isinserthead == 1) lk.namestart else if(abi.isinsert == 1) abi.namestart else ccs.namestart)) * (isinserthead + abi.isinsert + @as(i64, @intFromBool(ccs.blockkind == 8))) * insertfit,
            insertnameends[@as(usize, @intCast(insertslot))]: a.insertnameends[@as(usize, @intCast(insertslot))] * (1 - (isinserthead + abi.isinsert + @as(i64, @intFromBool(ccs.blockkind == 8))) * insertfit) + (a.pos + (if(isinserthead == 1) lk.nameend else if(abi.isinsert == 1) abi.nameend else ccs.nameend)) * (isinserthead + abi.isinsert + @as(i64, @intFromBool(ccs.blockkind == 8))) * insertfit,
            insertfieldinserts[@as(usize, @intCast(insertfieldslot))]: a.insertfieldinserts[@as(usize, @intCast(insertfieldslot))] * (1 - insertfieldpresent * insertfieldfit) + (a.insertrow) * insertfieldpresent * insertfieldfit,
            insertfieldordinals[@as(usize, @intCast(insertfieldslot))]: a.insertfieldordinals[@as(usize, @intCast(insertfieldslot))] * (1 - insertfieldpresent * insertfieldfit) + (a.insertseq) * insertfieldpresent * insertfieldfit,
            insertfieldstarts[@as(usize, @intCast(insertfieldslot))]: a.insertfieldstarts[@as(usize, @intCast(insertfieldslot))] * (1 - insertfieldpresent * insertfieldfit) + (a.pos + lk.pathstart) * insertfieldpresent * insertfieldfit,
            insertfieldends[@as(usize, @intCast(insertfieldslot))]: a.insertfieldends[@as(usize, @intCast(insertfieldslot))] * (1 - insertfieldpresent * insertfieldfit) + (a.pos + lk.pathend) * insertfieldpresent * insertfieldfit,
            insertfieldexprs[@as(usize, @intCast(insertfieldslot))]: a.insertfieldexprs[@as(usize, @intCast(insertfieldslot))] * (1 - insertfieldpresent * insertfieldfit) + (rhsxp.root) * insertfieldpresent * insertfieldfit,
            storewriteitems[@as(usize, @intCast(storewriteslot))]: a.storewriteitems[@as(usize, @intCast(storewriteslot))] * (1 - storewritepresent * storewritefit) + (owneritem) * storewritepresent * storewritefit,
            storewriteblocks[@as(usize, @intCast(storewriteslot))]: a.storewriteblocks[@as(usize, @intCast(storewriteslot))] * (1 - storewritepresent * storewritefit) + (a.swblockid) * storewritepresent * storewritefit,
            storewriteordinals[@as(usize, @intCast(storewriteslot))]: a.storewriteordinals[@as(usize, @intCast(storewriteslot))] * (1 - storewritepresent * storewritefit) + (a.storewriteseq) * storewritepresent * storewritefit,
            storewritepathstarts[@as(usize, @intCast(storewriteslot))]: a.storewritepathstarts[@as(usize, @intCast(storewriteslot))] * (1 - storewritepresent * storewritefit) + (a.pos + lk.pathstart) * storewritepresent * storewritefit,
            storewritepathends[@as(usize, @intCast(storewriteslot))]: a.storewritepathends[@as(usize, @intCast(storewriteslot))] * (1 - storewritepresent * storewritefit) + (a.pos + lk.pathend) * storewritepresent * storewritefit,
            storewritequalifieds[@as(usize, @intCast(storewriteslot))]: a.storewritequalifieds[@as(usize, @intCast(storewriteslot))] * (1 - storewritepresent * storewritefit) + (sps.indexedqualified) * storewritepresent * storewritefit,
            storewriteindexexprs[@as(usize, @intCast(storewriteslot))]: a.storewriteindexexprs[@as(usize, @intCast(storewriteslot))] * (1 - storewritepresent * storewritefit) + (xxp.root) * storewritepresent * storewritefit,
            storewriterhsexprs[@as(usize, @intCast(storewriteslot))]: a.storewriterhsexprs[@as(usize, @intCast(storewriteslot))] * (1 - storewritepresent * storewritefit) + (rhsxp.root) * storewritepresent * storewritefit,
            guardlinestarts[@as(usize, @intCast(guardslot))]: a.guardlinestarts[@as(usize, @intCast(guardslot))] * (1 - gs.isguard * guardfit) + (a.pos) * gs.isguard * guardfit,
            guardlineends[@as(usize, @intCast(guardslot))]: a.guardlineends[@as(usize, @intCast(guardslot))] * (1 - gs.isguard * guardfit) + (a.pos + @as(i64, @intCast(line.len))) * gs.isguard * guardfit,
            guardcmpopers[@as(usize, @intCast(guardslot))]: a.guardcmpopers[@as(usize, @intCast(guardslot))] * (1 - gs.isguard * guardfit) + (gs.cmpop) * gs.isguard * guardfit,
            guardlefts[@as(usize, @intCast(guardslot))]: a.guardlefts[@as(usize, @intCast(guardslot))] * (1 - gs.isguard * guardfit) + (gloxp.root) * gs.isguard * guardfit,
            guardrights[@as(usize, @intCast(guardslot))]: a.guardrights[@as(usize, @intCast(guardslot))] * (1 - gs.isguard * guardfit) + (ghixp.root) * gs.isguard * guardfit,
            foritems[@as(usize, @intCast(forslot))]: a.foritems[@as(usize, @intCast(forslot))] * (1 - isforline * forfit) + (owneritem) * isforline * forfit,
            forlinestarts[@as(usize, @intCast(forslot))]: a.forlinestarts[@as(usize, @intCast(forslot))] * (1 - isforline * forfit) + (a.pos) * isforline * forfit,
            forlineends[@as(usize, @intCast(forslot))]: a.forlineends[@as(usize, @intCast(forslot))] * (1 - isforline * forfit) + (a.pos + @as(i64, @intCast(line.len))) * isforline * forfit,
            forloexprs[@as(usize, @intCast(forslot))]: a.forloexprs[@as(usize, @intCast(forslot))] * (1 - isforline * forfit) + (loxp.root) * isforline * forfit,
            forhiexprs[@as(usize, @intCast(forslot))]: a.forhiexprs[@as(usize, @intCast(forslot))] * (1 - isforline * forfit) + (hixp.root) * isforline * forfit
        }
| captured r -> { r.storecount, r.storefieldcount, r.insertcount, r.insertfieldcount, r.storewritecount, r.guardcount, r.forcount, r.forblockcount, r.storeoverflow, r.storefieldoverflow, r.insertoverflow, r.insertfieldoverflow, r.storewriteoverflow, r.guardoverflow, r.foroverflow, r.storeitems, r.storenamestarts, r.storenameends, r.storecapstarts, r.storecapends, r.storefieldstores, r.storefieldordinals, r.storefieldstarts, r.storefieldends, r.insertitems, r.insertnamestarts, r.insertnameends, r.insertfieldinserts, r.insertfieldordinals, r.insertfieldstarts, r.insertfieldends, r.insertfieldexprs, r.storewriteitems, r.storewriteblocks, r.storewriteordinals, r.storewritepathstarts, r.storewritepathends, r.storewritequalifieds, r.storewriteindexexprs, r.storewriterhsexprs, r.guardlinestarts, r.guardlineends, r.guardcmpopers, r.guardlefts, r.guardrights, r.foritems, r.forlinestarts, r.forlineends, r.forloexprs, r.forhiexprs, r.exprcount, r.exproverflow, r.expropers, r.exprlefts, r.exprrights, r.exprleafkinds, r.exprleafstarts, r.exprleafends }

pub tor parse { source: string, mode: i64 } -> { itemcount: i64, itemstarts: [16]i64, itemends: [16]i64, itempartials: [16]i64, itemmalformed: [16]i64, itemunboundchain: [16]i64, verdict: i64, openlayout: i64, itemoverflow: i64, invocationcount: i64, invocationitems: [64]i64, invocationsteps: [64]i64, invocationarms: [64]i64, callstarts: [64]i64, callends: [64]i64, verbstarts: [64]i64, verbends: [64]i64, argstarts: [64]i64, argends: [64]i64, bindstarts: [64]i64, bindends: [64]i64, chainstates: [64]i64, invocationoverflow: i64, argumentcount: i64, argumentinvocations: [64]i64, argumentordinals: [64]i64, argumentlabelstarts: [64]i64, argumentlabelends: [64]i64, argumentseparatorstarts: [64]i64, argumentseparatorends: [64]i64, argumentvaluekinds: [64]i64, argumentvaluestarts: [64]i64, argumentvalueends: [64]i64, argumentreferencestarts: [64]i64, argumentreferenceends: [64]i64, argumentcommastarts: [64]i64, argumentcommaends: [64]i64, argumentdotstarts: [64]i64, argumentdotends: [64]i64, argumentfieldstarts: [64]i64, argumentfieldends: [64]i64, argumentfieldcounts: [64]i64, argumentfieldsegmentcount: i64, argumentfieldsegmentarguments: [64]i64, argumentfieldsegmentordinals: [64]i64, argumentfieldsegmentstarts: [64]i64, argumentfieldsegmentends: [64]i64, argumentfieldsegmentoverflow: i64, argumentoverflow: i64, armcount: i64, armitems: [32]i64, armkinds: [32]i64, armstarts: [32]i64, armends: [32]i64, kindstarts: [32]i64, kindends: [32]i64, namestarts: [32]i64, nameends: [32]i64, payloadstarts: [32]i64, payloadends: [32]i64, bodystarts: [32]i64, bodyends: [32]i64, armoverflow: i64, capcount: i64, capitems: [32]i64, capnamestarts: [32]i64, capnameends: [32]i64, capoverflow: i64, seedcount: i64, seedcaptures: [128]i64, seedordinals: [128]i64, seedfieldstarts: [128]i64, seedfieldends: [128]i64, seedexprs: [128]i64, seedoverflow: i64, writecount: i64, writeitems: [64]i64, writeblocks: [64]i64, writeordinals: [64]i64, writepathstarts: [64]i64, writepathends: [64]i64, writequalifieds: [64]i64, writerhsexprs: [64]i64, writeoverflow: i64, exprcount: i64, expropers: [512]i64, exprlefts: [512]i64, exprrights: [512]i64, exprleafkinds: [512]i64, exprleafstarts: [512]i64, exprleafends: [512]i64, exproverflow: i64 }

parse = aburo/itemizer:itemize(source, mode): items
    |> zero-tables(): z
    |> capture { pos: 0[i64], linestart: 0[i64], i: 0[i64], curitem: -1[i64], nextitem: 0[i64], owneritem: -1[i64], nextarm: 0[i64], armhit: 0[i64], armindex: -1[i64], isarm: 0[i64], scanok: 0[i64], step: 0[i64], tokstart: -1[i64], tokactive: 0[i64], incall: 0[i64], callstart: 0[i64], verbstart: 0[i64], verbend: 0[i64], openpos: 0[i64], prevbound: 0[i64], invocationcount: 0[i64], invocationoverflow: 0[i64], argumentcount: 0[i64], argumentoverflow: 0[i64], argumentfieldsegmentcount: 0[i64], argumentfieldsegmentoverflow: 0[i64], z.itemunboundchain, z.invocationitems, z.invocationsteps, z.invocationarms, z.callstarts, z.callends, z.verbstarts, z.verbends, z.argstarts, z.argends, z.bindstarts, z.bindends, z.chainstates, z.argumentinvocations, z.argumentordinals, z.argumentlabelstarts, z.argumentlabelends, z.argumentseparatorstarts, z.argumentseparatorends, z.argumentvaluekinds, z.argumentvaluestarts, z.argumentvalueends, z.argumentreferencestarts, z.argumentreferenceends, z.argumentcommastarts, z.argumentcommaends, z.argumentdotstarts, z.argumentdotends, z.argumentfieldstarts, z.argumentfieldends, z.argumentfieldcounts, z.argumentfieldsegmentarguments, z.argumentfieldsegmentordinals, z.argumentfieldsegmentstarts, z.argumentfieldsegmentends, z.armkinds, z.kindstarts, z.kindends, z.namestarts, z.nameends, z.payloadstarts, z.payloadends, z.bodystarts, z.bodyends }
    ! as a |> std/string:split(s: source, sep: "\n")
        ! piece line |> aburo/itemizer:classify-line(line): cls
            |> aburo/itemizer:shape-code(s: line): shape
            |> scan-arm(line): arm
            |> arm-kind(line): armkind
            |> arm-line(line): isarmline
            |> nested-invocation(line): nestedline
            |> capline-kind(line): lk0
            |> armblock-open-kind(line): abkopen
            |> armbody-for-shape(line): abfopen
            |> scan-ok(shape, cls, nested: nestedline, capkind: lk0.kind): scanokline0
            |> pass64(n: scanokline0 * (1 - abfopen.isfor)): scanokline
            |> cap16(n: a.nextitem): itemcap
            |> cap32(n: a.nextarm): armcap
            |> item-hit(a.pos, next: a.nextitem, items.count, start:  items.starts[@as(usize, @intCast(itemcap))]): itemhit
            |> item-hit(a.pos, next: a.nextarm, count: items.armcount, start:  items.armstarts[@as(usize, @intCast(armcap))]): armhit
            |> arm-write-fit(armhit, next: a.nextarm): armwrite
            |> captured {
                linestart: a.pos,
                pos: a.pos + @as(i64, @intCast(line.len)) + 1,
                i: 0,
                curitem: if(itemhit == 1) a.nextitem else a.curitem,
                nextitem: a.nextitem + itemhit,
                owneritem: if(armhit == 1) items.armitems[@as(usize, @intCast(armcap))] else if(itemhit == 1) a.nextitem else a.curitem,
                nextarm: a.nextarm + armhit,
                armhit,
                armindex: if(armhit == 1) a.nextarm else a.armindex,
                isarm: isarmline,
                scanok: if(abkopen == 0) scanokline else 0,
                step: 0,
                tokstart: -1,
                tokactive: 0,
                incall: 0,
                callstart: 0,
                verbstart: 0,
                verbend: 0,
                openpos: 0,
                prevbound: 0,
                armkinds[@as(usize, @intCast(armcap))]: a.armkinds[@as(usize, @intCast(armcap))] * (1 - armwrite) + armkind * armwrite,
                kindstarts[@as(usize, @intCast(armcap))]: a.kindstarts[@as(usize, @intCast(armcap))] * (1 - armwrite) + (a.pos + arm.kindstart) * armwrite,
                kindends[@as(usize, @intCast(armcap))]: a.kindends[@as(usize, @intCast(armcap))] * (1 - armwrite) + (a.pos + arm.kindend) * armwrite,
                namestarts[@as(usize, @intCast(armcap))]: a.namestarts[@as(usize, @intCast(armcap))] * (1 - armwrite) + (a.pos + arm.namestart) * armwrite,
                nameends[@as(usize, @intCast(armcap))]: a.nameends[@as(usize, @intCast(armcap))] * (1 - armwrite) + (a.pos + arm.nameend) * armwrite,
                payloadstarts[@as(usize, @intCast(armcap))]: a.payloadstarts[@as(usize, @intCast(armcap))] * (1 - armwrite) + (if(arm.payloadstart == -1) -1 else a.pos + arm.payloadstart) * armwrite,
                payloadends[@as(usize, @intCast(armcap))]: a.payloadends[@as(usize, @intCast(armcap))] * (1 - armwrite) + (if(arm.payloadend == -1) -1 else a.pos + arm.payloadend) * armwrite,
                bodystarts[@as(usize, @intCast(armcap))]: a.bodystarts[@as(usize, @intCast(armcap))] * (1 - armwrite) + (a.pos + arm.bodystart) * armwrite,
                bodyends[@as(usize, @intCast(armcap))]: a.bodyends[@as(usize, @intCast(armcap))] * (1 - armwrite) + (a.pos + @as(i64, @intCast(line.len))) * armwrite
            }
            |> for(line)
                ! each ch |> token-char(ch: @as(i64, ch)): istok
                    |> open-call(ch: @as(i64, ch), a.tokactive, a.incall, a.scanok): openev
                    |> close-call(ch: @as(i64, ch), a.incall, a.scanok): closeev
                    |> close-fit(closeev, count: a.invocationcount): closefit
                    |> close-overflow(closeev, count: a.invocationcount): closeover
                    |> cap64(n: a.invocationcount): row
                    |> overflow-owner-unknown(itemoverflow: items.overflow, a.linestart, end15: items.ends[15], a.isarm, a.armhit): unknownowner
                    |> owner-for(a.owneritem, unknown: unknownowner): ownerrow
                    |> cap16(n: ownerrow): ownercap
                    |> item-flag-fit(owneritem: ownerrow, closefit): itemflagfit
                    |> scan-binding-after(line, start: a.i + 1): rowbind
                    |> chain-state(a.step, producerbound: a.prevbound): chainstate
                    |> project-typed-arguments(line, a.linestart, invocationrow: a.invocationcount, openpos: (a.openpos), closepos: a.i, enabled: closeev, count: a.argumentcount, overflow: a.argumentoverflow, segmentcount: a.argumentfieldsegmentcount, segmentoverflow: a.argumentfieldsegmentoverflow, invocations: a.argumentinvocations, ordinals: a.argumentordinals, labelstarts: a.argumentlabelstarts, labelends: a.argumentlabelends, separatorstarts: a.argumentseparatorstarts, separatorends: a.argumentseparatorends, valuekinds: a.argumentvaluekinds, valuestarts: a.argumentvaluestarts, valueends: a.argumentvalueends, referencestarts: a.argumentreferencestarts, referenceends: a.argumentreferenceends, commastarts: a.argumentcommastarts, commaends: a.argumentcommaends, dotstarts: a.argumentdotstarts, dotends: a.argumentdotends, fieldstarts: a.argumentfieldstarts, fieldends: a.argumentfieldends, fieldcounts: a.argumentfieldcounts, segmentarguments: a.argumentfieldsegmentarguments, segmentordinals: a.argumentfieldsegmentordinals, segmentstarts: a.argumentfieldsegmentstarts, segmentends: a.argumentfieldsegmentends): argsproj
                    |> captured {
                        i: a.i + 1,
                        tokstart: if(istok == 1 and a.tokactive == 0) a.i else a.tokstart,
                        tokactive: istok,
                        incall: if(openev == 1) 1 else if(closeev == 1) 0 else a.incall,
                        callstart: if(openev == 1) a.tokstart else a.callstart,
                        verbstart: if(openev == 1) a.tokstart else a.verbstart,
                        verbend: if(openev == 1) a.i else a.verbend,
                        openpos: if(openev == 1) a.i else a.openpos,
                        prevbound: a.prevbound * (1 - closeev) + (1 - @as(i64, @intFromBool(rowbind.start == -1))) * closeev,
                        step: a.step + closeev,
                        invocationcount: a.invocationcount + closeev,
                        invocationoverflow: a.invocationoverflow + closeover,
                        argumentcount: argsproj.count,
                        argumentoverflow: argsproj.overflow,
                        argumentfieldsegmentcount: argsproj.segmentcount,
                        argumentfieldsegmentoverflow: argsproj.segmentoverflow,
                        argumentfieldsegmentarguments: argsproj.segmentarguments,
                        argumentfieldsegmentordinals: argsproj.segmentordinals,
                        argumentfieldsegmentstarts: argsproj.segmentstarts,
                        argumentfieldsegmentends: argsproj.segmentends,
                        argumentinvocations: argsproj.invocations,
                        argumentordinals: argsproj.ordinals,
                        argumentlabelstarts: argsproj.labelstarts,
                        argumentlabelends: argsproj.labelends,
                        argumentseparatorstarts: argsproj.separatorstarts,
                        argumentseparatorends: argsproj.separatorends,
                        argumentvaluekinds: argsproj.valuekinds,
                        argumentvaluestarts: argsproj.valuestarts,
                        argumentvalueends: argsproj.valueends,
                        argumentreferencestarts: argsproj.referencestarts,
                        argumentreferenceends: argsproj.referenceends,
                        argumentcommastarts: argsproj.commastarts,
                        argumentcommaends: argsproj.commaends,
                        argumentdotstarts: argsproj.dotstarts,
                        argumentdotends: argsproj.dotends,
                        argumentfieldstarts: argsproj.fieldstarts,
                        argumentfieldends: argsproj.fieldends,
                        argumentfieldcounts: argsproj.fieldcounts,
                        itemunboundchain[@as(usize, @intCast(ownercap))]: @max(a.itemunboundchain[@as(usize, @intCast(ownercap))], chainstate * itemflagfit),
                    invocationitems[@as(usize, @intCast(row))]: a.invocationitems[@as(usize, @intCast(row))] * (1 - closefit) + (ownerrow) * closefit,
                    invocationsteps[@as(usize, @intCast(row))]: a.invocationsteps[@as(usize, @intCast(row))] * (1 - closefit) + (a.step) * closefit,
                    invocationarms[@as(usize, @intCast(row))]: a.invocationarms[@as(usize, @intCast(row))] * (1 - closefit) + (if(a.isarm == 1) a.armindex else -1) * closefit,
                    callstarts[@as(usize, @intCast(row))]: a.callstarts[@as(usize, @intCast(row))] * (1 - closefit) + (a.linestart + a.callstart) * closefit,
                    callends[@as(usize, @intCast(row))]: a.callends[@as(usize, @intCast(row))] * (1 - closefit) + (a.linestart + a.i + 1) * closefit,
                    verbstarts[@as(usize, @intCast(row))]: a.verbstarts[@as(usize, @intCast(row))] * (1 - closefit) + (a.linestart + a.verbstart) * closefit,
                    verbends[@as(usize, @intCast(row))]: a.verbends[@as(usize, @intCast(row))] * (1 - closefit) + (a.linestart + a.verbend) * closefit,
                    argstarts[@as(usize, @intCast(row))]: a.argstarts[@as(usize, @intCast(row))] * (1 - closefit) + (if(a.openpos + 1 < a.i) a.linestart + a.openpos + 1 else -1) * closefit,
                    argends[@as(usize, @intCast(row))]: a.argends[@as(usize, @intCast(row))] * (1 - closefit) + (if(a.openpos + 1 < a.i) a.linestart + a.i else -1) * closefit,
                    bindstarts[@as(usize, @intCast(row))]: a.bindstarts[@as(usize, @intCast(row))] * (1 - closefit) + (if(rowbind.start == -1) -1 else a.linestart + rowbind.start) * closefit,
                    bindends[@as(usize, @intCast(row))]: a.bindends[@as(usize, @intCast(row))] * (1 - closefit) + (if(rowbind.end == -1) -1 else a.linestart + rowbind.end) * closefit,
                    chainstates[@as(usize, @intCast(row))]: a.chainstates[@as(usize, @intCast(row))] * (1 - closefit) + (chainstate) * closefit,
                    }
    | captured r |> cap-second-pass(source, itemcount: items.count, itemstarts: items.starts): cp -> { itemcount: items.count, itemstarts: items.starts, itemends: items.ends, itempartials: items.partials, itemmalformed: items.refusals, r.itemunboundchain, items.verdict, openlayout: items.open_layout, itemoverflow: items.overflow, r.invocationcount, r.invocationitems, r.invocationsteps, r.invocationarms, r.callstarts, r.callends, r.verbstarts, r.verbends, r.argstarts, r.argends, r.bindstarts, r.bindends, r.chainstates, r.invocationoverflow, r.argumentcount, r.argumentinvocations, r.argumentordinals, r.argumentlabelstarts, r.argumentlabelends, r.argumentseparatorstarts, r.argumentseparatorends, r.argumentvaluekinds, r.argumentvaluestarts, r.argumentvalueends, r.argumentreferencestarts, r.argumentreferenceends, r.argumentcommastarts, r.argumentcommaends, r.argumentdotstarts, r.argumentdotends, r.argumentfieldstarts, r.argumentfieldends, r.argumentfieldcounts, r.argumentfieldsegmentcount, r.argumentfieldsegmentarguments, r.argumentfieldsegmentordinals, r.argumentfieldsegmentstarts, r.argumentfieldsegmentends, r.argumentfieldsegmentoverflow, r.argumentoverflow, items.armcount, items.armitems, r.armkinds, items.armstarts, items.armends, r.kindstarts, r.kindends, r.namestarts, r.nameends, r.payloadstarts, r.payloadends, r.bodystarts, r.bodyends, items.armoverflow, cp.capcount, cp.capitems, cp.capnamestarts, cp.capnameends, cp.capoverflow, cp.seedcount, cp.seedcaptures, cp.seedordinals, cp.seedfieldstarts, cp.seedfieldends, cp.seedexprs, cp.seedoverflow, cp.writecount, cp.writeitems, cp.writeblocks, cp.writeordinals, cp.writepathstarts, cp.writepathends, cp.writequalifieds, cp.writerhsexprs, cp.writeoverflow, cp.exprcount, cp.expropers, cp.exprlefts, cp.exprrights, cp.exprleafkinds, cp.exprleafstarts, cp.exprleafends, cp.exproverflow }
