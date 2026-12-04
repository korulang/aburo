from pathlib import Path
import json
base=Path(__file__).parent

def prelude(cap):
    return f'''store(rules, capacity: 340) {{
    bits: i64
}}

store(wires, capacity: 340) {{
    bits: i64
}}

capture(inp) {{
    tag: 0
    phase: 0
}}

capture(st) {{
    meta: 0
    a1: 0
    aid: 0
    bid: 0
}}

capture(calc) {{
    row: 0
    pa: 0
    pb: 0
    outid: 0
    parow: 0
    pbrow: 0
    outrow: 0
    aval: 0
    bval: 0
    ready: 0
    res: 0
    pass: 0
    j: 0
    first: 0
}}

gate-ints-part{cap}()
! cell v |> for(0..1)
    ! each x |> switch()
        | [v + 1024 == 0] |> captured {{
            inp.phase: 0
        }}
        | [0 > v] |> captured {{
            inp.tag: 0 - v
            inp.phase: 1
        }}
        | [inp.phase * inp.tag == 768] |> captured {{
            st.meta: v
            st.aid: v & 511
            st.bid: (v >> 9) & 511
            inp.phase: 0
        }}
        | [inp.phase == 1] |> insert(rules) {{
            bits: inp.tag + (v << 6)
        }} |> insert(wires) {{
            bits: 0
        }} |> captured {{
            inp.phase: 0
        }}
    | done
'''

def eval_body(indent):
    # Evaluate one rule row. Writes are first-write-wins: when inputs or the
    # output are unresolved-not-ready, writerow is exactly the old row.
    sp=' '*indent
    return f'''{sp}captured {{
{sp}    calc.row: rules[calc.j].bits
{sp}}} |> captured {{
{sp}    calc.pa: (calc.row >> 6) & 131071
{sp}    calc.pb: (calc.row >> 23) & 131071
{sp}    calc.outid: (calc.row >> 40) & 511
{sp}}} |> captured {{
{sp}    calc.parow: wires[(calc.pa / 2) * (calc.pa % 2)].bits
{sp}    calc.pbrow: wires[(calc.pb / 2) * (calc.pb % 2)].bits
{sp}    calc.outrow: wires[calc.outid].bits
{sp}}} |> captured {{
{sp}    calc.aval: (1 - (calc.pa % 2)) * (calc.pa / 2) + (calc.pa % 2) * ((calc.parow >> 1) & 65535)
{sp}    calc.bval: (1 - (calc.pb % 2)) * (calc.pb / 2) + (calc.pb % 2) * ((calc.pbrow >> 1) & 65535)
{sp}    calc.ready: (1 - (calc.outrow & 1)) * ((1 - (calc.pa % 2)) + (calc.pa % 2) * (calc.parow & 1)) * ((1 - (calc.pb % 2)) + (calc.pb % 2) * (calc.pbrow & 1))
{sp}}} |> captured {{
{sp}    calc.res: calc.aval * (calc.row & 1) + (calc.aval & calc.bval) * ((calc.row & 2) / 2) + (calc.aval | calc.bval) * ((calc.row & 4) / 4) + ((calc.aval << (calc.bval & 63)) & 65535) * ((calc.row & 8) / 8) + ((calc.aval >> (calc.bval & 63)) & 65535) * ((calc.row & 16) / 16) + (calc.aval ^ 65535) * ((calc.row & 32) / 32)
{sp}}} |> stored {{
{sp}    wires[calc.outid].bits: calc.outrow + calc.ready * ((1 + (calc.res << 1)) - calc.outrow)
{sp}}} |> captured {{
{sp}    calc.j: calc.j
{sp}}}
'''

def part1_source():
    s=prelude(1)
    s+='''| done n |> for(0..8 * rules.count)
    ! each k |> captured {
        calc.j: k % rules.count
    } |> '''
    s+=eval_body(4)
    s+='''    | done |> print-int(value: (wires[st.meta & 511].bits >> 1) & 65535)
| failed f |> print-int(value: f)'''
    return s

