// AOC-DAY1-L14 — red-first end-to-end native vertical oracle. The checked-in
// public 21-line Dusty Shed sample streams through the generic file-lines
// host capability; every frequency-table, scan, top-three selection, and
// multiplication step below is Aburo source text in the driver program. The
// host fixture owns only cwd file reading, decimal decoding, and plain-int
// line delivery; print-int owns only host-visible decimal output.
//
// Puzzle arithmetic pinned from aoc2026/shell/caps.kz: choose the three most
// frequent container IDs and multiply those IDs, not their frequencies. For
// the sample the frequency order is 57×6, 43×5, 76×4, so the oracle product
// is 57*43*76 == 186276. A frequency product would be 120 and is not the
// puzzle contract.
//
// Expected host-visible stdout contains exactly one puzzle output line,
// 186276, emitted by print-int. The in-band PASS line deliberately avoids
// that decimal substring so the first pin cannot be oracle noise.
//~ run
//~ expect: 186276
//~ expect: PASS L14-001 native-file-lines-frequency-top-three-print complete no-eval-or-driver-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    hostcap: {{ ENTRY }}
}

import aburo/driver
import hostcap/file_lines_day1
import hostcap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day1-l14-native") {
    hostcap.file_lines_day1:file-lines -> file-lines
    hostcap.print_int:print-int -> print-int
}

// Aburo program under test. Spellings are exactly the provisional-steelman
// capture/switch/for/store spellings in SPELLING-PROPOSALS.md. The frequency
// scan avoids a per-line reset write block: hit_id/hit_index are persistent
// evidence for the unique ID row they name; a repeated ID necessarily names
// the same row, while a never-seen ID cannot equal the incoming line payload.
tor day1-source { } -> string
day1-source -> "store(freqs, capacity: 21) {\n    id: i64\n    count: i64\n}\n\ncapture(scan) {\n    hit_id: -1\n    hit_index: -1\n}\n\ncapture(best) {\n    first_id: 0\n    first_count: -1\n    second_id: 0\n    second_count: -1\n    third_id: 0\n    third_count: -1\n    product: 0\n}\n\nfile-lines()\n! line l |> for(0..freqs.count)\n    ! each i |> switch()\n        | [freqs[i].id == l] |> captured {\n            scan.hit_id: l\n            scan.hit_index: i\n        }\n    | done |> switch()\n        | [scan.hit_id == l] |> stored {\n            freqs[scan.hit_index].count: freqs[scan.hit_index].count + 1\n        }\n        | default |> insert(freqs) {\n            id: l\n            count: 1\n        }\n| done n |> for(0..freqs.count)\n    ! each i |> switch()\n        | [freqs[i].count > best.first_count] |> captured {\n            best.third_id: best.second_id\n            best.third_count: best.second_count\n            best.second_id: best.first_id\n            best.second_count: best.first_count\n            best.first_id: freqs[i].id\n            best.first_count: freqs[i].count\n            best.product: freqs[i].id * best.first_id * best.second_id\n        }\n        | [freqs[i].count > best.second_count] |> captured {\n            best.third_id: best.second_id\n            best.third_count: best.second_count\n            best.second_id: freqs[i].id\n            best.second_count: freqs[i].count\n            best.product: best.first_id * freqs[i].id * best.second_id\n        }\n        | [freqs[i].count > best.third_count] |> captured {\n            best.third_id: freqs[i].id\n            best.third_count: freqs[i].count\n            best.product: best.first_id * best.second_id * freqs[i].id\n        }\n    | done |> print-int(value: best.product)\n| failed f |> print-int(value: f)"

aburo/driver:run(source: day1-source(), scope: "aoc-day1-l14-native"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L14-001 native-file-lines-frequency-top-three-print complete no-eval-or-driver-failure")
    | else |> std/io:print.ln("RED L14-001 driver-parse-eval-or-completion-failure complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} driverf={{ r.driverfailurecount:d }} inv={{ r.invocationcount:d }}")
