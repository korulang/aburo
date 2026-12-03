// L08-STORE-LOWERING — red-first oracle for integer-row store lowering
// evidence, lane L08 of the native Day 1 order. Provisional spellings
// green-lit per SPELLING-PROPOSALS.md L08 rules 1-6.
//
// Question pressured: does lowering carry the store core as flat rows —
// capacity-explicit construction with exact root/capacity spans, field
// declarations in written order, insertion rows with their store-resolution
// edge, insert field values as expression tree roots, indexed stored-write
// rows with index expression trees and indexed-read leaf evidence — plus
// root-collision and unindexed-write composition refusals — without
// evaluating, without storage, without minting rows?
//
// Byte layout of the tracer program:
//   store(freqs, capacity: 2) {\n   0..28   root freqs@6..11 caplit 2@23..24
//   "    id: i64\n"               28..40   field id@32..34 type i64@36..39
//   "    count: i64\n"            40..55   field count@44..49 type@51..54
//   }\n                           55..57
//   \n                            57..58
//   insert(freqs) {\n             58..74   root freqs@65..70
//   "    id: 57\n"                74..85   field id@78..80 rhs 57@82..84
//   "    count: 1\n"              85..98   field count@89..94 rhs 1@95..96
//   }\n                           98..100
//   \n                            100..101
//   stored {\n                    101..110
//   "    freqs[0].count: freqs[0].count + 1\n"  110..149
//         target freqs[0].count@114..128 target-index 0@120..121
//         rhs read freqs[0].count@130..144 rhs-index 0@136..137 lit 1@147..148
//   }\n                           149..151
//
// Compile-time absence of the lowering row surface is the red class while
// the implementation is missing; expects must not be weakened.
//~ run
//~ expect: PASS STL-001 store=1 root@6..11 caplit@23..24 fields=2 id@32..34 count@44..49
//~ expect: PASS STL-002 insert=1 root@65..70 resolved-store0 fields=2 rhs-literals@82..84+96..97
//~ expect: PASS STL-003 storedwrite=1 indexed-target@114..128 indexlit@120..121 rhs-kind4-read@130..144 rhsindex@136..137
//~ expect: PASS STL-004 store-collision-refusal=1 unindexed-write-refusal=1 clean-program-refusal=0

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

aburo/lowering:lower(source: "store(freqs, capacity: 2) {\n    id: i64\n    count: i64\n}\n\ninsert(freqs) {\n    id: 57\n    count: 1\n}\n\nstored {\n    freqs[0].count: freqs[0].count + 1\n}\n", mode: 0): l
|> if(l.storecount == 1 and l.storenamestarts[@as(usize, 0)] == 6 and l.storenameends[@as(usize, 0)] == 11 and l.storecapstarts[@as(usize, 0)] == 23 and l.storecapends[@as(usize, 0)] == 24 and l.storefieldcount == 2 and l.storefieldstores[@as(usize, 0)] == 0 and l.storefieldordinals[@as(usize, 0)] == 0 and l.storefieldstarts[@as(usize, 0)] == 32 and l.storefieldends[@as(usize, 0)] == 34 and l.storefieldstarts[@as(usize, 1)] == 44 and l.storefieldends[@as(usize, 1)] == 49 and l.storefieldordinals[@as(usize, 1)] == 1)
    | then |> std/io:print.ln("PASS STL-001 store=1 root@6..11 caplit@23..24 fields=2 id@32..34 count@44..49")
    | else |> std/io:print.ln("RED STL-001 store-construction-evidence-wrong")

