// AOC2015-DAY1-NATIVE — red-first both-parts vertical oracle. The checked-in
// Koru regression inputs are measured sample corpora, not the thousands-byte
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
// Terminal composition uses one print-int per driver run because a chained
// two-step terminal print hit the existing contract-derivation refusal seam
// in this lane: the tail invocation is treated as an armless producer and the
// terminal arm no longer joins the producing byte capability. That is a lane
// limitation being reported honestly, not puzzle logic. The three runs share
// the same capture-only scan core; terminal selection differs only by which
// already-computed capture field is printed.
//~ run
//~ expect: 3
//~ expect: 1
//~ expect: 5
//~ expect: PASS DAYONE-PARTONE native-byte-stream-floor terminal-print complete no-eval-or-driver-failure
//~ expect: PASS DAYONE-PARTTWO native-byte-stream-first-negative-write-once terminal-print complete no-eval-or-driver-failure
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

aburo/driver:run(source: "capture(day) {\n    floor: 0\n    pos: 0\n    found: 0\n    index: 0\n}\n\ninput-bytes-part2()\n! byte b |> for(0..1)\n    ! each i |> switch()\n        | [b == 40] |> captured {\n            day.index: day.index + 1\n            day.floor: day.floor + 1\n        }\n        | [b == 41] |> captured {\n            day.index: day.index + 1\n            day.floor: day.floor - 1\n        }\n    | done |> switch()\n        | [0 > (1 - day.found) * day.floor] |> captured {\n            day.pos: day.index\n            day.found: 1\n        }\n| done n |> print-int(value: day.pos)", scope: "aoc2015-day1-native"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS DAYONE-PARTTWO native-byte-stream-first-negative-write-once terminal-print complete no-eval-or-driver-failure")
    | else |> std/io:print.ln("RED DAYONE-PARTTWO driver-evidence complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evalc0={{ r2.evalfailureclasses[0]:d }} evaln0={{ r2.evalfailurenodes[0]:d }} driverf={{ r2.driverfailurecount:d }} driverc0={{ r2.driverfailureclasses[0]:d }} inv={{ r2.invocationcount:d }}")

aburo/driver:run(source: "capture(day) {\n    floor: 0\n    pos: 0\n    found: 0\n    index: 0\n}\n\ninput-bytes-part2-second()\n! byte b |> for(0..1)\n    ! each i |> switch()\n        | [b == 40] |> captured {\n            day.index: day.index + 1\n            day.floor: day.floor + 1\n        }\n        | [b == 41] |> captured {\n            day.index: day.index + 1\n            day.floor: day.floor - 1\n        }\n    | done |> switch()\n        | [0 > (1 - day.found) * day.floor] |> captured {\n            day.pos: day.index\n            day.found: 1\n        }\n| done n |> print-int(value: day.pos)", scope: "aoc2015-day1-native"): r3
|> if(r3.complete == 1 and r3.parseverdict == 0 and r3.evalfailurecount == 0 and r3.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS DAYONE-PARTTWO-SECOND native-byte-stream-second-sample-position terminal-print complete no-eval-or-driver-failure")
    | else |> std/io:print.ln("RED DAYONE-PARTTWO-SECOND driver-evidence complete={{ r3.complete:d }} parse={{ r3.parseverdict:d }} evalf={{ r3.evalfailurecount:d }} evalc0={{ r3.evalfailureclasses[0]:d }} evaln0={{ r3.evalfailurenodes[0]:d }} driverf={{ r3.driverfailurecount:d }} driverc0={{ r3.driverfailureclasses[0]:d }} inv={{ r3.invocationcount:d }}")
