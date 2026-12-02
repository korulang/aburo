// Aburo membrane — the thinnest pure-Koru projection over the structured
// ordinal invocation substrate. This module carries evaluator fixed rows to
// std/runtime unchanged, copies receipt outcome identity unchanged, copies
// the invocation-enclosed effect-delivery batch unchanged, and preserves the
// evaluator schedule node exactly as correlation evidence. It contains no
// verb spellings, no source text, no AST machinery, no session environment,
// and no capability-specific dispatch. Delivery ordinals are substrate-minted
// dense capability-local emission evidence; the membrane neither reorders,
// repairs, nor interprets them.

import std/runtime

tor pack-receipt { node: i64, kind: i64, plainint: i64, outcome: i64, deliverycount: i64, deliveryeffects: [32]i64, deliveryordinals: [32]i64, deliverykinds: [32]i64, deliveryplainints: [32]i64 } -> { node: i64, kind: i64, plainint: i64, outcome: i64, deliverycount: i64, deliveryeffects: [32]i64, deliveryordinals: [32]i64, deliverykinds: [32]i64, deliveryplainints: [32]i64 }
pack-receipt -> { node, kind, plainint, outcome, deliverycount, deliveryeffects, deliveryordinals, deliverykinds, deliveryplainints }

pub tor invoke { scope: string, node: i64, capability: i64, argcount: i64, fieldrows: [8]i64, kinds: [8]i64, plainints: [8]i64 } -> { node: i64, kind: i64, plainint: i64, outcome: i64, deliverycount: i64, deliveryeffects: [32]i64, deliveryordinals: [32]i64, deliverykinds: [32]i64, deliveryplainints: [32]i64 }
invoke = std/runtime:get-scope(name: scope)
| scope s |> std/runtime:invoke-ordinal(dispatcher: s.ordinal_dispatcher, capability, argcount, fieldrows, kinds, plainints): projected
    |> pack-receipt(node, projected.kind, projected.plainint, projected.outcome, projected.deliverycount, projected.deliveryeffects, projected.deliveryordinals, projected.deliverykinds, projected.deliveryplainints): receipt -> receipt
| not-found |> pack-receipt(node: @panic("aburo/membrane: registered scope not found"), kind: 0, plainint: 0, outcome: -1, deliverycount: 0, deliveryeffects: [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, deliveryordinals: [32]i64{ -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 }, deliverykinds: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, deliveryplainints: [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }): receipt -> receipt
