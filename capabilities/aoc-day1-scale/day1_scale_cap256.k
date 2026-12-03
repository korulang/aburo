// AOC-DAY1-SCALE — measurement harness oracle. L14 day1-source verbatim
// except the store capacity parameter (256 here). Diagnostics unconditional.
//~ run

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    hostcap: {{ ENTRY }}
}

import aburo/driver
import aburo/lowering
import hostcap/file_lines_day1
import hostcap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day1-scale") {
    hostcap.file_lines_day1:file-lines -> file-lines
    hostcap.print_int:print-int -> print-int
}

tor day1-source { } -> string
day1-source -> "store(freqs, capacity: 256) {\n    id: i64\n    count: i64\n}\n\ncapture(scan) {\n    hit: 0\n    prev: 0\n}\n\ncapture(best) {\n    first_id: 0\n    first_count: 0\n    second_id: 0\n    second_count: 0\n    third_id: 0\n    third_count: 0\n    product: 0\n}\n\nfile-lines()\n! line l |> for(0..freqs.count)\n    ! each i |> switch()\n        | [freqs[i].id == l] |> stored {\n            freqs[i].count: freqs[i].count + 1\n        } |> captured {\n            scan.hit: scan.hit + 1\n        }\n    | done |> switch()\n        | [scan.hit > scan.prev] |> captured {\n            scan.prev: scan.hit\n        }\n        | default |> insert(freqs) {\n            id: l\n            count: 1\n        }\n| done n |> for(0..freqs.count)\n    ! each i |> switch()\n        | [freqs[i].count > best.first_count] |> captured {\n            best.third_id: best.second_id\n            best.third_count: best.second_count\n            best.second_id: best.first_id\n            best.second_count: best.first_count\n            best.first_id: freqs[i].id\n            best.first_count: freqs[i].count\n            best.product: freqs[i].id * best.first_id * best.second_id\n        }\n        | [freqs[i].count > best.second_count] |> captured {\n            best.third_id: best.second_id\n            best.third_count: best.second_count\n            best.second_id: freqs[i].id\n            best.second_count: freqs[i].count\n            best.product: best.first_id * freqs[i].id * best.second_id\n        }\n        | [freqs[i].count > best.third_count] |> captured {\n            best.third_id: freqs[i].id\n            best.third_count: freqs[i].count\n            best.product: best.first_id * best.second_id * freqs[i].id\n        }\n    | done |> print-int(value: best.product)\n| failed f |> print-int(value: f)"

day1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day1-scale"): r
|> std/io:print.ln("DIAG complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} exprs={{ l.exprcount:d }}")
