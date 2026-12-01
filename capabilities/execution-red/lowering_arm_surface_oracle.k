// LOWERING-ARM-SURFACE — compile-time red oracle for the execution-input rows
// that today's lowering schema does not carry. This is not missing parse
// evidence: lowering_arm_parse_control.k proves parse_api already exposes
// invocationarms[1]=0 and the exact arm payload introduction user@21..25.
//
// Exact missing lowering-output rows pressured here:
//   nodearms: [64]i64
//       stable arm row owning each schedule node; -1 outside an arm body;
//   argresolvearms: [64]i64
//       stable arm row whose payload introduction a reference resolves to;
//       -1 for a direct invocation-alias resolution or no arm target.
//
// Both rows are required for the narrow vertical because the structural edge
// row0→row1 alone cannot say that inspect is owned by outcome arm row 0 rather
// than being an unconditional same-line chain step, and the resolution edge to
// introduction user@21..25 alone cannot say which arm introduced that payload.
// The arm row indices are the parse seam's stable rows; lowering normalizes and
// carries ownership, never reparses interiors.
//
// While these fields are absent this file is red at compile time and no
// semantic assertion below is scored. That compile red is an API-design gap in
// the lowering execution-input surface, distinct from the semantic reds in
// lowering_arm_chain_oracle.k and distinct from parse evidence.
//~ run
//~ expect: PASS LOWER-ARM-SURFACE-001 arm-ownership root-arm=-1 inspect-arm=0
//~ expect: PASS LOWER-ARM-SURFACE-002 resolution-arm-target user-reference-arm=0
//~ expect: PASS LOWER-ARM-SURFACE-003 direct-chain-control node-arms=-1,-1 resolution-arm=-1

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

// SURFACE-001 — fetch-user is the root producer outside any arm body; inspect
// is owned by leading outcome-arm row 0. This ownership is execution input:
// without it the row0→row1 edge is indistinguishable from unconditional chain
// dataflow.
aburo/lowering:lower(source: "fetch-user()\n| found user |> inspect(value: user)", mode: 0): l
|> if(l.nodearms[0] == -1 and l.nodearms[1] == 0)
    | then |> std/io:print.ln("PASS LOWER-ARM-SURFACE-001 arm-ownership root-arm=-1 inspect-arm=0")
    | else |> std/io:print.ln("RED LOWER-ARM-SURFACE-001 wrong-node-arm-ownership")

// SURFACE-002 — the argument reference user@44..48 resolves to the payload
// introduction owned by arm row 0. The invocation half of that edge is pinned
// in lowering_arm_chain_oracle.k; this is the missing arm half.
aburo/lowering:lower(source: "fetch-user()\n| found user |> inspect(value: user)", mode: 0): l
|> if(l.argresolvearms[0] == 0)
    | then |> std/io:print.ln("PASS LOWER-ARM-SURFACE-002 resolution-arm-target user-reference-arm=0")
    | else |> std/io:print.ln("RED LOWER-ARM-SURFACE-002 wrong-resolution-arm-target")

// SURFACE-003 — direct-chain control: the vertical-003 tracer has no arm
// ownership and no arm resolution target. This prevents an implementation from
// manufacturing arm ownership everywhere merely to satisfy the leading-arm
// vertical.
aburo/lowering:lower(source: "produce(): p |> consume(value: p)", mode: 0): l
|> if(l.nodearms[0] == -1 and l.nodearms[1] == -1 and l.argresolvearms[0] == -1)
    | then |> std/io:print.ln("PASS LOWER-ARM-SURFACE-003 direct-chain-control node-arms=-1,-1 resolution-arm=-1")
    | else |> std/io:print.ln("RED LOWER-ARM-SURFACE-003 direct-chain-arm-fields-wrong")
