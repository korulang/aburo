// MEMBRANE-ENVELOPE-SCHEMA-CONTROL — substrate control for the narrow
// receipt/envelope evidence representation ruled for vertical-003 membrane
// probes. It constructs one tagged dispatch envelope and one tagged receipt
// whose kind is plain-int and whose payload is an inline integer. Kind
// bridge-ref is reserved as the opaque bridge-owned reference kind, but this
// control deliberately does not exercise its serialized token encoding.
// This is schema expressibility only: no dispatch, no custody transfer, no
// revocation, no persistence, no full value model, and no membrane semantics.
//~ run
//~ expect: PASS MEMBRANE-ENVELOPE-SCHEMA-CONTROL tagged-plain-int-envelope-and-receipt-expressible

import std/io

tor argfields-t { } -> [8]i64
argfields-t -> [8]i64{ 0, -1, -1, -1, -1, -1, -1, -1 }

tor argkinds-t { } -> [8]i64
argkinds-t -> [8]i64{ 1, 0, 0, 0, 0, 0, 0, 0 }

tor argplainints-t { } -> [8]i64
argplainints-t -> [8]i64{ 777, 0, 0, 0, 0, 0, 0, 0 }

tor envelope-t { node: i64, capability: i64, argcount: i64, fieldrows: [8]i64, kinds: [8]i64, plainints: [8]i64 } -> { node: i64, capability: i64, argcount: i64, fieldrows: [8]i64, kinds: [8]i64, plainints: [8]i64 }
envelope-t -> { node, capability, argcount, fieldrows, kinds, plainints }

tor receipt-t { node: i64, kind: i64, plainint: i64, outcome: i64 } -> { node: i64, kind: i64, plainint: i64, outcome: i64 }
receipt-t -> { node, kind, plainint, outcome }

argfields-t(): f |> argkinds-t(): k |> argplainints-t(): vals
    |> envelope-t(node: 1, capability: 1, argcount: 1, fieldrows: f, kinds: k, plainints: vals): e
    |> receipt-t(node: 1, kind: 1, plainint: 778, outcome: 0): r
    |> if(e.node == 1 and e.capability == 1 and e.argcount == 1 and e.fieldrows[0] == 0 and e.kinds[0] == 1 and e.plainints[0] == 777 and e.kinds[1] == 0 and r.node == 1 and r.kind == 1 and r.plainint == 778 and r.outcome == 0)
        | then |> std/io:print.ln("PASS MEMBRANE-ENVELOPE-SCHEMA-CONTROL tagged-plain-int-envelope-and-receipt-expressible")
        | else |> std/io:print.ln("RED MEMBRANE-ENVELOPE-SCHEMA-CONTROL wrong-schema-values")
