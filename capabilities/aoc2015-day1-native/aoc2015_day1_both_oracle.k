// AOC2015-DAY1-NATIVE — both-parts vertical oracle. The checked-in Koru
// regression inputs are measured sample corpora, not the thousands-byte
// personal puzzle input: part one is `(()(()(` plus LF, and part two is two
// independent one-line examples, `)` and `()())`. The part-two Koru oracle is
// line-oriented and expects positions 1 and 5. This lane therefore runs three
// honest sample streams instead of pretending the files are one shared real
// input. The byte fixture owns only file reading, sample-record framing, and
// plain integer byte delivery. Every paren-to-floor decision, position count,
// negative-floor comparison, conditional first-write, and answer selection is
// Aburo source text.
//
// The part-two continuous stream also begins with `)` and crosses negative
// repeatedly after newline framing is removed, so correct write-once behavior
// keeps position 1; overwrite behavior would move it later. The selected
// second sample stream `()())` pins the second checked-in answer 5.
//
// Terminal composition history, corrected 2026-12-04 in the
// chain-step-ownership lane. The limitation previously documented here — "a
// chained two-step terminal print hits the contract-derivation refusal seam,
// the tail invocation treated as an armless producer" — was a misdiagnosis of
// the seam. Measured in this lane: parse already owns every arm-body chain
// step to its arm (invocationarms rows correct), lowering edges in-arm
// continuations correctly, and the evaluator already schedules them. What
// actually refused the unbound shape `print-int(...) |> print-int(...)`
// before invocation — surfacing downstream as driver class 23 only because
// the composition-refused item leaves an empty schedule, so the terminal arm
// finds no armless producer row at all — is the pinned unbound-chain
// composition refusal: a produced value crossing a pipe must have its
// disposition named explicitly (SPEC §3; LOWER-006 doctrine). The honest
// spelling names the disposition — `print-int(value: day.pos): x |>
// print-int(value: day.floor)` — and that chained terminal composition is
// pinned green end-to-end in run two below, which prints the part-two
// position answer and then the continuous-stream floor evidence (-2) through one chained
// terminal composition.
//
// Why separate driver runs remain necessary (measured, not assumed): a
// single-run vertical with three sibling producer items was built in this
// lane. The first item completed and printed its answer correctly, then the
// driver refused with lane-internal class 5 (uncorrelated envelope evidence)
// the moment the second producer's deliveries entered admission: the
// streaming driver's delivery-correlation evidence is keyed to one producing
// invocation at a time, so concurrent sibling producers in one run are an
// unsupported topology today. That is the next seam down, documented loudly
// here rather than routed around silently.
//~ run
//~ expect: 3
//~ expect: 1
//~ expect: -2
//~ expect: 5
//~ expect: PASS DAYONE-PARTONE native-byte-stream-floor terminal-print complete no-eval-or-driver-failure
//~ expect: PASS DAYONE-PARTTWO native-byte-stream-first-negative-write-once chained-terminal-composition complete no-eval-or-driver-failure
//~ expect: PASS DAYONE-PARTTWO-SECOND native-byte-stream-second-sample-position terminal-print complete no-eval-or-driver-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    effectfixture: {{ ENTRY }}/../effect-fixtures
    hostcap: {{ ENTRY }}
}

import aburo/driver
import effectfixture/input_bytes_aoc2015_day1
import hostcap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc2015-day1-native") {
    effectfixture.input_bytes_aoc2015_day1:input-bytes-part1 -> input-bytes-part1
    effectfixture.input_bytes_aoc2015_day1:input-bytes-part2 -> input-bytes-part2
    effectfixture.input_bytes_aoc2015_day1:input-bytes-part2-second -> input-bytes-part2-second
    hostcap.print_int:print-int -> print-int
}

