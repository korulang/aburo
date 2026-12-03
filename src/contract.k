// Aburo contract derivation — derive evaluator outcome/effect routing rows
// from the served scope manifest. Branch-array position is never identity:
// every row is joined by producer spelling, arm spelling, and branch kind to
// the same capability-local dense ordinals typed dispatch serves. The narrow
// slice is explicit: fixed arm rows, integer-only or payloadless branch
// payloads across the served scope, and no inference for anonymous/direct -1
// ordinal rows.

import std/json

tor cap32 { n: i64 } -> i64
cap32 = switch()
| [n < 0] -> 0
| [n > 31] -> 31
| default -> n

tor at32 { t: [32]i64, i: i64 } -> i64
at32 -> t[@as(usize, @intCast(i))]

tor at64 { t: [64]i64, i: i64 } -> i64
at64 -> t[@as(usize, @intCast(i))]

tor negative32 { } -> [32]i64
negative32 -> [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }

tor span-text-walk { source: string, start: i64, text: string, index: i64, len: i64 } -> i64
span-text-walk = switch()
| [index >= len] -> 1
| [source[@intCast(start + index)] != text[@intCast(index)]] -> 0
| default |> span-text-walk(source, start, text, index: index + 1, len): r -> r

// Exact spelling equality between a source-global span and one manifest string.
tor span-text-equal { source: string, start: i64, end: i64, text: string } -> i64
span-text-equal = switch()
| [start < 0 or end < start] -> 0
| [end - start != @as(i64, @intCast(text.len))] -> 0
| default |> span-text-walk(source, start, text, index: 0, len: end - start): r -> r

// Same producer-walk rule lowering uses for arm ownership: the nearest
// preceding armless schedule row in the same item is the producing invocation.
tor producer-walk { j: i64, item: i64, nodeitems: [64]i64, nodearms: [64]i64 } -> i64
producer-walk = switch()
| [j < 0] -> -1
| default |> at64(t: nodeitems, i: j): nitem
    |> at64(t: nodearms, i: j): narm
    |> if(nitem == item and narm == -1)
        | then -> j
        | else |> producer-walk(j: j - 1, item, nodeitems, nodearms): r -> r

tor producer-for { nodearm: i64, item: i64, schedulenodes: i64, nodeitems: [64]i64, nodearms: [64]i64 } -> i64
producer-for = switch()
| [nodearm < 0] -> -1
| default |> producer-walk(j: schedulenodes - 1, item, nodeitems, nodearms): r -> r


tor verb-start-at { producer: i64, nodeverbstarts: [64]i64 } -> i64
verb-start-at = switch()
| [producer < 0] -> -1
| default |> at64(t: nodeverbstarts, i: producer): v -> v

tor verb-end-at { producer: i64, nodeverbends: [64]i64 } -> i64
verb-end-at = switch()
| [producer < 0] -> -1
| default |> at64(t: nodeverbends, i: producer): v -> v

tor bool-fit { v: bool } -> i64
bool-fit = switch()
| [v] -> 1
| default -> 0


tor field-shape-bad { name: string, type: string, optional: bool } -> i64
field-shape-bad = switch()
| [name == "__type_ref" and type == "i64" and optional == false] -> 0
| default -> 1


tor payload-count-bad { count: i64 } -> i64
payload-count-bad = switch()
| [count > 1] -> 1
| default -> 0


tor branch-shape-failure { existingfailure: i64, countbad: i64, fieldbad: i64 } -> i64
branch-shape-failure = switch()
| [existingfailure != 0] -> existingfailure
| [countbad != 0 or fieldbad != 0] -> 25
| default -> 0

