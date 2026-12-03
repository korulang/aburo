// scratch probe — multi-item parse/lowering evidence for the single-run design
std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/parse_api
import aburo/lowering
import std/io

aburo/parse_api:parse(source: "capture(one) {\n    floor: 0\n}\n\ncapture(two) {\n    floor: 0\n}\n\nproduce-a()\n| done x |> print-int(value: 1)\n\nproduce-b()\n| done y |> print-int(value: one.floor): f |> print-int(value: 2)", mode: 0): p
|> std/io:print.ln("parse verdict={{ p.verdict:d }} items={{ p.itemcount:d }} invcount={{ p.invocationcount:d }} armcount={{ p.armcount:d }} capcount={{ p.capcount:d }}")

aburo/lowering:lower(source: "capture(one) {\n    floor: 0\n}\n\ncapture(two) {\n    floor: 0\n}\n\nproduce-a()\n| done x |> print-int(value: 1)\n\nproduce-b()\n| done y |> print-int(value: one.floor): f |> print-int(value: 2)", mode: 0): l
|> std/io:print.ln("lowering nodecount={{ l.nodecount:d }} refusals={{ l.refusalcount:d }}")

aburo/lowering:lower(source: "capture(one) {\n    floor: 0\n}\n\ncapture(two) {\n    floor: 0\n}\n\nproduce-a()\n| done x |> print-int(value: 1)\n\nproduce-b()\n| done y |> print-int(value: one.floor): f |> print-int(value: 2)", mode: 0): l2
|> for(0..@as(usize, @intCast(l2.nodecount)))
    ! each ui |> std/io:print.ln("node row={{ ui:d }} item={{ l2.nodeitems[ui]:d }} step={{ l2.nodesteps[ui]:d }} arm={{ l2.nodearms[ui]:d }} edgefrom={{ l2.nodeedgefrom[ui]:d }}")
