#!/usr/bin/env python3
# Measurement oracle for the day11 lane blocker. This is not the Aburo
# implementation; it measures the reference contract and the exact iteration
# distances that the native control plane would have to cover.
def val(s):
    n = 0
    for c in s:
        n = n * 26 + ord(c) - 97
    return n

def ss(n):
    out = ''
    for _ in range(8):
        out = chr(97 + n % 26) + out
        n //= 26
    return out

def digs(n):
    return [(n // (26 ** (7 - i))) % 26 for i in range(8)]

def valid(n):
    d = digs(n)
    straight = any(d[i+1] - d[i] == 1 and d[i+2] - d[i+1] == 1 for i in range(6))
    clean = all(x not in (8, 11, 14) for x in d)
    pairs = len({d[i] for i in range(7) if d[i] == d[i+1]}) >= 2
    return straight and clean and pairs

def inc_raw(n):
    return n + 1

def inc_skip(n):
    n += 1
    while True:
        ds = digs(n)
        bad = -1
        for i, d in enumerate(ds):
            if d in (8, 11, 14):
                bad = i
                break
        if bad < 0:
            return n
        place = 26 ** (7 - bad)
        n = (n // place + 1) * place

def seek(n, inc):
    steps = 0
    while True:
        n = inc(n)
        steps += 1
        if valid(n):
            return n, steps

for start in ('abcdefgh', 'ghijklmn'):
    row = [start]
    n = val(start)
    for inc, label in ((inc_raw, 'raw'), (inc_skip, 'skip')):
        n1, s1 = seek(n, inc)
        n2, s2 = seek(n1, inc)
        row.append((label, ss(n1), n1, s1, ss(n2), n2, s2))
    print(row)