// One manifest branch visit. Non-matching events/branches leave the row
// untouched. A matching wrong-kind row is a contract refusal, never a reason
// to keep scanning or infer identity. Lane-internal refusal classes:
// 23 missing/ambiguous/kind-mismatched branch evidence, 24 anonymous/direct
// ordinal evidence, 25 unsupported payload shape.
tor branch-state { existingfailure: i64, armkind: i64, caphit: i64, namehit: i64, terminalfit: i64, effectfit: i64, outcomeordinal: i64, effectordinal: i64, payloadbad: i64, currentoutcome: i64, currenteffect: i64 } -> { failureclass: i64, outcomevalue: i64, effectvalue: i64, outcomewrite: i64, effectwrite: i64 }
branch-state = switch()
        | [existingfailure != 0 or caphit == 0 or namehit == 0] -> { failureclass: existingfailure, outcomevalue: 0, effectvalue: 0, outcomewrite: 0, effectwrite: 0 }
        | [armkind == 2 or armkind == 3] -> { failureclass: 0, outcomevalue: 0, effectvalue: 0, outcomewrite: 0, effectwrite: 0 }
        | [armkind == 0 and terminalfit != 1] -> { failureclass: 23, outcomevalue: 0, effectvalue: 0, outcomewrite: 0, effectwrite: 0 }
        | [armkind == 1 and effectfit != 1] -> { failureclass: 23, outcomevalue: 0, effectvalue: 0, outcomewrite: 0, effectwrite: 0 }
        | [armkind != 0 and armkind != 1] -> { failureclass: 23, outcomevalue: 0, effectvalue: 0, outcomewrite: 0, effectwrite: 0 }
        | [armkind == 0 and outcomeordinal < 0] -> { failureclass: 24, outcomevalue: 0, effectvalue: 0, outcomewrite: 0, effectwrite: 0 }
        | [armkind == 1 and effectordinal < 0] -> { failureclass: 24, outcomevalue: 0, effectvalue: 0, outcomewrite: 0, effectwrite: 0 }
        | [payloadbad == 1] -> { failureclass: 25, outcomevalue: 0, effectvalue: 0, outcomewrite: 0, effectwrite: 0 }
        | [armkind == 0 and currentoutcome != -1] -> { failureclass: 23, outcomevalue: 0, effectvalue: 0, outcomewrite: 0, effectwrite: 0 }
        | [armkind == 1 and currenteffect != -1] -> { failureclass: 23, outcomevalue: 0, effectvalue: 0, outcomewrite: 0, effectwrite: 0 }
        | [armkind == 0] -> { failureclass: 0, outcomevalue: outcomeordinal, effectvalue: 0, outcomewrite: 1, effectwrite: 0 }
        | default -> { failureclass: 0, outcomevalue: 0, effectvalue: effectordinal, outcomewrite: 0, effectwrite: 1 }

tor initial-failure { armcount: i64, armoverflow: i64, capcount: i64 } -> i64
initial-failure = switch()
| [armcount < 0 or armcount > 32 or armoverflow != 0 or capcount < 0 or capcount > 8] -> 21
| default -> 0

tor validation-state { existingfailure: i64, armkind: i64, outcome: i64, effect: i64 } -> i64
validation-state = switch()
| [existingfailure != 0] -> existingfailure
| [armkind == 2 or armkind == 3] -> 0
| [armkind == 0 and outcome == -1] -> 23
| [armkind == 1 and effect == -1] -> 23
| [armkind != 0 and armkind != 1] -> 23
| default -> 0

tor derive-result { failureclass: i64, armoutcomes: [32]i64, armeffects: [32]i64 } -> { failureclass: i64, armoutcomes: [32]i64, armeffects: [32]i64 }
derive-result -> { failureclass, armoutcomes, armeffects }

