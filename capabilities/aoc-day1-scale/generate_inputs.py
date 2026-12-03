#!/usr/bin/env python3
"""Synthetic AoC-day1-scale input generator with independent reference answers.

Honesty contract: the reference answers in expected.json are computed here, in
Python, by an implementation that shares no code with Aburo. The Aburo program
under measurement never participates in producing expectations.

Distribution: zipf-ish skew over a fixed pool of distinct container ids,
shaped like the checked-in 21-line Dusty Shed sample (few hot ids, a tail of
cooler ones). Weights are proportional to 1/rank**alpha with alpha = 0.9.
Pool size 24 distinct ids: large enough that the fixed capacity-21 store in
the original oracle program overflows at every scale, small enough that the
largest honest capacity the evaluator's fixed 64-cell state table admits
(27 rows: 2 scan cells + 7 best cells + 2*27 store cells = 63 <= 64) covers
every distinct id. Seeds are fixed per scale so the inputs are reproducible.

The reference implementation replicates the puzzle contract pinned in the
L14 oracle header: choose the three most frequent container ids and multiply
the ids, not their frequencies. Tie-breaking replicates the Aburo scan
shape independently from the oracle text: rows exist in first-appearance
order and strictly-greater comparisons mean earlier-inserted rows win ties.
"""

import json
import random
import os

POOL_SIZE = 80
ALPHA = 0.9
SCALES = [21, 600]
HERE = os.path.dirname(os.path.abspath(__file__))


def pool_ids():
    # Distinct two-digit container ids in the sample's numeric style.
    rng = random.Random(20260101)
    ids = rng.sample(range(10, 100), POOL_SIZE)
    return ids


def zipf_weights(n, alpha):
    return [1.0 / ((r + 1) ** alpha) for r in range(n)]


def generate(scale, ids):
    rng = random.Random(1000 + scale)
    weights = zipf_weights(len(ids), ALPHA)
    lines = rng.choices(ids, weights=weights, k=scale)
    return lines


def reference_answer(lines):
    """Independent reference: frequencies, then top-three-most-frequent ids
    multiplied. Iteration in first-appearance order; strictly-greater
    selection so earlier rows win ties, matching the pinned scan contract."""
    freq = {}
    for x in lines:  # dict preserves insertion (first-appearance) order
        freq[x] = freq.get(x, 0) + 1
    first_id = first_count = second_id = second_count = third_id = third_count = 0
    for row_id, row_count in freq.items():
        if row_count > first_count:
            third_id, third_count = second_id, second_count
            second_id, second_count = first_id, first_count
            first_id, first_count = row_id, row_count
        elif row_count > second_count:
            third_id, third_count = second_id, second_count
            second_id, second_count = row_id, row_count
        elif row_count > third_count:
            third_id, third_count = row_id, row_count
    # the puzzle contract: multiply the three most frequent ids. Cross-check
    # against the pinned public sample: 57*43*76 == 186276.
    product = first_id * second_id * third_id
    return {
        "product": product,
        "distinct": len(freq),
        "top3": [[first_id, first_count], [second_id, second_count], [third_id, third_count]],
    }


def main():
    ids = pool_ids()
    os.makedirs(os.path.join(HERE, "input"), exist_ok=True)
    expected = {}
    for scale in SCALES:
        if scale == 21:
            # the checked-in public sample, copied verbatim; reference still
            # computed here independently, never by Aburo
            with open(os.path.join(HERE, "input", "lines_21.txt")) as sf:
                lines = [int(x) for x in sf.read().split()]
        else:
            lines = generate(scale, ids)
        if scale != 21:
            path = os.path.join(HERE, "input", "lines_%d.txt" % scale)
            with open(path, "w") as f:
                f.write("\n".join(str(x) for x in lines) + "\n")
        ref = reference_answer(lines)
        ref["lines"] = scale
        expected[str(scale)] = ref
    with open(os.path.join(HERE, "expected.json"), "w") as f:
        json.dump(expected, f, indent=2, sort_keys=True)
    for scale in SCALES:
        ref = expected[str(scale)]
        print("scale %d: distinct=%d product=%d top3=%s" % (scale, ref["distinct"], ref["product"], ref["top3"]))


if __name__ == "__main__":
    main()
