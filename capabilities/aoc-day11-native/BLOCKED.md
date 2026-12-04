---
artifact: aoc2015-day11-native-blocked-analysis
status: precisely-blocked-measured-control-plane
created: 2026-12-04
lane: .lanes/aoc2015-day11 (branch lane/aoc2015-day11, based on main c102a07)
---

# AoC 2015 Day 11 native lane — precise blocker evidence

## Reference contract measured this session

`koru/tests/regression/810_AOC_2015/810_111_day11_part1/input.k` and
`810_112_day11_part2/input.k` were read before design. Both use the same
two-line `input.txt`:

```text
abcdefgh
ghijklmn
```

Part 1 `expected.txt` and `actual.txt` are `abcdffaa` and `ghjaabcc`. Part 2
`expected.txt` and `actual.txt` are `abcdffbb` and `ghjbbcdd`. Lane copies
`input/day11-part1.txt` and `input/day11-part2.txt` are byte-identical to the
reference inputs (sha256
`7e99bd8eae8da8889e393c67b47821d4ceb7d4404f05abd786ab7d2315a2fe6`, 18 bytes
each including the final newline).

## Output-pin ruling

Aburo's host-visible output surface is `print-int` only. The strongest honest
pin is therefore **length plus fixed-width base-26 integer encoding**, not an
iteration count. For exactly eight lowercase letters, encoding
`n = sum((letter_i - 97) * 26^(7-i))` is bijective; printing length `8` removes
the only leading-`a` ambiguity. The green oracle would pin, in input order:

- part 1: `8`, `334140716` (`abcdffaa`); `8`, `50460204602` (`ghjaabcc`)
- part 2: `8`, `334140743` (`abcdffbb`); `8`, `50460679857` (`ghjbbcdd`)

The answer strings or constants are not host-hardcoded anywhere in this lane.

## Membrane built

`password_bytes_part1.kz` / `password_bytes_part2.kz` are generic host byte
producers copied from the proven day5 shape and retargeted to the byte-exact
day11 inputs. They own only file reading, lowercase/CR-LF validation, positive
byte emission, and `-2` line-boundary framing. They contain no straight,
forbidden-letter, pair, successor, or validity logic. `probe_day11_blockers.k`
compiles the part-1 fixture into the membrane.

## Measured control-plane wall

`measure_contract.py` is a measurement oracle only (explicitly not the Aburo
implementation). Its measured output in `measure_contract.out` is:

```text
['abcdefgh', ('raw', 'abcdffaa', 334140716, 17413, 'abcdffbb', 334140743, 27), ('skip', 'abcdffaa', 334140716, 12022, 'abcdffbb', 334140743, 24)]
['ghijklmn', ('raw', 'ghjaabcc', 50460204602, 7585801, 'ghjbbcdd', 50460679857, 475255), ('skip', 'ghjaabcc', 50460204602, 578, 'ghjbbcdd', 50460679857, 292561)]
```

The columns are start, counter mode, first answer, first answer encoding,
one-candidate increments to first answer, second answer, second encoding, and
one-candidate increments from first to second. `skip` is the standard
semantics-preserving forbidden-letter jump: no password containing i/o/l can
be valid, so the scan jumps over those digit positions. Even with that jump,
`abcdefgh` part 1 needs 12,022 candidate steps and `ghjaabcc` part 2 needs
292,561 candidate steps.

The evaluator's measured cap is 1024 iterations for one control-loop execution
(`src/evaluator.k`, `valid-itercount`; overflow is failure class 12). The probe
deliberately running `for(0..1025)` produced the expected class-12 refusal. A
1024-iteration scalar base-26 counter did run green in the same probe: after
parsing `abcdefgh` as 334123303 it reached 334124327, still 13,389 short of
even the raw first-answer encoding distance measured above.

Statically replaying loops is not a free escape in this substrate: programs are
limited to 16 textual loops, 64 write rows, and 256 expression rows, and nested
loops run as done-chain continuations rather than once per outer iteration. The
cost is multiplicative in duplicated source text. A measured day5 byte-scan
oracle already consumes 157 of the 256 expression rows before any successor
search; day11 needs digit extraction or carry repair, straight detection,
pair-distinctness detection, and output re-encoding in addition.


Final probe stdout, exit 0:

```text
334124327
PASS D11-PROBE-COUNTER scalar-base26-1024-increments complete-no-failure
PASS D11-PROBE-CAP oversize-loop-refused-class12 measured
```

## What is not claimed

This is **not** a proof that no exact branch-poor successor-constraint solver
can fit the current evaluator. Such a solver would skip invalid regions rather
than test one password per iteration — for example a digit-DP/constraint
successor over straight/pair placement — and may be mathematically possible.
It is not implemented here, and the counter-shaped design pressure in the task
is measurably impossible inside the control cap for the pinned samples. The
honest state is therefore blocked at the successor-search control plane, not at
input parsing, output encoding, or the host membrane.

No compiler, evaluator, or Koru source was edited.