// Derivation consumes the schema-directed parse inside its owning branch
// because std/json field storage is arena-scoped. Only fixed integer rows
// leave that scope. `events` array position is iteration order only; the row
// written is selected by exact producer/arm/branch spelling and kind.
pub tor derive { manifest: string, source: string, capcount: i64, armcount: i64, armoverflow: i64, armitems: [32]i64, armkinds: [32]i64, armnamestarts: [32]i64, armnameends: [32]i64, nodecount: i64, nodeitems: [64]i64, nodearms: [64]i64, nodeverbstarts: [64]i64, nodeverbends: [64]i64 } -> { failureclass: i64, armoutcomes: [32]i64, armeffects: [32]i64 }
derive = std/json:parse(input: manifest)
| malformed _ |> negative32(): mo |> negative32(): me |> derive-result(failureclass: 20, armoutcomes: mo, armeffects: me): refused -> refused
| ok { events: []{ name: string, branches: []{ name: string, kind: string, outcome_ordinal: i64, effect_ordinal: i64, fields: []{ name: string, type: string, optional: bool } } } }
    |> negative32(): outcomes0
    |> negative32(): effects0
    |> initial-failure(armcount, armoverflow, capcount): initialfailure
    |> capture { failureclass: initialfailure, armoutcomes: outcomes0, armeffects: effects0 }
    ! as shape |> for(events)
        ! each ev |> for(ev.branches)
            ! each br |> payload-count-bad(count: @as(i64, @intCast(br.fields.len))): countbad
                |> for(br.fields)
                    ! each field |> field-shape-bad(field.name, field.type, field.optional): fieldbad
                        |> branch-shape-failure(existingfailure: shape.failureclass, countbad, fieldbad): shapefailure
                        |> captured {
                            failureclass: shapefailure,
                            shape.armoutcomes,
                            shape.armeffects
                        }
    | captured shaped
        |> capture { shaped.failureclass, shaped.armoutcomes, shaped.armeffects }
        ! as a |> for(0..@as(usize, @intCast(armcount)))
            ! each au |> cap32(n: @as(i64, @intCast(au))): armrow
                |> at32(t: armkinds, i: armrow): armkind
                |> at32(t: armitems, i: armrow): armitem
                |> at32(t: armnamestarts, i: armrow): armnamestart
                |> at32(t: armnameends, i: armrow): armnameend
                |> producer-for(nodearm: armrow, item: armitem, schedulenodes: nodecount, nodeitems, nodearms): producer
                |> verb-start-at(producer, nodeverbstarts): producerverbstart
                |> verb-end-at(producer, nodeverbends): producerverbend
                |> for(events)
                    ! each ev |> span-text-equal(source, start: producerverbstart, end: producerverbend, text: ev.name): caphit
                        |> for(ev.branches)
                            ! each br |> span-text-equal(source, start: armnamestart, end: armnameend, text: br.name): namehit
                                |> bool-fit(v: br.kind == "terminal"): terminalfit
                                |> bool-fit(v: br.kind == "effect"): effectfit
                                |> payload-count-bad(count: @as(i64, @intCast(br.fields.len)))
                                |> branch-state(existingfailure: a.failureclass, armkind, caphit, namehit, terminalfit, effectfit, outcomeordinal: br.outcome_ordinal, effectordinal: br.effect_ordinal, currentoutcome: a.armoutcomes[@as(usize, @intCast(armrow))], currenteffect: a.armeffects[@as(usize, @intCast(armrow))]): st
                                |> captured {
                                    st.failureclass,
                                    armoutcomes[@as(usize, @intCast(armrow))]: a.armoutcomes[@as(usize, @intCast(armrow))] * (1 - st.outcomewrite) + st.outcomevalue * st.outcomewrite,
                                    armeffects[@as(usize, @intCast(armrow))]: a.armeffects[@as(usize, @intCast(armrow))] * (1 - st.effectwrite) + st.effectvalue * st.effectwrite
                                }
        | captured scan
            |> capture { scan.failureclass, scan.armoutcomes, scan.armeffects }
            ! as v |> for(0..@as(usize, @intCast(armcount)))
                ! each vu |> cap32(n: @as(i64, @intCast(vu))): row
                    |> at32(t: armkinds, i: row): kind
                    |> at32(t: v.armoutcomes, i: row): outcome
                    |> at32(t: v.armeffects, i: row): effect
                    |> validation-state(existingfailure: v.failureclass, armkind: kind, outcome, effect): failure
                    |> captured {
                        failureclass: failure,
                        v.armoutcomes,
                        v.armeffects
                    }
            | captured valid |> derive-result(valid.failureclass, valid.armoutcomes, valid.armeffects): derived -> derived
