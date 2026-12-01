// PARSE-API-CHAIN-STEP-BINDING — explicit `: name` disposition is not a
// root-only accident. Every non-terminal producer in a chain crosses a pipe,
// so every such producer must be able to name its result. The strict grammar
// and parse projection must expose those bindings per invocation row.
//
// Positive vertical:
//   produce(): p |> normalize(value: p): n |> consume(value: n)
//
// Negative boundary:
//   produce(): p |> normalize(value: p) |> consume(value: p)
//
// The negative shape is still grammatical, but step 2 is reached through an
// unnamed normalize result. Chain-state evidence must therefore mark the
// unbound crossing at the step whose producer omitted `: name`; the root
// binding p does not excuse a later hidden pipe crossing.
//
// Positive byte layout:
//   produce=0..7 binding p=11..12
//   normalize=16..25 call=16..35 argument value: p=26..34 binding n=37..38
//   consume=42..49 call=42..59 argument value: n=50..58
//~ run
//~ expect: PASS PARSE-API-CHAIN-BIND-001 legal rows=3 bindings=p@11..12,n@37..38 chainstates=clean
//~ expect: PASS PARSE-API-CHAIN-BIND-002 missing-intermediate-binding grammatical-but-unbound-at-step2

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

// Positive: every non-terminal producer has explicit disposition evidence on
// its own invocation row. The consumer reference n@57..58 can therefore
// resolve structurally to the intermediate introduction n@37..38 downstream.
aburo/parse_api:parse(source: "produce(): p |> normalize(value: p): n |> consume(value: n)", mode: 0): p
|> if(p.itemcount == 1 and p.itemmalformed[0] == 0 and p.itemunboundchain[0] == 0 and p.invocationcount == 3 and p.invocationitems[0] == 0 and p.invocationitems[1] == 0 and p.invocationitems[2] == 0 and p.invocationsteps[0] == 0 and p.invocationsteps[1] == 1 and p.invocationsteps[2] == 2 and p.invocationarms[0] == -1 and p.invocationarms[1] == -1 and p.invocationarms[2] == -1 and p.verbstarts[0] == 0 and p.verbends[0] == 7 and p.callstarts[0] == 0 and p.callends[0] == 9 and p.bindstarts[0] == 11 and p.bindends[0] == 12 and p.verbstarts[1] == 16 and p.verbends[1] == 25 and p.callstarts[1] == 16 and p.callends[1] == 35 and p.bindstarts[1] == 37 and p.bindends[1] == 38 and p.verbstarts[2] == 42 and p.verbends[2] == 49 and p.callstarts[2] == 42 and p.callends[2] == 59 and p.bindstarts[2] == -1 and p.bindends[2] == -1 and p.chainstates[0] == 0 and p.chainstates[1] == 0 and p.chainstates[2] == 0 and p.argumentcount == 2 and p.argumentinvocations[0] == 1 and p.argumentinvocations[1] == 2 and p.argumentlabelstarts[0] == 26 and p.argumentlabelends[0] == 31 and p.argumentseparatorstarts[0] == 31 and p.argumentseparatorends[0] == 33 and p.argumentvaluekinds[0] == 1 and p.argumentvaluestarts[0] == 33 and p.argumentvalueends[0] == 34 and p.argumentreferencestarts[0] == 33 and p.argumentreferenceends[0] == 34 and p.argumentlabelstarts[1] == 50 and p.argumentlabelends[1] == 55 and p.argumentseparatorstarts[1] == 55 and p.argumentseparatorends[1] == 57 and p.argumentvaluekinds[1] == 1 and p.argumentvaluestarts[1] == 57 and p.argumentvalueends[1] == 58 and p.argumentreferencestarts[1] == 57 and p.argumentreferenceends[1] == 58)
    | then |> std/io:print.ln("PASS PARSE-API-CHAIN-BIND-001 legal rows=3 bindings=p@11..12,n@37..38 chainstates=clean")
    | else |> std/io:print.ln("RED PARSE-API-CHAIN-BIND-001 missing-intermediate-chain-binding-evidence")

// Negative boundary: the line remains grammatical, but normalize's result is
// the producer for step 2 and has no explicit disposition. The unbound-chain
// evidence belongs to step 2; root p@11..12 cannot validate a later hidden
// crossing merely because it exists earlier in the same line.
aburo/parse_api:parse(source: "produce(): p |> normalize(value: p) |> consume(value: p)", mode: 0): q
|> if(q.itemcount == 1 and q.itemmalformed[0] == 0 and q.invocationcount == 3 and q.invocationsteps[0] == 0 and q.invocationsteps[1] == 1 and q.invocationsteps[2] == 2 and q.bindstarts[0] == 11 and q.bindends[0] == 12 and q.bindstarts[1] == -1 and q.bindends[1] == -1 and q.bindstarts[2] == -1 and q.bindends[2] == -1 and q.chainstates[0] == 0 and q.chainstates[1] == 0 and q.chainstates[2] == 1 and q.itemunboundchain[0] == 1)
    | then |> std/io:print.ln("PASS PARSE-API-CHAIN-BIND-002 missing-intermediate-binding grammatical-but-unbound-at-step2")
    | else |> std/io:print.ln("RED PARSE-API-CHAIN-BIND-002 unbound-crossing-not-attributed-to-step2")