def reset_body(indent):
    sp=' '*indent
    return f'''{sp}captured {{
{sp}    calc.first: 1 / ((calc.j * calc.j) + 1)
{sp}}} |> captured {{
{sp}    st.a1: st.a1 + calc.first * ((wires[st.aid].bits >> 1) & 65535)
{sp}    calc.outid: (rules[calc.j].bits >> 40) & 511
{sp}}} |> stored {{
{sp}    wires[calc.outid].bits: (1 / (((calc.outid - st.bid) * (calc.outid - st.bid)) + 1)) * (1 + (st.a1 << 1))
{sp}}} |> captured {{
{sp}    calc.j: calc.j
{sp}}}
'''

def part2_source():
    s=prelude(2)
    s+='''| done n |> for(0..257 * rules.count)
    ! each k |> captured {
        calc.pass: k / rules.count
        calc.j: k % rules.count
    } |> switch()
        | [calc.pass == 128] |> '''
    s+=reset_body(12)
    s+='''        | default |> '''
    s+=eval_body(12)
    s+='''    | done |> print-int(value: (wires[st.aid].bits >> 1) & 65535)
| failed f |> print-int(value: f)'''
    return s

def run_block(name, cap, source, passlabel):
    src=json.dumps(source)
    diag=('"RED L18-'+name+' complete={{ r.complete:d }} parse={{ r.parseverdict:d }} '
          'evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} '
          'driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} '
          'inv={{ r.invocationcount:d }} nodes={{ r.loweringnodecount:d }} exprs={{ l.exprcount:d }} exoverflow={{ l.exproverflow:d }} writes={{ l.writecount:d }} refs={{ l.refusalcount:d }} arms={{ l.armcount:d }} armoverflow={{ l.armoverflow:d }}"')
    return f'''tor day7-{name}-source {{ }} -> string
day7-{name}-source -> {src}

day7-{name}-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day7-l18-{name}"): r
|> if(r.complete == 1 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS L18-{name} {passlabel}")
    | else |> std/io:print.ln({diag})
'''

def oracle(runs, outfile, expects, probe=False):
    h='''// AOC-DAY7-L18 — native vertical oracle, both reference parts.
// Host fixtures own text parsing, output-order wire interning, integer tuple
// transport, and answer-wire naming metadata only. Rule storage, readiness,
// all 16-bit gate semantics, bounded fixpoint relaxation, wire-a capture,
// wire-b override, and answer extraction are Aburo source text below.
// print-int owns only host-visible decimal output.
//~ run
'''
    for e in expects: h += f'//~ expect: {e}\n'
    h += '''
std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}
    p2cap: {{ ENTRY }}
    day1cap: {{ ENTRY }}/../aoc-day1-native
}

import aburo/driver
import aburo/lowering
import p1cap/gate_ints_part1
import p2cap/gate_ints_part2
import day1cap/print_int
import std/runtime
import std/io

'''
    for name,cap,_,_ in runs:
        imp='p1cap.gate_ints_part1:gate-ints-part1' if cap==1 else 'p2cap.gate_ints_part2:gate-ints-part2'
        h += f'''std/runtime:register(scope: "aoc-day7-l18-{name}") {{
    {imp} -> gate-ints-part{cap}
    day1cap.print_int:print-int -> print-int
}}

'''
    for name,cap,src,label in runs:
        h += run_block(name,cap,src,label)+'\n'
    (base/outfile).write_text(h)

p1=part1_source()
p2=part2_source()
oracle([('p1probe',1,p1,'native-fixpoint-part1 probe complete-no-failure')], 'probe_fixpoint_part1.k', ['72','PASS L18-p1probe native-fixpoint-part1 probe complete-no-failure'])
expects=['72','507','492','114','65412','65079','PASS L18-p1 native-fixpoint-part1 complete-no-failure','40149','PASS L18-p2 native-fixpoint-part2 complete-no-failure']
oracle([('p1',1,p1,'native-fixpoint-part1 complete-no-failure'),('p2',2,p2,'native-fixpoint-part2 complete-no-failure')], 'l18_day7_end_to_end_oracle.k', expects)
print('generated probe_fixpoint_part1.k and l18_day7_end_to_end_oracle.k')
print('p1 source writes-ish', sum(1 for line in p1.splitlines() if ':' in line and ('calc.' in line or 'st.' in line or 'inp.' in line or 'wires[' in line)))
print('p2 source writes-ish', sum(1 for line in p2.splitlines() if ':' in line and ('calc.' in line or 'st.' in line or 'inp.' in line or 'wires[' in line)))
