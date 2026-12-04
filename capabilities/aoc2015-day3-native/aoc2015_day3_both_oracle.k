// AOC2015-DAY3-NATIVE — both-parts vertical oracle, red-first. The checked-in
// Koru regression inputs are measured sample corpora, not the multi-thousand-byte
// personal puzzle input. Part one's file is exactly three independent walks
// (`>`, `^>v<`, `^v^v^v^v^v`) with pinned counts 2, 4, 2; part two's file is
// exactly three independent walks (`^v`, `^>v<`, `^v^v^v^v^v`) with pinned
// counts 3, 3, 11. Because the reference contract is per-line independence and
// the two first sample lines differ, one continuous byte stream cannot honestly
// represent both checked-in part files. This oracle therefore runs six isolated
// sample streams in one host executable. Each driver run gets a fresh store and
// position captures; ordering below is part one's three pinned answers followed
// by part two's three pinned answers.
//
// The byte fixture owns only file reading, sample-record framing, and plain-int
// direction-byte delivery. Every direction-to-delta calculation, coordinate
// packing, alternating-actor parity selection, visited-row membership scan,
// upsert-if-absent decision, origin materialization, and terminal count is
// Aburo source text. print-int owns only decimal host-visible output.
//
// Coordinate keys use the reference-mechanics-neutral packing
// (x + 10000) * 100000 + (y + 10000), enough for these measured samples and
// documented here as sample-lane evidence rather than an unbounded-input claim.
// Direction arithmetic is also Aburo logic: integer division separates the
// horizontal bytes 60/62 from vertical bytes 94/118, horizontal delta is
// b - 61, and vertical delta is (106 - b) / 12.
//
// Origin materialization: the origin is logically occupied before the first
// move. Aburo program order defers its physical row until the stream terminal,
// while the move scan treats the origin key as already-member so a returning
// walk never inserts a duplicate. The terminal insertion then makes the logical
// initial house physically counted, so the answer printed is honestly
// store.count after that insertion rather than count plus a hardcoded offset.
//~ run
//~ expect: 2
//~ expect: 4
//~ expect: 2
//~ expect: 3
//~ expect: 3
//~ expect: 11
//~ expect: PASS DAYTHREE-PARTONE-LINE0 native-byte-stream-distinct-houses terminal-store-count complete-no-failure
//~ expect: PASS DAYTHREE-PARTONE-LINE1 native-byte-stream-distinct-houses terminal-store-count complete-no-failure
//~ expect: PASS DAYTHREE-PARTONE-LINE2 native-byte-stream-distinct-houses terminal-store-count complete-no-failure
//~ expect: PASS DAYTHREE-PARTTWO-LINE0 native-byte-stream-alternating-actors terminal-store-count complete-no-failure
//~ expect: PASS DAYTHREE-PARTTWO-LINE1 native-byte-stream-alternating-actors terminal-store-count complete-no-failure
//~ expect: PASS DAYTHREE-PARTTWO-LINE2 native-byte-stream-alternating-actors terminal-store-count complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    hostcap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc2015-day1-native
}

import aburo/driver
import hostcap/input_bytes_aoc2015_day3
import day1cap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc2015-day3-native") {
    hostcap.input_bytes_aoc2015_day3:input-bytes-p1-line0 -> input-bytes-p1-line0
    hostcap.input_bytes_aoc2015_day3:input-bytes-p1-line1 -> input-bytes-p1-line1
    hostcap.input_bytes_aoc2015_day3:input-bytes-p1-line2 -> input-bytes-p1-line2
    hostcap.input_bytes_aoc2015_day3:input-bytes-p2-line0 -> input-bytes-p2-line0
    hostcap.input_bytes_aoc2015_day3:input-bytes-p2-line1 -> input-bytes-p2-line1
    hostcap.input_bytes_aoc2015_day3:input-bytes-p2-line2 -> input-bytes-p2-line2
    day1cap.print_int:print-int -> print-int
}

