// LOWERING-ARM-BASE-CONTROL — substrate/seam control for the leading-arm
// oracle. Green means the existing lowering implementation is present, runs on
// the exact multi-line source, and already emits the base schedule rows with
// correct scan order and provenance. This control deliberately does not excuse
// the missing arm continuation/resolution behavior measured by
// lowering_arm_chain_oracle.k; it exists so that oracle's red is attributable
// to arm lowering behavior rather than implementation absence, harness failure,
// or parse evidence.
//~ run
//~ expect: PASS LOWERING-ARM-BASE-CONTROL schedule-base-rows-present fetch-user@0..10-row0 inspect@29..36-row1

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/lowering
import std/io

aburo/lowering:lower(source: "fetch-user()\n| found user |> inspect(value: user)", mode: 0): l
|> if(l.nodecount == 2 and l.nodeitems[0] == 0 and l.nodeitems[1] == 0 and l.nodesteps[0] == 0 and l.nodesteps[1] == 0 and l.nodeverbstarts[0] == 0 and l.nodeverbends[0] == 10 and l.nodecallstarts[0] == 0 and l.nodecallends[0] == 12 and l.nodebindingkinds[0] == 0 and l.nodeverbstarts[1] == 29 and l.nodeverbends[1] == 36 and l.nodecallstarts[1] == 29 and l.nodecallends[1] == 49 and l.nodebindingkinds[1] == 0 and l.refusalcount == 0)
    | then |> std/io:print.ln("PASS LOWERING-ARM-BASE-CONTROL schedule-base-rows-present fetch-user@0..10-row0 inspect@29..36-row1")
    | else |> std/io:print.ln("RED LOWERING-ARM-BASE-CONTROL base-schedule-regressed")
