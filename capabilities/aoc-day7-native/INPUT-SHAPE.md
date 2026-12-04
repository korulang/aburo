# AoC 2015 Day 7 host/input boundary

The host fixture is input transport only. It does not test operand readiness,
walk dependencies, evaluate a gate, topologically sort the circuit, compute or
apply the wire-`a` override value, or extract an answer.

## Interning and tuple encoding

Each input line defines one wire. The fixture scans the text once to intern
output names in definition order, producing dense ids `0..count-1`; a second
pass encodes instructions through that naming bijection. This is representation,
not dependency analysis or reordering.

Ordinary stream tuples are two integers: a negative tag cell followed by a
nonnegative payload cell.

| tag | meaning |
|---:|---|
| 1..6 | static gate tuple: identity, AND, OR, LSHIFT, RSHIFT, NOT |
| 64 | initialize one dense wire row in output order |
| 256 | part 2: pre-reset wire-`a` capture point |
| 128 | part 2: clear one wire row's dynamic bits |
| 512 | part 2: override point for wire `b` |
| 768 | part 2: interned `a`/`b` naming metadata |

Identity covers both literal assignment and wire copy because both denote the
value of operand a; the operand encoding still distinguishes literal from wire.
Even operand payloads are `literal*2`; odd payloads are `wireid*2+1`.

A gate payload carries the output wire id in bits 0..8 and the exact static
row encoding in bits 9 upward. After `payload >> 9`, the row layout is:
operation bits 0..2, packed operand a at bit 3, packed operand b at bit 20.
This is instruction encoding only. Dynamic row bits 37 (resolved), 38..53
(value), and 54..62 (parent-link plus one) are written exclusively by Aburo.

## Evaluator control markers

The singleton negative cell `-1024` is not a tuple; it is a transport control
marker meaning "run the Aburo evaluator now." The fixture emits one marker
after the single static loading pass. In part 2 it emits the first marker,
then capture/reset/override tuples, then a second marker. Markers carry no
answer information and perform no evaluation in host code. Aburo uses them to
fuel its own bounded explicit-stack dependency walk; all readiness tests,
memoized row writes, gate arithmetic, wire-`a` capture, reset of dynamic bits,
and the `b` override write are in the Aburo program.

## Oracle contract mismatch preserved

Part 1 uses the eight-instruction statement sample. `actual.txt` prints six
labelled lines for `d,e,f,g,h,i`; this oracle pins the values in that order as
plain decimal host output: `72 507 492 114 65412 65079`. Part 2 uses the real
339-instruction input and pins the sole reference output `40149`. The
intermediate pre-override value `956` is used internally but intentionally not
printed because the reference output does not print it.