tor day3-source-p1l0 { } -> string
day3-source-p1l0 -> "store(visited, capacity: 32) {\n    key: i64\n}\n\ncapture(pos) {\n    x: 0\n    y: 0\n    key: 0\n}\n\ncapture(scan) {\n    hit: 0\n    prev: 0\n}\n\ninput-bytes-p1-line0()\n! byte b |> for(0..visited.count + 1)\n    ! each i |> switch()\n        | [i == 0] |> captured {\n            pos.x: pos.x + (b - 61) * (1 - b / 64)\n            pos.y: pos.y + ((106 - b) / 12) * (b / 64)\n        } |> captured {\n            pos.key: (pos.x + 10000) * 100000 + (pos.y + 10000)\n        }\n        | [visited[i - 1].key == pos.key] |> captured {\n            scan.hit: scan.hit + 1\n        }\n    | done |> switch()\n        | [pos.key == 1000010000] |> captured {\n            scan.prev: scan.hit\n        }\n        | [scan.hit > scan.prev] |> captured {\n            scan.prev: scan.hit\n        }\n        | default |> insert(visited) {\n            key: pos.key\n        }\n| done n |> for(0..1)\n    ! each z |> switch()\n        | default |> insert(visited) {\n            key: 1000010000\n        }\n    | done |> print-int(value: visited.count)\n| failed f |> print-int(value: f)"

tor day3-source-p1l1 { } -> string
day3-source-p1l1 -> "store(visited, capacity: 32) {\n    key: i64\n}\n\ncapture(pos) {\n    x: 0\n    y: 0\n    key: 0\n}\n\ncapture(scan) {\n    hit: 0\n    prev: 0\n}\n\ninput-bytes-p1-line1()\n! byte b |> for(0..visited.count + 1)\n    ! each i |> switch()\n        | [i == 0] |> captured {\n            pos.x: pos.x + (b - 61) * (1 - b / 64)\n            pos.y: pos.y + ((106 - b) / 12) * (b / 64)\n        } |> captured {\n            pos.key: (pos.x + 10000) * 100000 + (pos.y + 10000)\n        }\n        | [visited[i - 1].key == pos.key] |> captured {\n            scan.hit: scan.hit + 1\n        }\n    | done |> switch()\n        | [pos.key == 1000010000] |> captured {\n            scan.prev: scan.hit\n        }\n        | [scan.hit > scan.prev] |> captured {\n            scan.prev: scan.hit\n        }\n        | default |> insert(visited) {\n            key: pos.key\n        }\n| done n |> for(0..1)\n    ! each z |> switch()\n        | default |> insert(visited) {\n            key: 1000010000\n        }\n    | done |> print-int(value: visited.count)\n| failed f |> print-int(value: f)"

tor day3-source-p1l2 { } -> string
day3-source-p1l2 -> "store(visited, capacity: 32) {\n    key: i64\n}\n\ncapture(pos) {\n    x: 0\n    y: 0\n    key: 0\n}\n\ncapture(scan) {\n    hit: 0\n    prev: 0\n}\n\ninput-bytes-p1-line2()\n! byte b |> for(0..visited.count + 1)\n    ! each i |> switch()\n        | [i == 0] |> captured {\n            pos.x: pos.x + (b - 61) * (1 - b / 64)\n            pos.y: pos.y + ((106 - b) / 12) * (b / 64)\n        } |> captured {\n            pos.key: (pos.x + 10000) * 100000 + (pos.y + 10000)\n        }\n        | [visited[i - 1].key == pos.key] |> captured {\n            scan.hit: scan.hit + 1\n        }\n    | done |> switch()\n        | [pos.key == 1000010000] |> captured {\n            scan.prev: scan.hit\n        }\n        | [scan.hit > scan.prev] |> captured {\n            scan.prev: scan.hit\n        }\n        | default |> insert(visited) {\n            key: pos.key\n        }\n| done n |> for(0..1)\n    ! each z |> switch()\n        | default |> insert(visited) {\n            key: 1000010000\n        }\n    | done |> print-int(value: visited.count)\n| failed f |> print-int(value: f)"

