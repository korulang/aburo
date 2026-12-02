// Aburo vocabulary derivation — derive evaluator capability/field span rows
// from the served scope manifest. The manifest text itself is the flat byte
// text: every capability and argument name already appears in it, so no
// runtime byte concatenation exists anywhere in the lane. Spans are located
// by exact-spelling scan: each lookup searches for the full literal
// "name":"<spelling>" and the match IS the verification — a hit requires the
// exact key bytes, the exact spelling bytes, and the closing quote. String
// values can never produce a false key because every quote byte inside them
// is escaped in the served encoding, and a longer name cannot false-match
// because the closing quote is part of the verified literal.
//
// Position is never identity here — in either direction. Rows are not
// selected by manifest order, and the selected occurrence position carries
// no meaning either: the evaluator only ever compares spelling bytes, so any
// exactly-verified occurrence is a sound witness for that spelling. Branch
// names and branch-field names are not evaluator vocabulary at all and do
// not participate. A scan that cannot produce an exact match is a loud
// derivation refusal, never a guess.
//
// Lane-internal refusal classes: 20 malformed manifest evidence, 26 missing
// exact-scan evidence against the served encoding, 27 fixed-row capacity
// exhaustion (more than eight capabilities or more than eight total argument
// rows).

import std/json

// Byte equality walks compare string index bytes as integers (34 is the
// quote byte). The key literal is the eight bytes  " n a m e " : "
tor keyfit { t: string, pos: i64 } -> i64
keyfit = switch()
| [t[@intCast(pos)] != 34] -> 0
| [t[@intCast(pos + 1)] != 110] -> 0
| [t[@intCast(pos + 2)] != 97] -> 0
| [t[@intCast(pos + 3)] != 109] -> 0
| [t[@intCast(pos + 4)] != 101] -> 0
| [t[@intCast(pos + 5)] != 34] -> 0
| [t[@intCast(pos + 6)] != 58] -> 0
| [t[@intCast(pos + 7)] != 34] -> 0
| default -> 1

tor namefit-walk { t: string, pos: i64, name: string, i: i64, len: i64 } -> i64
namefit-walk = switch()
| [i >= len] -> 1
| [t[@intCast(pos + i)] != name[@intCast(i)]] -> 0
| default |> namefit-walk(t, pos, name, i: i + 1, len): r -> r

// Exact verification at one position: key bytes, then the exact spelling
// bytes, then the closing quote byte. Bounds are the caller's contract.
tor fit-at { t: string, pos: i64, name: string, namelen: i64 } -> i64
fit-at = keyfit(t, pos): k
    |> namefit-walk(t, pos: pos + 8, name, i: 0, len: namelen): n
    |> if(k == 1 and n == 1 and t[@intCast(pos + 8 + namelen)] == 34)
        | then -> 1
        | else -> 0

// Forward scan for the first exact occurrence. Returns the position of the
// first spelling byte (after the key), or -1 when no exact match exists.
tor find-walk { t: string, pos: i64, limit: i64, name: string, namelen: i64 } -> i64
find-walk = switch()
| [pos + 8 + namelen >= limit] -> -1
| default |> fit-at(t, pos, name, namelen): f
    |> if(f == 1)
        | then -> pos + 8
        | else |> find-walk(t, pos: pos + 1, limit, name, namelen): r -> r

// One exact-scan step. An existing failure is sticky: nothing scans past it.
// A missing exact match is class 26. On success `start`/`end` are the spelling
// byte span inside the manifest text.
tor scan-one { manifest: string, limit: i64, name: string, failureclass: i64 } -> { failureclass: i64, start: i64, end: i64 }
scan-one = switch()
| [failureclass != 0] -> { failureclass, start: 0, end: 0 }
| default |> find-walk(t: manifest, pos: 0, limit, name, namelen: @as(i64, @intCast(name.len))): found
    |> if(found < 0)
        | then -> { failureclass: 26, start: 0, end: 0 }
        | else -> { failureclass: 0, start: found, end: found + @as(i64, @intCast(name.len)) }

tor first-fail { a: i64, b: i64 } -> i64
first-fail = switch()
| [a != 0] -> a
| default -> b

tor zero8 { } -> [8]i64
zero8 -> [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }

tor ident { x: i64 } -> i64
ident -> x

