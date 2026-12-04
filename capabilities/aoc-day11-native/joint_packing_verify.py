# Exact joint-packing closed-form verification for the AoC Day 11 digit-DP.
# Measurement/derivation oracle, explicitly not the Aburo implementation.
#
# The scan state after a fixed prefix is the finite automaton state
#   (straight-found, distinct-pair-count, first-pair-letter, previous, previous2)
# used by feasibility_oracle.py. This verifier enumerates every automaton state
# reachable from any non-forbidden prefix of length at most eight, computes exact
# completion feasibility backwards for every remaining length 0..5, and compares
# it with the closed joint-packing arithmetic below. Zero mismatches is an
# exhaustive proof over the automaton state space, not a random sample.

FORB = {8, 11, 14}
letters = [x for x in range(26) if x not in FORB]
NIL = 26

def step(st, x):
    straight, cnt, l1, prev, prev2 = st
    straight2 = straight or (prev2 != NIL and prev != NIL and prev2 + 1 == prev and prev + 1 == x)
    cnt2, l12 = cnt, l1
    if prev != NIL and prev == x:
        if cnt == 0:
            cnt2, l12 = 1, x
        elif cnt == 1 and x != l1:
            cnt2 = 2
    return (1 if straight2 else 0, cnt2, l12, x, prev)

def legal(x):
    return 0 <= x <= 25 and x not in FORB

def closed(st, s):
    # sb: straight already fixed; pc: distinct pair-letter count capped at 2;
    # v: current fixed boundary digit; b: preceding fixed digit; l1: existing
    # pair letter when pc == 1. sap means v+1/v+2 are legal continuation
    # letters; bcup means b+1 == v and v+1 is legal. h1 is needed for exactly
    # one tight length case: with s == 2, pc == 1, and no fixed straight, the
    # only joint packing is boundary straight (-1,0,1) sharing its end letter
    # v+1 with the one new pair, so that pair fails when l1 == v+1.
    sb, cnt, l1, v, b = st
    pc = min(cnt, 2)
    hv = int(pc == 1 and l1 == v)
    h1 = int(pc == 1 and l1 == v + 1)
    up1 = int(legal(v + 1))
    sap = int(up1 and legal(v + 2))
    bcup = int(b != NIL and b + 1 == v and up1)

    if sb:
        if pc == 2:
            return 1
        if pc == 1:
            return int(s >= 2 or (s == 1 and not hv))
        return int(s >= 3)

    if pc == 2:
        return int(s >= 3 or (s == 2 and (sap or bcup)) or (s == 1 and bcup))
    if pc == 1:
        return int(s >= 4 or (s == 3 and (sap or bcup)) or (s == 2 and bcup and not h1))
    return int(s >= 5 or (s == 4 and (sap or bcup)))

# Enumerate every automaton state reachable from a non-forbidden fixed prefix of
# length at most eight. The scan never needs longer prefixes because the password
# width is eight.
init = (0, 0, NIL, NIL, NIL)
seen = {init}
frontier = {init}
for _depth in range(8):
    nxt = {step(st, x) for st in frontier for x in letters}
    frontier = nxt - seen
    seen |= nxt

states = sorted(seen)
index = {st: i for i, st in enumerate(states)}

# Exact backwards feasibility. exact[k][state] is whether exactly k further
# free letters can complete the requirements. This is the same decision as
# feasibility_oracle.py's forward enumeration, computed once for all states.
exact = [bytes(1 if st[0] and st[1] >= 2 else 0 for st in states)]
for _k in range(1, 6):
    prevf = exact[-1]
    cur = bytearray(len(states))
    for i, st in enumerate(states):
        cur[i] = int(any(prevf[index[step(st, x)]] for x in letters))
    exact.append(bytes(cur))

mismatches = []
checks = 0
for st in states:
    if st[3] == NIL:
        continue
    for s in range(6):
        checks += 1
        want = exact[s][index[st]]
        got = closed(st, s)
        if got != want:
            mismatches.append((st, s, got, want))

print(f"reachable-states={len(states)} checks={checks} mismatches={len(mismatches)}")
if mismatches:
    for row in mismatches[:10]:
        print("MISMATCH", row)
    raise SystemExit(1)
print("JOINT-PACKING-CLOSED-FORM-EXACT")
