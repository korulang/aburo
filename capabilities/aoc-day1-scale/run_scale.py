#!/usr/bin/env python3
"""AoC day1 native real-input-scale measurement harness.

Measurement only — no semantics changed. The Aburo program text is the L14
oracle's day1-source verbatim except exactly one token: the store capacity
parameter, which is the mission-designated honest scaling surface.

Protocol per binary:
  1. compile once per capacity variant (koruc build, Debug like the oracles)
  2. per scale: stage input/lines_N.txt as input/day01.txt, run the binary
     RUNS times, take min wall time, parse stdout
  3. correctness gate: the first stdout line must equal the reference product
     in expected.json (independently computed by generate_inputs.py)

The harness writes results.json and never edits anything outside this
directory. zig-cache/.zig-cache and build artifacts are cleaned between
compiles because the disk is constrained.
"""

import json
import os
import re
import shutil
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
KORUC = "/Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc"
RUNS = int(sys.argv[1]) if len(sys.argv) > 1 else 3
SCALES = [200, 500, 1000]

# The Aburo program under test. Verbatim the L14 oracle day1-source string
# except `capacity: %CAP%`. The final host block differs from L14 only in
# that diagnostics are emitted unconditionally — measurement needs the
# invocation and failure evidence on every run, not only on failure.
TEMPLATE = r'''// AOC-DAY1-SCALE — measurement harness oracle. L14 day1-source verbatim
// except the store capacity parameter (%CAP% here). Diagnostics unconditional.
//~ run

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    hostcap: {{ ENTRY }}
}

import aburo/driver
import aburo/lowering
import hostcap/file_lines_day1
import hostcap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "aoc-day1-scale") {
    hostcap.file_lines_day1:file-lines -> file-lines
    hostcap.print_int:print-int -> print-int
}

tor day1-source { } -> string
day1-source -> "store(freqs, capacity: %CAP%) {\n    id: i64\n    count: i64\n}\n\ncapture(scan) {\n    hit: 0\n    prev: 0\n}\n\ncapture(best) {\n    first_id: 0\n    first_count: 0\n    second_id: 0\n    second_count: 0\n    third_id: 0\n    third_count: 0\n    product: 0\n}\n\nfile-lines()\n! line l |> for(0..freqs.count)\n    ! each i |> switch()\n        | [freqs[i].id == l] |> stored {\n            freqs[i].count: freqs[i].count + 1\n        } |> captured {\n            scan.hit: scan.hit + 1\n        }\n    | done |> switch()\n        | [scan.hit > scan.prev] |> captured {\n            scan.prev: scan.hit\n        }\n        | default |> insert(freqs) {\n            id: l\n            count: 1\n        }\n| done n |> for(0..freqs.count)\n    ! each i |> switch()\n        | [freqs[i].count > best.first_count] |> captured {\n            best.third_id: best.second_id\n            best.third_count: best.second_count\n            best.second_id: best.first_id\n            best.second_count: best.first_count\n            best.first_id: freqs[i].id\n            best.first_count: freqs[i].count\n            best.product: freqs[i].id * best.first_id * best.second_id\n        }\n        | [freqs[i].count > best.second_count] |> captured {\n            best.third_id: best.second_id\n            best.third_count: best.second_count\n            best.second_id: freqs[i].id\n            best.second_count: freqs[i].count\n            best.product: best.first_id * freqs[i].id * best.second_id\n        }\n        | [freqs[i].count > best.third_count] |> captured {\n            best.third_id: freqs[i].id\n            best.third_count: freqs[i].count\n            best.product: best.first_id * best.second_id * freqs[i].id\n        }\n    | done |> print-int(value: best.product)\n| failed f |> print-int(value: f)"

day1-source(): src
|> aburo/lowering:lower(source: src, mode: 0): l
|> aburo/driver:run(source: src, scope: "aoc-day1-scale"): r
|> std/io:print.ln("DIAG complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} evaln0={{ r.evalfailurenodes[0]:d }} evalc0={{ r.evalfailureclasses[0]:d }} driverf={{ r.driverfailurecount:d }} drivern0={{ r.driverfailurenodes[0]:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }} exprs={{ l.exprcount:d }}")
'''


def clean_build_artifacts():
    for name in ("zig-cache", ".zig-cache", "zig-out"):
        p = os.path.join(HERE, name)
        if os.path.isdir(p):
            shutil.rmtree(p, ignore_errors=True)
    for name in ("backend", "backend.o"):
        p = os.path.join(HERE, name)
        if os.path.isfile(p):
            os.remove(p)


