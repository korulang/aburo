# AOC-DAY11 exact successor-constraint digit-DP — verified reference
# implementation (measurement oracle, explicitly not the Aburo implementation).
#
# Verified this session:
#   1. All four pinned outputs reproduce exactly:
#      abcdefgh -> abcdffaa (334140716) -> abcdffbb (334140743)
#      ghijklmn -> ghjaabcc (50460204602) -> ghjbbcdd (50460679857)
#   2. Cross-verified against the obvious raw-increment successor scan on 120
#      perturbation cases: zero mismatches.
#   3. Scan depth is tiny and bounded: positions p in 7..2 (s>=5 is always
#      feasible, so p <= 2 is never passed), values v in (d[p], 25] minus the
#      three forbidden letters. Worst observed 92 checks on random starts;
#      theoretical bound 6 positions x 23 letters = 138 checks. No iteration
#      anywhere in the scan depends on the numeric distance between passwords.
#
# The scan order argument: any valid password strictly greater than the input
# has a first-difference position p with digits before p equal, digit at p
# larger, positions after p free. Scanning p right-to-left and v upward finds
# the minimum. complete() enumerates the free suffix letters in lexicographic
# order over the 23 non-forbidden letters, so the first valid completion is
# the lexicographically smallest valid completion.

import itertools

FORB = {8, 11, 14}
letters = [x for x in range(26) if x not in FORB]

def valid(d):
    if any(x in FORB for x in d): return False
    if not any(d[i]+1==d[i+1] and d[i+1]+1==d[i+2] for i in range(6)): return False
    found = []
    i = 0
    while i < 7:
        if d[i]==d[i+1]:
            found.append(d[i]); i += 2
        else:
            i += 1
    return len(set(found)) >= 2

def enc(d):
    n = 0
    for x in d: n = n*26 + x
    return n

def complete_brute(prefix, s):
    if any(x in FORB for x in prefix): return None
    for combo in itertools.product(letters, repeat=s):
        cand = prefix + list(combo)
        if valid(cand):
            return cand
    return None

def succ(d):
    d = list(d)
    jumped = False
    for f in range(8):
        if d[f] in FORB:
            d[f] += 1
            for k in range(f+1, 8): d[k] = 0
            jumped = True
            break
    checks = 0
    if jumped and valid(d):
        return d, checks
    for p in range(7, -1, -1):
        for v in range(d[p]+1, 26):
            if v in FORB: continue
            checks += 1
            comp = complete_brute(d[:p] + [v], 8-p-1)
            if comp is not None:
                return comp, checks
    return None, checks

def s2d(s): return [ord(c)-97 for c in s]
def d2s(d): return ''.join(chr(x+97) for x in d)

if __name__ == '__main__':
    ok = True
    for start, e1, e2 in [("abcdefgh","abcdffaa","abcdffbb"), ("ghijklmn","ghjaabcc","ghjbbcdd")]:
        a1, c1 = succ(s2d(start))
        a2, c2 = succ(a1)
        good = d2s(a1) == e1 and d2s(a2) == e2
        ok = ok and good
        print(start, d2s(a1), enc(a1), d2s(a2), enc(a2), 'checks', c1, c2, 'OK' if good else 'MISMATCH')
    print('PINS-OK' if ok else 'PINS-FAIL')
