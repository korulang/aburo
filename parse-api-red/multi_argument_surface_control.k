// PARSE-API-MULTIARG-SURFACE-CONTROL — acceptance/seam control for the
// multi-argument grammatical surface.
//
// Historical transition, recorded rather than erased: before the
// multi-argument implementation lane this control pinned a measured absence —
// the strict slice refused `consume(aa: x, ab: x)` at the comma (pos=13), the
// item was malformed, and no invocation or typed argument rows projected. That
// refusal classification was correct oracle-design evidence for the overflow
// probes of that board, not a language ruling. This lane intentionally changes
// the grammatical surface, so the control now proves the inverse boundary:
// valid comma-separated named arguments are grammatical and project, while
// mixed/untyped comma text still receives no partial typed rows through the
// legacy fallback. The original purpose — keeping grammar acceptance,
// projection evidence, and fallback non-evidence separate — is preserved.
//~ run
//~ expect: PASS PARSE-API-MULTIARG-CONTROL-001 strict-parse-accepts-multi-argument surface=grammatical
//~ expect: PASS PARSE-API-MULTIARG-CONTROL-002 accepted-item-projects-exact-rows invocationcount=1 argumentcount=2 itemmalformed=0
//~ expect: PASS PARSE-API-MULTIARG-CONTROL-003 mixed-interior-invents-no-partial-typed-rows invocationcount=1 argumentcount=0

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import aburo/itemizer
import std/parser
import std/io

std/parser:parse("consume(aa: x, ab: x)", grammar: aburo-line)
| value _ |> std/io:print.ln("PASS PARSE-API-MULTIARG-CONTROL-001 strict-parse-accepts-multi-argument surface=grammatical")
| parse-error _ |> std/io:print.ln("RED PARSE-API-MULTIARG-CONTROL-001 strict-parse-refused-accepted-surface")

aburo/parse_api:parse(source: "consume(aa: x, ab: x)", mode: 0): p
|> if(p.invocationcount == 1 and p.invocationoverflow == 0 and p.argumentcount == 2 and p.argumentoverflow == 0 and p.itemcount == 1 and p.itemmalformed[0] == 0 and p.argumentinvocations[0] == 0 and p.argumentinvocations[1] == 0 and p.argumentordinals[0] == 0 and p.argumentordinals[1] == 1)
    | then |> std/io:print.ln("PASS PARSE-API-MULTIARG-CONTROL-002 accepted-item-projects-exact-rows invocationcount=1 argumentcount=2 itemmalformed=0")
    | else |> std/io:print.ln("RED PARSE-API-MULTIARG-CONTROL-002 accepted-item-projection-wrong")

// `trailing` has no label/separator, so the whole interior is legacy untyped
// fallback evidence. The invocation may project, but the first typed-looking
// prefix must not be severed into a partial typed argument row.
aburo/parse_api:parse(source: "consume(aa: x, trailing)", mode: 0): mixed
|> if(mixed.invocationcount == 1 and mixed.argumentcount == 0 and mixed.argumentoverflow == 0 and mixed.itemcount == 1 and mixed.itemmalformed[0] == 0)
    | then |> std/io:print.ln("PASS PARSE-API-MULTIARG-CONTROL-003 mixed-interior-invents-no-partial-typed-rows invocationcount=1 argumentcount=0")
    | else |> std/io:print.ln("RED PARSE-API-MULTIARG-CONTROL-003 mixed-interior-invented-partial-rows")
