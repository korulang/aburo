// PARSE-API-OVERFLOW-OWNERSHIP — seventeen sibling items overflow the fixed
// 16-row item table. Rows belonging to in-capacity items keep exact ownership;
// the seventeenth item has no itemizer row boundary evidence, so parse_api must
// not clamp its invocation to item 15. Ownership is explicitly unknown (-1)
// while the invocation row and exact source-global call evidence remain present.
//~ run
//~ expect: PASS PARSE-API-OVERFLOW-OWNERSHIP item15=15 item16=unknown invocation16=x@64..67 evidence-preserved
//~ expect: PASS PARSE-API-OVERFLOW-ARM-OWNERSHIP root16=unknown arm-invocation17=item16 use-call@80..86

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

aburo/parse_api:parse(source: "x()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()", mode: 0): p
|> if(p.itemcount == 17 and p.itemoverflow == 1 and p.itemstarts[15] == 60 and p.itemends[15] == 63 and p.invocationcount == 17 and p.invocationitems[15] == 15 and p.invocationitems[16] == -1 and p.invocationsteps[16] == 0 and p.invocationarms[16] == -1 and p.callstarts[16] == 64 and p.callends[16] == 67 and p.verbstarts[16] == 64 and p.verbends[16] == 65)
    | then |> std/io:print.ln("PASS PARSE-API-OVERFLOW-OWNERSHIP item15=15 item16=unknown invocation16=x@64..67 evidence-preserved")
    | else |> std/io:print.ln("RED PARSE-API-OVERFLOW-OWNERSHIP overflow-owner-clamped-or-invocation-erased")

// Arm ownership is a separate honest join: the itemizer's armitems evidence
// carries the exact owning ordinal even when the item row itself overflowed.
// That exact evidence must survive the unknown-owner ruling for root lines.
aburo/parse_api:parse(source: "x()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\nx()\n| done x |> use(x)", mode: 0): ap
|> if(ap.itemcount == 17 and ap.itemoverflow == 1 and ap.invocationcount == 18 and ap.invocationitems[16] == -1 and ap.armcount == 1 and ap.armitems[0] == 16 and ap.invocationitems[17] == 16 and ap.invocationarms[17] == 0 and ap.verbstarts[17] == 80 and ap.verbends[17] == 83 and ap.callstarts[17] == 80 and ap.callends[17] == 86)
    | then |> std/io:print.ln("PASS PARSE-API-OVERFLOW-ARM-OWNERSHIP root16=unknown arm-invocation17=item16 use-call@80..86")
    | else |> std/io:print.ln("RED PARSE-API-OVERFLOW-ARM-OWNERSHIP exact-arm-owner-erased-or-clamped")
