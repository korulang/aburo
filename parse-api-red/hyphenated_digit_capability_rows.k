// PARSE-HYPHEN-DIGIT — capability verbs are kebab-case Koru identifiers, and
// digits after a hyphenated segment are part of that spelling. This probe pins
// the canonical streaming producer `input-lines-40()` as one well-formed root
// invocation whose exact verb span includes the digit segment. The red defect
// measured before the fix was item-local malformed evidence with the root
// invocation absent even though the arm rows recovered, which made lowering
// silently measure the handler-only topology.
//~ run
//~ expect: PASS PARSE-HYPHEN-DIGIT-001 input-lines-40-root-present malformed0=0 invocations=4
//~ expect: PASS PARSE-HYPHEN-DIGIT-002 exact-root-verb-span 0..14 arm-chain-evidence-intact

std/compiler:paths {
    aburo: {{ ENTRY }}/../src
}

import aburo/parse_api
import std/io

aburo/parse_api:parse(source: "input-lines-40()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", mode: 1): p
|> if(p.verdict == 0 and p.itemmalformed[0] == 0 and p.invocationcount == 4 and p.armcount == 2)
    | then |> std/io:print.ln("PASS PARSE-HYPHEN-DIGIT-001 input-lines-40-root-present malformed0=0 invocations=4")
    | else |> std/io:print.ln("RED PARSE-HYPHEN-DIGIT-001 hyphenated-digit-root-refused-or-missing")

aburo/parse_api:parse(source: "input-lines-40()\n! line l |> consume-line(value: l): c |> count-line(value: c)\n| done n |> finish-lines(value: n)", mode: 1): p
|> if(p.verbstarts[0] == 0 and p.verbends[0] == 14 and p.invocationarms[0] == -1 and p.invocationsteps[0] == 0 and p.invocationarms[1] == 0 and p.invocationsteps[1] == 0 and p.invocationarms[2] == 0 and p.invocationsteps[2] == 1 and p.invocationarms[3] == 1 and p.invocationsteps[3] == 0)
    | then |> std/io:print.ln("PASS PARSE-HYPHEN-DIGIT-002 exact-root-verb-span 0..14 arm-chain-evidence-intact")
    | else |> std/io:print.ln("RED PARSE-HYPHEN-DIGIT-002 root-span-or-arm-chain-evidence-wrong")
