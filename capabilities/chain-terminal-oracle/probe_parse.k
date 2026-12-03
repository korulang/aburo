// scratch probe — dump parse/lowering ownership rows for the chained terminal source
std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/parse_api
import aburo/lowering
import std/io

aburo/parse_api:parse(source: "trivial-produce()\n| done n |> print-int(value: n) |> print-int(value: 99)", mode: 0): p
|> std/io:print.ln("parse verdict={{ p.verdict:d }} invcount={{ p.invocationcount:d }} armcount={{ p.armcount:d }}")

aburo/parse_api:parse(source: "trivial-produce()\n| done n |> print-int(value: n) |> print-int(value: 99)", mode: 0): p2
|> for(0..@as(usize, @intCast(p2.invocationcount)))
    ! each ui |> std/io:print.ln("inv row={{ ui:d }} item={{ p2.invocationitems[ui]:d }} step={{ p2.invocationsteps[ui]:d }} arm={{ p2.invocationarms[ui]:d }} verb={{ p2.verbstarts[ui]:d }}..{{ p2.verbends[ui]:d }} chain={{ p2.chainstates[ui]:d }}")

aburo/lowering:lower(source: "trivial-produce()\n| done n |> print-int(value: n) |> print-int(value: 99)", mode: 0): l
|> std/io:print.ln("lowering nodecount={{ l.nodecount:d }} refusals={{ l.refusalcount:d }}")

aburo/lowering:lower(source: "trivial-produce()\n| done n |> print-int(value: n) |> print-int(value: 99)", mode: 0): l2
|> for(0..@as(usize, @intCast(l2.nodecount)))
    ! each ui |> std/io:print.ln("node row={{ ui:d }} item={{ l2.nodeitems[ui]:d }} step={{ l2.nodesteps[ui]:d }} arm={{ l2.nodearms[ui]:d }} pipes={{ l2.nodepipes[ui]:d }} edgefrom={{ l2.nodeedgefrom[ui]:d }} verb={{ l2.nodeverbstarts[ui]:d }}..{{ l2.nodeverbends[ui]:d }}")
