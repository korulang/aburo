#!/usr/bin/env python3
# Measured evidence for the AoC 2015 day 22 part 2 capacity blocker.
# Independent Dijkstra port of the statement rules in hard mode, boss
# 55hp/8dmg exactly as the reference corpus input.txt pins, counting the
# search resources the correct uniform-cost search consumes. Not puzzle
# logic for the vertical — measurement evidence only. Run: python3
# measure_part2.py — prints answer 1289 (matching the reference
# actual.txt pin) plus pops/pushes/distinct-states/peak-frontier.

import heapq

def measure(hard):
    start = (50, 500, 55, 0, 0, 0)
    dist = {start: 0}
    pq = [(0, start)]
    peak = 1
    pops = pushes = 0
    while pq:
        cost, st8 = heapq.heappop(pq)
        pops += 1
        if cost != dist.get(st8):
            continue
        php, pm, bhp, pt, st, rt = st8
        if bhp <= 0:
            return dict(answer=cost, pops=pops, pushes=pushes,
                        states=len(dist), peakfrontier=peak)
        def tick(php, pm, bhp, pt, st, rt):
            if pt > 0:
                bhp -= 3
                pt -= 1
            if rt > 0:
                pm += 101
                rt -= 1
            if st > 0:
                st -= 1
            return php, pm, bhp, pt, st, rt
        php2 = php - (1 if hard else 0)
        if php2 <= 0:
            continue
        php_, pm_, bhp_, pt_, stx, rt_ = tick(php2, pm, bhp, pt, st, rt)
        def push(ns, nc):
            nonlocal pushes, peak
            if nc < dist.get(ns, 1 << 60):
                dist[ns] = nc
                heapq.heappush(pq, (nc, ns))
                pushes += 1
                if len(pq) > peak:
                    peak = len(pq)
        if bhp_ <= 0:
            push((php_, pm_, bhp_, pt_, stx, rt_), cost)
            continue
        for code, mcost in ((1, 53), (2, 73), (3, 113), (4, 173), (5, 229)):
            if mcost > pm_:
                continue
            if code == 3 and stx > 0:
                continue
            if code == 4 and pt_ > 0:
                continue
            if code == 5 and rt_ > 0:
                continue
            hp2, pm2, bh2, pt2, st2, rt2 = php_, pm_ - mcost, bhp_, pt_, stx, rt_
            if code == 1:
                bh2 -= 4
            if code == 2:
                bh2 -= 2
                hp2 += 2
            if code == 3:
                st2 = 6
            if code == 4:
                pt2 = 6
            if code == 5:
                rt2 = 5
            hp3, pm3, bh3, pt3, st3, rt3 = tick(hp2, pm2, bh2, pt2, st2, rt2)
            nc = cost + mcost
            if bh3 <= 0:
                push((hp3, pm3, bh3, pt3, st3, rt3), nc)
                continue
            armor = 7 if st3 > 0 else 0
            hp3 -= max(1, 8 - armor)
            if hp3 <= 0:
                continue
            push((hp3, pm3, bh3, pt3, st3, rt3), nc)

if __name__ == "__main__":
    print("easy:", measure(False))
    print("hard:", measure(True))
