// LOWERING-CHAIN-CONTROL — seam-attribution control for the lowering oracle.
// Green today. It proves that every input the lowering seam needs for tracer
// vertical 003 is already produced by the parse seam, so a red in
// lowering_chain_oracle.k is attributable to the lowering seam and not to
// missing upstream evidence:
//   * chain ownership, ordering, verb/call spans, and the explicit alias
//     introduction p@11..12 are flat projection rows (pinned here);
//   * the typed argument interior — field label value@24..29, separator
//     29..31, binding reference p@31..32 — is readable as strict-parse tree
//     evidence, pinned green by tree_projection_spike.k in this same board
//     (not re-pinned here; the grammar copy lives there).
// If this control ever goes red, the lowering oracle's reds must be
// reclassified upstream before anyone touches lowering.
//~ run
//~ expect: PASS LOWERING-CHAIN-CONTROL parse-evidence-available chain=2-steps introduction=p@11..12 flat-args=24..32

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
}

import aburo/parse_api
import std/io

aburo/parse_api:parse(source: "produce(): p |> consume(value: p)", mode: 0): p
|> if(p.itemcount == 1 and p.invocationcount == 2 and p.invocationitems[0] == 0 and p.invocationitems[1] == 0 and p.invocationsteps[0] == 0 and p.invocationsteps[1] == 1 and p.invocationarms[0] == -1 and p.invocationarms[1] == -1 and p.verbstarts[0] == 0 and p.verbends[0] == 7 and p.verbstarts[1] == 16 and p.verbends[1] == 23 and p.callstarts[0] == 0 and p.callends[0] == 9 and p.callstarts[1] == 16 and p.callends[1] == 33 and p.bindstarts[0] == 11 and p.bindends[0] == 12 and p.bindstarts[1] == -1 and p.argstarts[1] == 24 and p.argends[1] == 32 and p.chainstates[0] == 0 and p.chainstates[1] == 0 and p.itemunboundchain[0] == 0)
    | then |> std/io:print.ln("PASS LOWERING-CHAIN-CONTROL parse-evidence-available chain=2-steps introduction=p@11..12 flat-args=24..32")
    | else |> std/io:print.ln("RED LOWERING-CHAIN-CONTROL parse-evidence-regressed")