tor day3-source-p2l0 { } -> string
day3-source-p2l0 -> "store(visited, capacity: 32) {\n    key: i64\n}\n\ncapture(pos) {\n    sx: 0\n    sy: 0\n    rx: 0\n    ry: 0\n    t: 0\n    p: 0\n    ax: 0\n    ay: 0\n    key: 0\n}\n\ncapture(scan) {\n    hit: 0\n    prev: 0\n}\n\ninput-bytes-p2-line0()\n! byte b |> for(0..visited.count + 1)\n    ! each i |> switch()\n        | [i == 0] |> captured {\n            pos.p: pos.t % 2\n        } |> captured {\n            pos.sx: pos.sx + (b - 61) * (1 - b / 64) * (1 - pos.p)\n            pos.sy: pos.sy + ((106 - b) / 12) * (b / 64) * (1 - pos.p)\n            pos.rx: pos.rx + (b - 61) * (1 - b / 64) * pos.p\n            pos.ry: pos.ry + ((106 - b) / 12) * (b / 64) * pos.p\n            pos.t: pos.t + 1\n        } |> captured {\n            pos.ax: pos.sx * (1 - pos.p) + pos.rx * pos.p\n            pos.ay: pos.sy * (1 - pos.p) + pos.ry * pos.p\n        } |> captured {\n            pos.key: (pos.ax + 10000) * 100000 + (pos.ay + 10000)\n        }\n        | [visited[i - 1].key == pos.key] |> captured {\n            scan.hit: scan.hit + 1\n        }\n    | done |> switch()\n        | [pos.key == 1000010000] |> captured {\n            scan.prev: scan.hit\n        }\n        | [scan.hit > scan.prev] |> captured {\n            scan.prev: scan.hit\n        }\n        | default |> insert(visited) {\n            key: pos.key\n        }\n| done n |> for(0..1)\n    ! each z |> switch()\n        | default |> insert(visited) {\n            key: 1000010000\n        }\n    | done |> print-int(value: visited.count)\n| failed f |> print-int(value: f)"

tor day3-source-p2l1 { } -> string
day3-source-p2l1 -> "store(visited, capacity: 32) {\n    key: i64\n}\n\ncapture(pos) {\n    sx: 0\n    sy: 0\n    rx: 0\n    ry: 0\n    t: 0\n    p: 0\n    ax: 0\n    ay: 0\n    key: 0\n}\n\ncapture(scan) {\n    hit: 0\n    prev: 0\n}\n\ninput-bytes-p2-line1()\n! byte b |> for(0..visited.count + 1)\n    ! each i |> switch()\n        | [i == 0] |> captured {\n            pos.p: pos.t % 2\n        } |> captured {\n            pos.sx: pos.sx + (b - 61) * (1 - b / 64) * (1 - pos.p)\n            pos.sy: pos.sy + ((106 - b) / 12) * (b / 64) * (1 - pos.p)\n            pos.rx: pos.rx + (b - 61) * (1 - b / 64) * pos.p\n            pos.ry: pos.ry + ((106 - b) / 12) * (b / 64) * pos.p\n            pos.t: pos.t + 1\n        } |> captured {\n            pos.ax: pos.sx * (1 - pos.p) + pos.rx * pos.p\n            pos.ay: pos.sy * (1 - pos.p) + pos.ry * pos.p\n        } |> captured {\n            pos.key: (pos.ax + 10000) * 100000 + (pos.ay + 10000)\n        }\n        | [visited[i - 1].key == pos.key] |> captured {\n            scan.hit: scan.hit + 1\n        }\n    | done |> switch()\n        | [pos.key == 1000010000] |> captured {\n            scan.prev: scan.hit\n        }\n        | [scan.hit > scan.prev] |> captured {\n            scan.prev: scan.hit\n        }\n        | default |> insert(visited) {\n            key: pos.key\n        }\n| done n |> for(0..1)\n    ! each z |> switch()\n        | default |> insert(visited) {\n            key: 1000010000\n        }\n    | done |> print-int(value: visited.count)\n| failed f |> print-int(value: f)"

