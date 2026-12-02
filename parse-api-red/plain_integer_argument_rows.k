// PARSE-API-PLAIN-INT — exact parse evidence for plain integer literal
// arguments. Parse value kind 2 is the narrow plain-integer-literal kind in
// this slice; kind 1 remains binding-reference and kind 3 field-access. The
// literal rows carry exact source-global value spans and explicit reference
// absence, separating them from binding references without inventing negative
// literals, expressions, text, floats, or a general value model.
//~ run
//~ expect: PASS PARSE-API-INT-001 single-literal kind2 value=777@15..18 reference-absent
//~ expect: PASS PARSE-API-INT-002 multi-literal-rows ordinals0,1 spans exact comma exact
//~ expect: PASS PARSE-API-INT-003 reference-separation literal-kind2 reference-kind1
//~ expect: PASS PARSE-API-INT-004 negative-literal-not-projected rows0 invocation-preserved
//~ expect: PASS PARSE-API-INT-005 digit-prefix-strictly-refused rows0 invocation0

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

// consume(value: 777): consume=0..7 open=7 label=8..13 sep=13..15
// literal=15..18 close=18.
aburo/parse_api:parse(source: "consume(value: 777)", mode: 0): p
|> if(p.invocationcount == 1 and p.argumentcount == 1 and p.argumentinvocations[0] == 0 and p.argumentordinals[0] == 0 and p.argumentlabelstarts[0] == 8 and p.argumentlabelends[0] == 13 and p.argumentseparatorstarts[0] == 13 and p.argumentseparatorends[0] == 15 and p.argumentvaluekinds[0] == 2 and p.argumentvaluestarts[0] == 15 and p.argumentvalueends[0] == 18 and p.argumentreferencestarts[0] == -1 and p.argumentreferenceends[0] == -1 and p.argumentcommastarts[0] == -1 and p.argumentcommaends[0] == -1)
    | then |> std/io:print.ln("PASS PARSE-API-INT-001 single-literal kind2 value=777@15..18 reference-absent")
    | else |> std/io:print.ln("RED PARSE-API-INT-001 single-literal-absent-or-wrong")

// consume(a: 1, b: 2): label a=8..9 sep=9..11 one=11..12 comma=12..14
// label b=14..15 sep=15..17 two=17..18 close=18.
aburo/parse_api:parse(source: "consume(a: 1, b: 2)", mode: 0): p
|> if(p.argumentcount == 2 and p.argumentinvocations[0] == 0 and p.argumentordinals[0] == 0 and p.argumentlabelstarts[0] == 8 and p.argumentlabelends[0] == 9 and p.argumentseparatorstarts[0] == 9 and p.argumentseparatorends[0] == 11 and p.argumentvaluekinds[0] == 2 and p.argumentvaluestarts[0] == 11 and p.argumentvalueends[0] == 12 and p.argumentreferencestarts[0] == -1 and p.argumentcommastarts[0] == 12 and p.argumentcommaends[0] == 14 and p.argumentinvocations[1] == 0 and p.argumentordinals[1] == 1 and p.argumentlabelstarts[1] == 14 and p.argumentlabelends[1] == 15 and p.argumentseparatorstarts[1] == 15 and p.argumentseparatorends[1] == 17 and p.argumentvaluekinds[1] == 2 and p.argumentvaluestarts[1] == 17 and p.argumentvalueends[1] == 18 and p.argumentreferencestarts[1] == -1 and p.argumentcommastarts[1] == -1)
    | then |> std/io:print.ln("PASS PARSE-API-INT-002 multi-literal-rows ordinals0,1 spans exact comma exact")
    | else |> std/io:print.ln("RED PARSE-API-INT-002 multi-literal-rows-absent-or-wrong")

// consume(a: 1, b: x): the literal is kind 2 with no reference span while the
// binding reference remains kind 1 with exact reference span 17..18.
aburo/parse_api:parse(source: "consume(a: 1, b: x)", mode: 0): p
|> if(p.argumentcount == 2 and p.argumentvaluekinds[0] == 2 and p.argumentreferencestarts[0] == -1 and p.argumentreferenceends[0] == -1 and p.argumentvaluekinds[1] == 1 and p.argumentreferencestarts[1] == 17 and p.argumentreferenceends[1] == 18 and p.argumentvaluestarts[1] == 17 and p.argumentvalueends[1] == 18)
    | then |> std/io:print.ln("PASS PARSE-API-INT-003 reference-separation literal-kind2 reference-kind1")
    | else |> std/io:print.ln("RED PARSE-API-INT-003 literal-reference-separation-wrong")

// Negative literals are outside the ruled slice. The legacy untyped fallback
// may keep the invocation recognizable, but `-1` must not become a kind-2
// literal row or a binding reference.
aburo/parse_api:parse(source: "consume(value: -1)", mode: 0): p
|> if(p.invocationcount == 1 and p.argumentcount == 0)
    | then |> std/io:print.ln("PASS PARSE-API-INT-004 negative-literal-not-projected rows0 invocation-preserved")
    | else |> std/io:print.ln("RED PARSE-API-INT-004 negative-literal-leaked-into-typed-rows")

// A digit prefix is not an integer literal. `777x` is neither a reference
// nor the closed argint terminal; strict recognition refuses the invocation
// rather than projecting literal 777 plus abandoned suffix bytes.
aburo/parse_api:parse(source: "consume(value: 777x)", mode: 0): p
|> if(p.invocationcount == 0 and p.argumentcount == 0)
    | then |> std/io:print.ln("PASS PARSE-API-INT-005 digit-prefix-strictly-refused rows0 invocation0")
    | else |> std/io:print.ln("RED PARSE-API-INT-005 digit-prefix-leaked-into-typed-rows")