aburo/driver:run(source: "capture(day) {\n    floor: 0\n    pos: 0\n    found: 0\n    index: 0\n}\n\ninput-bytes-part1()\n! byte b |> for(0..1)\n    ! each i |> switch()\n        | [b == 40] |> captured {\n            day.index: day.index + 1\n            day.floor: day.floor + 1\n        }\n        | [b == 41] |> captured {\n            day.index: day.index + 1\n            day.floor: day.floor - 1\n        }\n    | done |> switch()\n        | [0 > (1 - day.found) * day.floor] |> captured {\n            day.pos: day.index\n            day.found: 1\n        }\n| done n |> print-int(value: day.floor)", scope: "aoc2015-day1-native"): r1
|> if(r1.complete == 1 and r1.parseverdict == 0 and r1.evalfailurecount == 0 and r1.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS DAYONE-PARTONE native-byte-stream-floor terminal-print complete no-eval-or-driver-failure")
    | else |> std/io:print.ln("RED DAYONE-PARTONE driver-evidence complete={{ r1.complete:d }} parse={{ r1.parseverdict:d }} evalf={{ r1.evalfailurecount:d }} evalc0={{ r1.evalfailureclasses[0]:d }} evaln0={{ r1.evalfailurenodes[0]:d }} driverf={{ r1.driverfailurecount:d }} driverc0={{ r1.driverfailureclasses[0]:d }} inv={{ r1.invocationcount:d }}")

aburo/driver:run(source: "capture(day) {\n    floor: 0\n    pos: 0\n    found: 0\n    index: 0\n}\n\ninput-bytes-part2()\n! byte b |> for(0..1)\n    ! each i |> switch()\n        | [b == 40] |> captured {\n            day.index: day.index + 1\n            day.floor: day.floor + 1\n        }\n        | [b == 41] |> captured {\n            day.index: day.index + 1\n            day.floor: day.floor - 1\n        }\n    | done |> switch()\n        | [0 > (1 - day.found) * day.floor] |> captured {\n            day.pos: day.index\n            day.found: 1\n        }\n| done n |> print-int(value: day.pos): x |> print-int(value: day.floor)", scope: "aoc2015-day1-native"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS DAYONE-PARTTWO native-byte-stream-first-negative-write-once chained-terminal-composition complete no-eval-or-driver-failure")
    | else |> std/io:print.ln("RED DAYONE-PARTTWO driver-evidence complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evalc0={{ r2.evalfailureclasses[0]:d }} evaln0={{ r2.evalfailurenodes[0]:d }} driverf={{ r2.driverfailurecount:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }}")

aburo/driver:run(source: "capture(day) {\n    floor: 0\n    pos: 0\n    found: 0\n    index: 0\n}\n\ninput-bytes-part2-second()\n! byte b |> for(0..1)\n    ! each i |> switch()\n        | [b == 40] |> captured {\n            day.index: day.index + 1\n            day.floor: day.floor + 1\n        }\n        | [b == 41] |> captured {\n            day.index: day.index + 1\n            day.floor: day.floor - 1\n        }\n    | done |> switch()\n        | [0 > (1 - day.found) * day.floor] |> captured {\n            day.pos: day.index\n            day.found: 1\n        }\n| done n |> print-int(value: day.pos)", scope: "aoc2015-day1-native"): r3
|> if(r3.complete == 1 and r3.parseverdict == 0 and r3.evalfailurecount == 0 and r3.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS DAYONE-PARTTWO-SECOND native-byte-stream-second-sample-position terminal-print complete no-eval-or-driver-failure")
    | else |> std/io:print.ln("RED DAYONE-PARTTWO-SECOND driver-evidence complete={{ r3.complete:d }} parse={{ r3.parseverdict:d }} evalf={{ r3.evalfailurecount:d }} evalc0={{ r3.evalfailureclasses[0]:d }} evaln0={{ r3.evalfailurenodes[0]:d }} driverf={{ r3.driverfailurecount:d }} driverc0={{ r3.driverfailureclasses[0]:d }} inv={{ r3.invocationcount:d }}")