tor day3-source-p2l2 { } -> string
day3-source-p2l2 -> "store(visited, capacity: 32) {\n    key: i64\n}\n\ncapture(pos) {\n    sx: 0\n    sy: 0\n    rx: 0\n    ry: 0\n    t: 0\n    p: 0\n    ax: 0\n    ay: 0\n    key: 0\n}\n\ncapture(scan) {\n    hit: 0\n    prev: 0\n}\n\ninput-bytes-p2-line2()\n! byte b |> for(0..visited.count + 1)\n    ! each i |> switch()\n        | [i == 0] |> captured {\n            pos.p: pos.t % 2\n        } |> captured {\n            pos.sx: pos.sx + (b - 61) * (1 - b / 64) * (1 - pos.p)\n            pos.sy: pos.sy + ((106 - b) / 12) * (b / 64) * (1 - pos.p)\n            pos.rx: pos.rx + (b - 61) * (1 - b / 64) * pos.p\n            pos.ry: pos.ry + ((106 - b) / 12) * (b / 64) * pos.p\n            pos.t: pos.t + 1\n        } |> captured {\n            pos.ax: pos.sx * (1 - pos.p) + pos.rx * pos.p\n            pos.ay: pos.sy * (1 - pos.p) + pos.ry * pos.p\n        } |> captured {\n            pos.key: (pos.ax + 10000) * 100000 + (pos.ay + 10000)\n        }\n        | [visited[i - 1].key == pos.key] |> captured {\n            scan.hit: scan.hit + 1\n        }\n    | done |> switch()\n        | [pos.key == 1000010000] |> captured {\n            scan.prev: scan.hit\n        }\n        | [scan.hit > scan.prev] |> captured {\n            scan.prev: scan.hit\n        }\n        | default |> insert(visited) {\n            key: pos.key\n        }\n| done n |> for(0..1)\n    ! each z |> switch()\n        | default |> insert(visited) {\n            key: 1000010000\n        }\n    | done |> print-int(value: visited.count)\n| failed f |> print-int(value: f)"

day3-source-p1l0(): src10
|> aburo/driver:run(source: src10, scope: "aoc2015-day3-native"): r10
|> if(r10.complete == 1 and r10.parseverdict == 0 and r10.evalfailurecount == 0 and r10.driverfailurecount == 0 and r10.receiptplainints[1] == 2)
    | then |> std/io:print.ln("PASS DAYTHREE-PARTONE-LINE0 native-byte-stream-distinct-houses terminal-store-count complete-no-failure")
    | else |> std/io:print.ln("RED DAYTHREE-PARTONE-LINE0 driver-evidence complete={{ r10.complete:d }} parse={{ r10.parseverdict:d }} evalf={{ r10.evalfailurecount:d }} evalc0={{ r10.evalfailureclasses[0]:d }} evaln0={{ r10.evalfailurenodes[0]:d }} driverf={{ r10.driverfailurecount:d }} driverc0={{ r10.driverfailureclasses[0]:d }} inv={{ r10.invocationcount:d }} receipt={{ r10.receiptplainints[1]:d }} nodes={{ r10.loweringnodecount:d }}")

day3-source-p1l1(): src11
|> aburo/driver:run(source: src11, scope: "aoc2015-day3-native"): r11
|> if(r11.complete == 1 and r11.parseverdict == 0 and r11.evalfailurecount == 0 and r11.driverfailurecount == 0 and r11.receiptplainints[1] == 4)
    | then |> std/io:print.ln("PASS DAYTHREE-PARTONE-LINE1 native-byte-stream-distinct-houses terminal-store-count complete-no-failure")
    | else |> std/io:print.ln("RED DAYTHREE-PARTONE-LINE1 driver-evidence complete={{ r11.complete:d }} parse={{ r11.parseverdict:d }} evalf={{ r11.evalfailurecount:d }} evalc0={{ r11.evalfailureclasses[0]:d }} evaln0={{ r11.evalfailurenodes[0]:d }} driverf={{ r11.driverfailurecount:d }} driverc0={{ r11.driverfailureclasses[0]:d }} inv={{ r11.invocationcount:d }} receipt={{ r11.receiptplainints[1]:d }} nodes={{ r11.loweringnodecount:d }}")