tor capacity-fail { cursor: i64 } -> i64
capacity-fail = switch()
| [cursor >= 8] -> 27
| default -> 0

tor derive-result { failureclass: i64, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, fieldnamestarts: [8]i64, fieldnameends: [8]i64 } -> { failureclass: i64, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, fieldnamestarts: [8]i64, fieldnameends: [8]i64 }
derive-result -> { failureclass, capcount, capnamestarts, capnameends, capfieldbase, capfieldcounts, fieldnamestarts, fieldnameends }

// Derivation consumes the schema-directed parse inside its owning branch
// because std/json field storage is arena-scoped. Only fixed integer rows
// leave that scope. `events` array position is iteration order only: rows
// are written in iteration order because the row INDEX is the evaluator's
// dense capability ordinal, but every byte span in every row is joined by
// exact-spelling scan verification, never inferred from position.
pub tor derive { manifest: string } -> { failureclass: i64, capcount: i64, capnamestarts: [8]i64, capnameends: [8]i64, capfieldbase: [8]i64, capfieldcounts: [8]i64, fieldnamestarts: [8]i64, fieldnameends: [8]i64 }
derive = std/json:parse(input: manifest)
| malformed _ |> zero8(): z0 |> zero8(): z1 |> zero8(): z2 |> zero8(): z3 |> zero8(): z4 |> zero8(): z5 |> derive-result(failureclass: 20, capcount: 0, capnamestarts: z0, capnameends: z1, capfieldbase: z2, capfieldcounts: z3, fieldnamestarts: z4, fieldnameends: z5): refused -> refused
| ok { events: []{ name: string, args: []{ name: string } } }
    |> zero8(): capnamestarts0
    |> zero8(): capnameends0
    |> zero8(): capfieldbase0
    |> zero8(): capfieldcounts0
    |> zero8(): fieldnamestarts0
    |> zero8(): fieldnameends0
    |> capture {
        events,
        failureclass: 0[i64],
        capcursor: 0[i64],
        fieldcursor: 0[i64],
        capnamestarts: capnamestarts0,
        capnameends: capnameends0,
        capfieldbase: capfieldbase0,
        capfieldcounts: capfieldcounts0,
        fieldnamestarts: fieldnamestarts0,
        fieldnameends: fieldnameends0
    }
    ! as a |> for(a.events)
        ! each ev |> scan-one(manifest, limit: @as(i64, @intCast(manifest.len)), ev.name, a.failureclass): s1
            |> capacity-fail(cursor: a.capcursor): capfail
            |> first-fail(a: s1.failureclass, b: capfail): capjoined
            |> capture {
                ev.args,
                failureclass: capjoined,
                a.fieldcursor,
                a.fieldnamestarts,
                a.fieldnameends
            }
            ! as fa |> for(fa.args)
                ! each arg |> scan-one(manifest, limit: @as(i64, @intCast(manifest.len)), arg.name, fa.failureclass): fs
                    |> capacity-fail(cursor: fa.fieldcursor): fieldfail
                    |> first-fail(a: fs.failureclass, b: fieldfail): fieldjoined
                    |> ident(x: fa.fieldcursor): frow
                    |> captured {
                        failureclass: fieldjoined,
                        fieldcursor: fa.fieldcursor + 1,
                        fieldnamestarts[@as(usize, @intCast(@min(frow, 7)))]: fs.start,
                        fieldnameends[@as(usize, @intCast(@min(frow, 7)))]: fs.end
                    }
            | captured fr |> ident(x: a.capcursor): crow
                |> captured {
                fr.failureclass,
                fr.fieldcursor,
                fr.fieldnamestarts,
                fr.fieldnameends,
                capcursor: a.capcursor + 1,
                capnamestarts[@as(usize, @intCast(@min(crow, 7)))]: s1.start,
                capnameends[@as(usize, @intCast(@min(crow, 7)))]: s1.end,
                capfieldbase[@as(usize, @intCast(@min(crow, 7)))]: a.fieldcursor,
                capfieldcounts[@as(usize, @intCast(@min(crow, 7)))]: fr.fieldcursor - a.fieldcursor
            }
    | captured done |> derive-result(done.failureclass, capcount: done.capcursor, done.capnamestarts, done.capnameends, done.capfieldbase, done.capfieldcounts, done.fieldnamestarts, done.fieldnameends): derived -> derived
