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

// 1 when a line begins an item according to the itemizer's source-global
// starts table, else 0. The itemizer remains the sole owner of that decision.
tor item-hit { pos: i64, next: i64, count: i64, start: i64 } -> i64
item-hit = switch()
| [next < count and pos == start] -> 1
| default -> 0

tor arm-line { line: string } -> i64
arm-line = switch()
| [line.len == 0] -> 0
| [line[0] == '|' or line[0] == '!'] -> 1
| default -> 0

tor arm-kind { line: string } -> i64
arm-kind = switch()
| [line.len == 0] -> -1
| [line[0] == '!'] -> 1
| [line[0] == '|'] -> 0
| default -> -1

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
tor scan-ok { shape: i64, cls: i64, nested: i64 } -> i64
scan-ok = switch()
| [nested == 1] -> 0
| [shape == 0] -> 1
| [@divTrunc(cls, 10) == 1] -> 1
| default -> 0

tor arm-write-fit { armhit: i64, scanok: i64, next: i64 } -> i64
arm-write-fit = switch()
| [armhit == 1 and scanok == 1 and next < 32] -> 1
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

tor scan-arm { line: string } -> { kindstart: i64, kindend: i64, namestart: i64, nameend: i64, payloadstart: i64, payloadend: i64, bodystart: i64 }
scan-arm = switch()
| [line.len == 0 or (line[0] != '|' and line[0] != '!')] -> { kindstart: -1, kindend: -1, namestart: -1, nameend: -1, payloadstart: -1, payloadend: -1, bodystart: -1 }
| default |> skip-ws(line, start: 1): ns
    |> arm-name-end(line, start: ns): ne
    |> skip-ws(line, start: ne): aw
    |> arm-tail(line, end: @as(i64, @intCast(line.len)), nend: ne, at: aw): t -> { kindstart: 0, kindend: 1, namestart: ns, nameend: ne, t.payloadstart, t.payloadend, t.bodystart }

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
pub tor parse { source: string, mode: i64 } -> { itemcount: i64, itemstarts: [16]i64, itemends: [16]i64, itempartials: [16]i64, itemmalformed: [16]i64, itemunboundchain: [16]i64, verdict: i64, openlayout: i64, itemoverflow: i64, invocationcount: i64, invocationitems: [64]i64, invocationsteps: [64]i64, invocationarms: [64]i64, callstarts: [64]i64, callends: [64]i64, verbstarts: [64]i64, verbends: [64]i64, argstarts: [64]i64, argends: [64]i64, bindstarts: [64]i64, bindends: [64]i64, chainstates: [64]i64, invocationoverflow: i64, argumentcount: i64, argumentinvocations: [64]i64, argumentordinals: [64]i64, argumentlabelstarts: [64]i64, argumentlabelends: [64]i64, argumentseparatorstarts: [64]i64, argumentseparatorends: [64]i64, argumentvaluekinds: [64]i64, argumentvaluestarts: [64]i64, argumentvalueends: [64]i64, argumentreferencestarts: [64]i64, argumentreferenceends: [64]i64, argumentcommastarts: [64]i64, argumentcommaends: [64]i64, argumentdotstarts: [64]i64, argumentdotends: [64]i64, argumentfieldstarts: [64]i64, argumentfieldends: [64]i64, argumentfieldcounts: [64]i64, argumentfieldsegmentcount: i64, argumentfieldsegmentarguments: [64]i64, argumentfieldsegmentordinals: [64]i64, argumentfieldsegmentstarts: [64]i64, argumentfieldsegmentends: [64]i64, argumentfieldsegmentoverflow: i64, argumentoverflow: i64, armcount: i64, armitems: [32]i64, armkinds: [32]i64, armstarts: [32]i64, armends: [32]i64, kindstarts: [32]i64, kindends: [32]i64, namestarts: [32]i64, nameends: [32]i64, payloadstarts: [32]i64, payloadends: [32]i64, bodystarts: [32]i64, bodyends: [32]i64, armoverflow: i64 }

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
            |> scan-ok(shape, cls, nested: nestedline): scanokline
            |> cap16(n: a.nextitem): itemcap
            |> cap32(n: a.nextarm): armcap
            |> item-hit(a.pos, next: a.nextitem, items.count, start:  items.starts[@as(usize, @intCast(itemcap))]): itemhit
            |> item-hit(a.pos, next: a.nextarm, count: items.armcount, start:  items.armstarts[@as(usize, @intCast(armcap))]): armhit
            |> arm-write-fit(armhit, scanok: scanokline, next: a.nextarm): armwrite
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
                scanok: scanokline,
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
    | captured r -> { itemcount: items.count, itemstarts: items.starts, itemends: items.ends, itempartials: items.partials, itemmalformed: items.refusals, r.itemunboundchain, items.verdict, openlayout: items.open_layout, itemoverflow: items.overflow, r.invocationcount, r.invocationitems, r.invocationsteps, r.invocationarms, r.callstarts, r.callends, r.verbstarts, r.verbends, r.argstarts, r.argends, r.bindstarts, r.bindends, r.chainstates, r.invocationoverflow, r.argumentcount, r.argumentinvocations, r.argumentordinals, r.argumentlabelstarts, r.argumentlabelends, r.argumentseparatorstarts, r.argumentseparatorends, r.argumentvaluekinds, r.argumentvaluestarts, r.argumentvalueends, r.argumentreferencestarts, r.argumentreferenceends, r.argumentcommastarts, r.argumentcommaends, r.argumentdotstarts, r.argumentdotends, r.argumentfieldstarts, r.argumentfieldends, r.argumentfieldcounts, r.argumentfieldsegmentcount, r.argumentfieldsegmentarguments, r.argumentfieldsegmentordinals, r.argumentfieldsegmentstarts, r.argumentfieldsegmentends, r.argumentfieldsegmentoverflow, r.argumentoverflow, items.armcount, items.armitems, r.armkinds, items.armstarts, items.armends, r.kindstarts, r.kindends, r.namestarts, r.nameends, r.payloadstarts, r.payloadends, r.bodystarts, r.bodyends, items.armoverflow }