day3-source-p1l2(): src12
|> aburo/driver:run(source: src12, scope: "aoc2015-day3-native"): r12
|> if(r12.complete == 1 and r12.parseverdict == 0 and r12.evalfailurecount == 0 and r12.driverfailurecount == 0 and r12.receiptplainints[1] == 2)
    | then |> std/io:print.ln("PASS DAYTHREE-PARTONE-LINE2 native-byte-stream-distinct-houses terminal-store-count complete-no-failure")
    | else |> std/io:print.ln("RED DAYTHREE-PARTONE-LINE2 driver-evidence complete={{ r12.complete:d }} parse={{ r12.parseverdict:d }} evalf={{ r12.evalfailurecount:d }} evalc0={{ r12.evalfailureclasses[0]:d }} evaln0={{ r12.evalfailurenodes[0]:d }} driverf={{ r12.driverfailurecount:d }} driverc0={{ r12.driverfailureclasses[0]:d }} inv={{ r12.invocationcount:d }} receipt={{ r12.receiptplainints[1]:d }} nodes={{ r12.loweringnodecount:d }}")

day3-source-p2l0(): src20
|> aburo/driver:run(source: src20, scope: "aoc2015-day3-native"): r20
|> if(r20.complete == 1 and r20.parseverdict == 0 and r20.evalfailurecount == 0 and r20.driverfailurecount == 0 and r20.receiptplainints[1] == 3)
    | then |> std/io:print.ln("PASS DAYTHREE-PARTTWO-LINE0 native-byte-stream-alternating-actors terminal-store-count complete-no-failure")
    | else |> std/io:print.ln("RED DAYTHREE-PARTTWO-LINE0 driver-evidence complete={{ r20.complete:d }} parse={{ r20.parseverdict:d }} evalf={{ r20.evalfailurecount:d }} evalc0={{ r20.evalfailureclasses[0]:d }} evaln0={{ r20.evalfailurenodes[0]:d }} driverf={{ r20.driverfailurecount:d }} driverc0={{ r20.driverfailureclasses[0]:d }} inv={{ r20.invocationcount:d }} receipt={{ r20.receiptplainints[1]:d }} nodes={{ r20.loweringnodecount:d }}")

day3-source-p2l1(): src21
|> aburo/driver:run(source: src21, scope: "aoc2015-day3-native"): r21
|> if(r21.complete == 1 and r21.parseverdict == 0 and r21.evalfailurecount == 0 and r21.driverfailurecount == 0 and r21.receiptplainints[1] == 3)
    | then |> std/io:print.ln("PASS DAYTHREE-PARTTWO-LINE1 native-byte-stream-alternating-actors terminal-store-count complete-no-failure")
    | else |> std/io:print.ln("RED DAYTHREE-PARTTWO-LINE1 driver-evidence complete={{ r21.complete:d }} parse={{ r21.parseverdict:d }} evalf={{ r21.evalfailurecount:d }} evalc0={{ r21.evalfailureclasses[0]:d }} evaln0={{ r21.evalfailurenodes[0]:d }} driverf={{ r21.driverfailurecount:d }} driverc0={{ r21.driverfailureclasses[0]:d }} inv={{ r21.invocationcount:d }} receipt={{ r21.receiptplainints[1]:d }} nodes={{ r21.loweringnodecount:d }}")

day3-source-p2l2(): src22
|> aburo/driver:run(source: src22, scope: "aoc2015-day3-native"): r22
|> if(r22.complete == 1 and r22.parseverdict == 0 and r22.evalfailurecount == 0 and r22.driverfailurecount == 0 and r22.receiptplainints[1] == 11)
    | then |> std/io:print.ln("PASS DAYTHREE-PARTTWO-LINE2 native-byte-stream-alternating-actors terminal-store-count complete-no-failure")
    | else |> std/io:print.ln("RED DAYTHREE-PARTTWO-LINE2 driver-evidence complete={{ r22.complete:d }} parse={{ r22.parseverdict:d }} evalf={{ r22.evalfailurecount:d }} evalc0={{ r22.evalfailureclasses[0]:d }} evaln0={{ r22.evalfailurenodes[0]:d }} driverf={{ r22.driverfailurecount:d }} driverc0={{ r22.driverfailureclasses[0]:d }} inv={{ r22.invocationcount:d }} receipt={{ r22.receiptplainints[1]:d }} nodes={{ r22.loweringnodecount:d }}")