def build_variant(cap):
    src = TEMPLATE.replace("%CAP%", str(cap))
    kfile = os.path.join(HERE, "day1_scale_cap%d.k" % cap)
    with open(kfile, "w") as f:
        f.write(src)
    exe = os.path.join(HERE, "scale_cap%d" % cap)
    t0 = time.time()
    proc = subprocess.run(
        [KORUC, "build", kfile, "-o", os.path.join(HERE, "scale_cap%d_output.zig" % cap)],
        cwd=HERE, capture_output=True, text=True)
    compile_s = time.time() - t0
    # koruc build leaves a `backend` binary in cwd (zig-cache layout); locate it
    binary = os.path.join(HERE, "a.out")
    ok = proc.returncode == 0 and os.path.isfile(binary)
    if ok:
        shutil.move(binary, exe)
    return {
        "cap": cap, "compile_ok": ok, "compile_s": round(compile_s, 1),
        "compile_stderr_tail": proc.stderr[-500:] if not ok else "",
        "binary": exe if ok else None,
    }


def run_once(binary):
    t0 = time.perf_counter()
    proc = subprocess.run([binary], cwd=HERE, capture_output=True, text=True, timeout=3600)
    wall = time.perf_counter() - t0
    return wall, proc.stdout, proc.stderr, proc.returncode


def parse_diag(stdout):
    m = re.search(r"DIAG complete=(\S+) parse=(\S+) evalf=(\S+) evaln0=(\S+) evalc0=(\S+) driverf=(\S+) drivern0=(\S+) driverc0=(\S+) inv=(\S+)", stdout)
    if not m:
        return None
    keys = ["complete", "parse", "evalf", "evaln0", "evalc0", "driverf", "drivern0", "driverc0", "inv"]
    return dict(zip(keys, [int(x) for x in m.groups()]))


def main():
    with open(os.path.join(HERE, "expected.json")) as f:
        expected = json.load(f)

    results = {"tree": subprocess.run(["git", "rev-parse", "HEAD"], capture_output=True, text=True, cwd=HERE).stdout.strip(),
               "runs_per_measurement": RUNS, "variants": {}}

    caps = [int(x) for x in os.environ.get("CAPS", "21,27").split(",")]
    scales_env = os.environ.get("SCALES")
    scales = [int(x) for x in scales_env.split(",")] if scales_env else SCALES

    for cap in caps:
        clean_build_artifacts()
        binfo = build_variant(cap)
        vkey = "cap%d" % cap
        results["variants"][vkey] = {"build": binfo, "scales": {}}
        if not binfo["compile_ok"]:
            print("cap%d COMPILE FAILED" % cap)
            print(binfo["compile_stderr_tail"])
            continue
        print("cap%d compiled in %.1fs" % (cap, binfo["compile_s"]))
        for scale in scales:
            shutil.copyfile(os.path.join(HERE, "input", "lines_%d.txt" % scale),
                            os.path.join(HERE, "input", "day01.txt"))
            walls = []
            stdout0 = None
            for r in range(RUNS):
                wall, out, err, rc = run_once(binfo["binary"])
                walls.append(wall)
                if stdout0 is None:
                    stdout0 = out
            lines = [l for l in stdout0.splitlines() if l.strip()]
            answer = int(lines[0]) if lines and re.fullmatch(r"-?\d+", lines[0].strip()) else None
            diag = parse_diag(stdout0)
            ref = expected[str(scale)]
            correct = 1 if answer == ref["product"] else 0
            row = {
                "lines": scale,
                "expected_product": ref["product"],
                "observed_answer": answer,
                "correct": correct,
                "distinct_in_input": ref["distinct"],
                "wall_min_s": round(min(walls), 4),
                "wall_all_s": [round(w, 4) for w in walls],
                "diag": diag,
                "stdout_first_lines": lines[:3],
            }
            results["variants"][vkey]["scales"][str(scale)] = row
            print("cap%d scale%d: answer=%s expected=%s correct=%d wall_min=%.3fs inv=%s evalf=%s evalc0=%s driverf=%s driverc0=%s" % (
                cap, scale, answer, ref["product"], correct, min(walls),
                diag["inv"] if diag else "?", diag["evalf"] if diag else "?",
                diag["evalc0"] if diag else "?", diag["driverf"] if diag else "?",
                diag["driverc0"] if diag else "?"))
        # free disk before next compile
        if binfo["binary"] and os.path.isfile(binfo["binary"]):
            os.remove(binfo["binary"])
        clean_build_artifacts()

    with open(os.path.join(HERE, "results.json"), "w") as f:
        json.dump(results, f, indent=2, sort_keys=True)
    print("results.json written")


if __name__ == "__main__":
    main()