aburo/lowering:lower(source: "store(freqs, capacity: 2) {\n    id: i64\n    count: i64\n}\n\ninsert(freqs) {\n    id: 57\n    count: 1\n}\n\nstored {\n    freqs[0].count: freqs[0].count + 1\n}\n", mode: 0): l
|> if(l.insertcount == 1 and l.insertnamestarts[@as(usize, 0)] == 65 and l.insertnameends[@as(usize, 0)] == 70 and l.insertstores[@as(usize, 0)] == 0 and l.insertfieldcount == 2 and l.insertfieldordinals[@as(usize, 0)] == 0 and l.insertfieldstarts[@as(usize, 0)] == 78 and l.insertfieldends[@as(usize, 0)] == 80 and l.exprleafkinds[@as(usize, @intCast(l.insertfieldexprs[@as(usize, 0)]))] == 2 and l.exprleafstarts[@as(usize, @intCast(l.insertfieldexprs[@as(usize, 0)]))] == 82 and l.exprleafends[@as(usize, @intCast(l.insertfieldexprs[@as(usize, 0)]))] == 84 and l.exprleafstarts[@as(usize, @intCast(l.insertfieldexprs[@as(usize, 1)]))] == 96 and l.exprleafends[@as(usize, @intCast(l.insertfieldexprs[@as(usize, 1)]))] == 97)
    | then |> std/io:print.ln("PASS STL-002 insert=1 root@65..70 resolved-store0 fields=2 rhs-literals@82..84+96..97")
    | else |> std/io:print.ln("RED STL-002 insert-evidence-wrong")

aburo/lowering:lower(source: "store(freqs, capacity: 2) {\n    id: i64\n    count: i64\n}\n\ninsert(freqs) {\n    id: 57\n    count: 1\n}\n\nstored {\n    freqs[0].count: freqs[0].count + 1\n}\n", mode: 0): l
|> if(l.storewritecount == 1 and l.storewritepathstarts[@as(usize, 0)] == 114 and l.storewritepathends[@as(usize, 0)] == 128 and l.storewriteroots[@as(usize, 0)] == 0 and l.exprleafkinds[@as(usize, @intCast(l.storewriteindexexprs[@as(usize, 0)]))] == 2 and l.exprleafstarts[@as(usize, @intCast(l.storewriteindexexprs[@as(usize, 0)]))] == 120 and l.exprleafends[@as(usize, @intCast(l.storewriteindexexprs[@as(usize, 0)]))] == 121 and l.expropers[@as(usize, @intCast(l.storewriterhsexprs[@as(usize, 0)]))] == 1 and l.exprleafkinds[@as(usize, @intCast(l.exprlefts[@as(usize, @intCast(l.storewriterhsexprs[@as(usize, 0)]))]))] == 4 and l.exprleafstarts[@as(usize, @intCast(l.exprlefts[@as(usize, @intCast(l.storewriterhsexprs[@as(usize, 0)]))]))] == 130 and l.exprleafends[@as(usize, @intCast(l.exprlefts[@as(usize, @intCast(l.storewriterhsexprs[@as(usize, 0)]))]))] == 144 and l.exprleafstarts[@as(usize, @intCast(l.exprlefts[@as(usize, @intCast(l.exprlefts[@as(usize, @intCast(l.storewriterhsexprs[@as(usize, 0)]))]))]))] == 136 and l.exprleafends[@as(usize, @intCast(l.exprlefts[@as(usize, @intCast(l.exprlefts[@as(usize, @intCast(l.storewriterhsexprs[@as(usize, 0)]))]))]))] == 137)
    | then |> std/io:print.ln("PASS STL-003 storedwrite=1 indexed-target@114..128 indexlit@120..121 rhs-kind4-read@130..144 rhsindex@136..137")
    | else |> std/io:print.ln("RED STL-003 stored-write-evidence-wrong")

aburo/lowering:lower(source: "store(freqs, capacity: 2) {\n    id: i64\n}\n\nstore(freqs, capacity: 2) {\n    id: i64\n}\n", mode: 0): l
|> if(l.refusalcount == 1)
    | then |> aburo/lowering:lower(source: "store(freqs, capacity: 2) {\n    id: i64\n}\n\nstored {\n    freqs.count: 1\n}\n", mode: 0): l2
        |> if(l2.refusalcount == 1 and l2.storewritecount == 0)
            | then |> aburo/lowering:lower(source: "store(freqs, capacity: 2) {\n    id: i64\n}\n\nstored {\n    freqs[0].id: 57\n}\n", mode: 0): l3
                |> if(l3.refusalcount == 0 and l3.storewritecount == 1)
                    | then |> std/io:print.ln("PASS STL-004 store-collision-refusal=1 unindexed-write-refusal=1 clean-program-refusal=0")
                    | else |> std/io:print.ln("RED STL-004 clean-program-refusal-wrong")
            | else |> std/io:print.ln("RED STL-004 unindexed-write-refusal-wrong")
    | else |> std/io:print.ln("RED STL-004 store-collision-refusal-wrong")
