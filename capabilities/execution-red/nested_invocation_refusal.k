// EXEC-NESTED — execution-red oracle slice for the RULED refusal/recognition
// boundary of tracer vertical 003's argument protocol.
//
// SPEC §10.1 RULED: nested invocation inside argument expressions is illegal.
// `consume(value: other-verb(p))` is refused as a language-shaping rule — not
// a temporary parser limitation — and the legal shape is explicit sequencing
// `other-verb(p): binding |> consume(value: binding)`.
//
// Question pressured: is the nested-invocation refusal machine-readably
// DISTINCT from generic malformed structure? §12 requires machine-inspectable
// failure classes. If parse evidence cannot tell a deliberate language-shaped
// refusal apart from random structural noise, no downstream seam — lowering,
// runtime/session, observability — can teach or route the refusal honestly.
//
// Measured 2026-11-30 against the shipped projection: the nested shape and
// the noise line `123nonsense` produce IDENTICAL scalar evidence rows
// (itemmalformed=1, verdict=0, invocationcount=0). No refusal-class rows
// exist anywhere in the parse projection, so the boundary is absent.
//
// Controls: the legal composition shape is accepted as two ordered
// invocations (stable truth — must stay green); the nested shape is not
// accepted as invocations (also stable: a correct implementation may relocate
// the refusal class but must never project the illegal shape as executable
// invocation rows).
//~ run
//~ expect: PASS EXEC-NESTED-CONTROL-ACCEPT legal-composition other-verb@0..10-step0 consume@26..33-step1
//~ expect: PASS EXEC-NESTED-CONTROL-REFUSE nested-invocation-projects-no-executable-rows
//~ expect: PASS EXEC-NESTED-001 refusal-class-distinguishes-nested-invocation-from-malformed-structure
//~ expect: PASS EXEC-NESTED-002 chain-tail-argnest-projects-no-executable-rows
//~ expect: PASS EXEC-NESTED-003 arm-body-argnest-projects-only-completed-legal-root-row

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/parse_api
import std/io

// CONTROL-ACCEPT — the explicit-sequencing composition required by the RULED
// grammar is accepted: two ordered invocation rows, no malformed item, no
// unbound-chain crossing.
aburo/parse_api:parse(source: "other-verb(p): binding |> consume(value: binding)", mode: 0): p
|> if(p.itemcount == 1 and p.itemmalformed[0] == 0 and p.invocationcount == 2 and p.invocationsteps[0] == 0 and p.invocationsteps[1] == 1 and p.verbstarts[0] == 0 and p.verbends[0] == 10 and p.verbstarts[1] == 26 and p.verbends[1] == 33 and p.bindstarts[0] == 15 and p.bindends[0] == 22 and p.chainstates[0] == 0 and p.chainstates[1] == 0 and p.itemunboundchain[0] == 0)
    | then |> std/io:print.ln("PASS EXEC-NESTED-CONTROL-ACCEPT legal-composition other-verb@0..10-step0 consume@26..33-step1")
    | else |> std/io:print.ln("RED EXEC-NESTED-CONTROL-ACCEPT legal-composition-refused-or-misordered")

// CONTROL-REFUSE — the illegal nested shape must never project as executable
// invocation rows. Where its refusal lives (malformed-structure today,
// language-shaped refusal class when the vocabulary lands) is exactly what
// EXEC-NESTED-001 pressures; this control pins only that acceptance is
// impossible.
aburo/parse_api:parse(source: "consume(value: other-verb(p))", mode: 0): p
|> if(p.invocationcount == 0)
    | then |> std/io:print.ln("PASS EXEC-NESTED-CONTROL-REFUSE nested-invocation-projects-no-executable-rows")
    | else |> std/io:print.ln("RED EXEC-NESTED-CONTROL-REFUSE nested-invocation-projected-as-executable-rows")

// EXEC-NESTED-001 — the refusal/recognition boundary. Both sources are
// refused today, but for ruled-different reasons: one is a deliberate
// language-shaped illegality inside an otherwise grammatical invocation, the
// other is structural noise. If every machine-readable evidence row is
// identical across the two sources, no refusal class exists and downstream
// seams cannot distinguish, teach, or route. PASS requires the evidence to
// differ in some machine-readable row — the minimal honest witness that a
// class boundary exists. Measured today: identical rows, so red. When the
// failure-vocabulary ruling (SPEC §12, vertical open ruling 6) lands, this
// oracle tightens to pin the exact class rows rather than mere inequality.
aburo/parse_api:parse(source: "consume(value: other-verb(p))", mode: 0): n
|> aburo/parse_api:parse(source: "123nonsense", mode: 0): g
|> if(n.itemcount == g.itemcount and n.itemmalformed[0] == g.itemmalformed[0] and n.verdict == g.verdict and n.invocationcount == g.invocationcount and n.itemunboundchain[0] == g.itemunboundchain[0] and n.openlayout == g.openlayout)
    | then |> std/io:print.ln("RED EXEC-NESTED-001 refusal-boundary-absent nested-invocation-evidence-identical-to-structural-noise malformed={{ n.itemmalformed[0]:d }} verdict={{ n.verdict:d }} invocations={{ n.invocationcount:d }}")
    | else |> std/io:print.ln("PASS EXEC-NESTED-001 refusal-class-distinguishes-nested-invocation-from-malformed-structure")

// EXEC-NESTED-002 — argnest inside a recursive chain tail is the same ruled
// illegality as argnest at the root call. The line is grammatical, so it is
// not malformed; because the legality gate is line-scoped, no executable row
// from that chain may project.
aburo/parse_api:parse(source: "produce(): p |> consume(value: other-verb(p))", mode: 0): c
|> if(c.itemcount == 1 and c.itemmalformed[0] == 0 and c.invocationcount == 0)
    | then |> std/io:print.ln("PASS EXEC-NESTED-002 chain-tail-argnest-projects-no-executable-rows")
    | else |> std/io:print.ln("RED EXEC-NESTED-002 chain-tail-argnest-missed malformed={{ c.itemmalformed[0]:d }} invocations={{ c.invocationcount:d }}")

// EXEC-NESTED-003 — argnest inside an arm body must suppress only the illegal
// arm-body call evidence. The completed legal root invocation in the owning
// item remains projected, proving the walk reaches arm bodies without
// collapsing the whole source item into noise.
aburo/parse_api:parse(source: "produce(): p\n| found user |> inspect(value: other-verb(p))", mode: 0): a
|> if(a.itemcount == 1 and a.itemmalformed[0] == 0 and a.armcount == 1 and a.invocationcount == 1 and a.invocationsteps[0] == 0 and a.verbstarts[0] == 0 and a.verbends[0] == 7)
    | then |> std/io:print.ln("PASS EXEC-NESTED-003 arm-body-argnest-projects-only-completed-legal-root-row")
    | else |> std/io:print.ln("RED EXEC-NESTED-003 arm-body-argnest-missed-or-overbroad malformed={{ a.itemmalformed[0]:d }} arms={{ a.armcount:d }} invocations={{ a.invocationcount:d }}")
