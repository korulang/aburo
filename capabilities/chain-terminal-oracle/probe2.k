std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/parse_api
import aburo/lowering
import std/io

aburo/parse_api:parse(source: "trivial-produce()\n| done n |> print-int(value: n): x |> print-int(value: x)", mode: 0): p2
|> for(0..@as(usize, @intCast(p2.invocationcount)))
    ! each ui |> std/io:print.ln("inv row={{ ui:d }} item={{ p2.invocationitems[ui]:d }} step={{ p2.invocationsteps[ui]:d }} arm={{ p2.invocationarms[ui]:d }} chain={{ p2.chainstates[ui]:d }} unbound0={{ p2.itemunboundchain[0]:d }}")

aburo/lowering:lower(source: "trivial-produce()\n| done n |> print-int(value: n): x |> print-int(value: x)", mode: 0): l2
|> std/io:print.ln("lowering nodecount={{ l2.nodecount:d }} refusals={{ l2.refusalcount:d }}")

aburo/lowering:lower(source: "trivial-produce()\n| done n |> print-int(value: n): x |> print-int(value: x)", mode: 0): l3
|> for(0..@as(usize, @intCast(l3.nodecount)))
    ! each ui |> std/io:print.ln("node row={{ ui:d }} item={{ l3.nodeitems[ui]:d }} step={{ l3.nodesteps[ui]:d }} arm={{ l3.nodearms[ui]:d }} pipes={{ l3.nodepipes[ui]:d }} edgefrom={{ l3.nodeedgefrom[ui]:d }}")
