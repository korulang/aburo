#!/usr/bin/env python3
"""Acceptance harness for the widened-cell lane: koruc run per capacity
variant, input staged as input/day01.txt, correctness against the
independently computed reference in expected.json."""
import json, os, re, shutil, subprocess, time

HERE = os.path.dirname(os.path.abspath(__file__))
KORUC = "/Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc"

from run_scale import TEMPLATE  # reuse the verbatim oracle template

def main():
    caps = [int(x) for x in os.environ.get("CAPS", "256").split(",")]
    scales = [int(x) for x in os.environ.get("SCALES", "21,600").split(",")]
    expected = json.load(open(os.path.join(HERE, "expected.json")))
    out = {"variants": {}}
    for cap in caps:
        src = TEMPLATE.replace("%CAP%", str(cap))
        kfile = os.path.join(HERE, "day1_scale_cap%d.k" % cap)
        open(kfile, "w").write(src)
        vres = {"scales": {}}
        for scale in scales:
            shutil.copyfile(os.path.join(HERE, "input", "lines_%d.txt" % scale),
                            os.path.join(HERE, "input", "day01.txt"))
            t0 = time.time()
            proc = subprocess.run([KORUC, "run", kfile], cwd=HERE,
                                  capture_output=True, text=True, timeout=7200)
            wall = time.time() - t0
            lines = [l for l in proc.stdout.splitlines() if l.strip()]
            answer = None
            for l in lines:
                if re.fullmatch(r"-?\d+", l.strip()):
                    answer = int(l.strip())
                    break
            diag = None
            m = re.search(r"DIAG complete=(\S+) parse=(\S+) evalf=(\S+).*driverf=(\S+)", proc.stdout)
            if m:
                diag = {"complete": int(m.group(1)), "parse": int(m.group(2)),
                        "evalf": int(m.group(3)), "driverf": int(m.group(4))}
            ref = expected[str(scale)]
            correct = 1 if answer == ref["product"] else 0
            vres["scales"][str(scale)] = {
                "expected_product": ref["product"], "observed_answer": answer,
                "correct": correct, "distinct_in_input": ref["distinct"],
                "wall_s": round(wall, 2), "diag": diag,
                "stdout_head": lines[:3], "stderr_tail": proc.stderr[-300:],
            }
            print("cap%d scale%d: answer=%s expected=%s correct=%d wall=%.1fs diag=%s" %
                  (cap, scale, answer, ref["product"], correct, wall, diag))
        out["variants"]["cap%d" % cap] = vres
    json.dump(out, open(os.path.join(HERE, "acceptance.json"), "w"), indent=2, sort_keys=True)
    print("acceptance.json written")

if __name__ == "__main__":
    main()
