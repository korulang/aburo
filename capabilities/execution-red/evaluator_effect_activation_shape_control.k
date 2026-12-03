// EVALUATOR-EFFECT-ACTIVATION-SHAPE-CONTROL — substrate control for the
// minimal activation-aware evaluator evidence shape. This file constructs
// rows only; it is not an evaluator stub and evaluates nothing. Green proves
// Koru can honestly represent the abstract integer input delivery rows and
// the parallel activation/generation-keyed decision rows pressured by the
// oracle. It proves nothing about scheduling, activation semantics, membrane
// transport, value representation, or bridge behavior.
//
// Abstract input rows: producer node, effect identity, sequence ordinal,
// opaque payload denotation, and abstract payload tag. Abstract output rows:
// one activation row per matching delivery, an evaluator-local generation
// key distinct from the producer's sequence ordinal, and parallel generation
// keys on dispatch/binding/failure evidence. The keys in this control are
// dense oracle-local integers only; no public correlation schema is pinned.
//~ run
//~ expect: PASS EFFECT-ACTIVATION-SHAPE-CONTROL delivery-and-generation-keyed-rows-compile repeated-static-node representable

import std/io

tor activation-shape { seed: i64 } -> { activationcount: i64, activationnodes: [64]i64, activationeffects: [64]i64, activationordinals: [64]i64, activationkeys: [64]i64, activationarms: [64]i64, activationdenotations: [64]i64, activationtags: [64]i64, dispatchactivations: [64]i64, bindactivations: [64]i64, failureactivations: [64]i64 }
activation-shape -> { activationcount: seed, activationnodes: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, activationeffects: [64]i64{ 42, 42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, activationordinals: [64]i64{ 10, 11, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, activationkeys: [64]i64{ 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, activationarms: [64]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, activationdenotations: [64]i64{ 701, 702, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, activationtags: [64]i64{ 61, 61, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, dispatchactivations: [64]i64{ -1, 0, 0, 1, 1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, bindactivations: [64]i64{ 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, failureactivations: [64]i64{ -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 } }

tor deliverynodes-t { } -> [32]i64
deliverynodes-t -> [32]i64{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor deliveryeffects-t { } -> [32]i64
deliveryeffects-t -> [32]i64{ 42, 42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor deliveryordinals-t { } -> [32]i64
deliveryordinals-t -> [32]i64{ 10, 11, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor deliverydenotations-t { } -> [32]i64
deliverydenotations-t -> [32]i64{ 701, 702, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

tor deliverytags-t { } -> [32]i64
deliverytags-t -> [32]i64{ 61, 61, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

deliverynodes-t(): dn |> deliveryeffects-t(): de |> deliveryordinals-t(): do |> deliverydenotations-t(): dd |> deliverytags-t(): dt |> activation-shape(seed: 2): shape |> if(shape.activationcount == 2 and shape.activationnodes[0] == 0 and shape.activationnodes[1] == 0 and shape.activationeffects[0] == 42 and shape.activationordinals[0] == 10 and shape.activationordinals[1] == 11 and shape.activationkeys[0] == 0 and shape.activationkeys[1] == 1 and shape.activationarms[0] == 0 and shape.activationdenotations[0] == 701 and shape.activationdenotations[1] == 702 and shape.activationtags[0] == 61 and shape.dispatchactivations[1] == 0 and shape.dispatchactivations[3] == 1 and shape.bindactivations[0] == 0 and shape.bindactivations[1] == 1 and shape.failureactivations[0] == -1 and dn[0] == 0 and dn[1] == 0 and de[0] == 42 and do[0] == 10 and do[1] == 11 and dd[0] == 701 and dd[1] == 702 and dt[0] == 61)
    | then |> std/io:print.ln("PASS EFFECT-ACTIVATION-SHAPE-CONTROL delivery-and-generation-keyed-rows-compile repeated-static-node representable")
    | else |> std/io:print.ln("RED EFFECT-ACTIVATION-SHAPE-CONTROL wrong-shape-values")
