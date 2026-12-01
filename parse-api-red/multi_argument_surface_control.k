// PARSE-API-MULTIARG-SURFACE-CONTROL — oracle-design control for overflow
// probes. It pins whether the current strict grammatical slice can express
// one invocation carrying multiple named arguments. The measured answer is
// no for valid argument labels: `consume(aa: x, ab: x)` is refused at the
// comma, and the parse projection therefore emits no invocation or typed
// argument rows for the malformed item. This is why resolution-clean
// argument-overflow probes must use a producer plus a chain of one-argument
// consumers rather than one consumer carrying 65 arguments.
//~ run
//~ expect: PASS PARSE-API-MULTIARG-CONTROL-001 strict-parse-refuses-multi-argument-at-comma pos=13
//~ expect: PASS PARSE-API-MULTIARG-CONTROL-002 malformed-item-projects-no-rows invocationcount=0 argumentcount=0 itemmalformed=1

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import aburo/itemizer
import std/parser
import std/io

std/parser:parse("consume(aa: x, ab: x)", grammar: aburo-line)
| value v |> std/io:print.ln("RED PARSE-API-MULTIARG-CONTROL-001 strict-parse-accepted-multi-argument render={{ v.render:s }}")
| parse-error { pos } |> if(pos == 13)
    | then |> std/io:print.ln("PASS PARSE-API-MULTIARG-CONTROL-001 strict-parse-refuses-multi-argument-at-comma pos=13")
    | else |> std/io:print.ln("RED PARSE-API-MULTIARG-CONTROL-001 strict-parse-refusal-position-wrong")

aburo/parse_api:parse(source: "consume(aa: x, ab: x)", mode: 0): p
|> if(p.invocationcount == 0 and p.invocationoverflow == 0 and p.argumentcount == 0 and p.argumentoverflow == 0 and p.itemcount == 1 and p.itemmalformed[0] == 1)
    | then |> std/io:print.ln("PASS PARSE-API-MULTIARG-CONTROL-002 malformed-item-projects-no-rows invocationcount=0 argumentcount=0 itemmalformed=1")
    | else |> std/io:print.ln("RED PARSE-API-MULTIARG-CONTROL-002 malformed-item-projected-executable-rows")
