#!/usr/bin/env python3
"""Repeatable Aburo parser-scale benchmark runner.

Same harness family as run_bench.py: koruc compile is harness build cost,
never parser performance; the measured itemize/parse/lower phases execute
inside the compiled native probe at runtime. The difference is the scaling
dimension: the stream driver bench scales delivery count against constant
source; this bench scales SOURCE complexity against the itemizer/parser/
lowering front end.

Correctness gate: every emitted evidence row must match the generator's
exact expectations (parser_scale_expectations.json) — verdicts, counts,
overflow counters, and byte-exact span spot-checks — before any timing row
is admitted. A mismatch is not a slow benchmark: it is a correctness
verdict, reported exactly, and no summary is written.
"""
import json, os, pathlib, subprocess, sys, time

ROOT = pathlib.Path(__file__).resolve().parent
KORUC_DIR = pathlib.Path('/Users/larsde/src/koru-membrane-substrate/zig-out/bin')
RUNS = int(sys.argv[1]) if len(sys.argv) > 1 and sys.argv[1].isdigit() else 3
PROBE = ROOT / 'parser_scale_bench.k'
OUT = ROOT / 'a.out'

WORKLOAD = {0: 'chain_items', 1: 'handler_arms', 2: 'capture_blocks'}

def run(cmd, **kw):
    env = os.environ.copy()
    env['PATH'] = str(KORUC_DIR) + os.pathsep + env.get('PATH', '')
    return subprocess.run(cmd, cwd=ROOT, env=env, text=True, capture_output=True, **kw)

def validate(row, exp):
    """Exact structural assertions. Returns list of mismatches."""
    bad = []
    def chk(field, actual, want):
        if want is not None and actual != want:
            bad.append(f'{field}: got {actual}, want {want}')
    if row['verdict'] != exp.get('verdict', 0):
        bad.append(f"verdict: got {row['verdict']}, want {exp.get('verdict', 0)}")
    chk('itemcount', row['itemcount'], exp.get('items'))
    chk('itcount', row['itcount'], exp.get('items'))
    chk('itemoverflow', row['itemoverflow'], exp.get('itemoverflow'))
    chk('invocationcount', row['invocationcount'], exp.get('invocations'))
    chk('invocationoverflow', row['invocationoverflow'], exp.get('invocationoverflow'))
    chk('armcount', row['armcount'], exp.get('arms'))
    chk('armoverflow', row['armoverflow'], exp.get('armoverflow'))
    chk('capcount', row['capcount'], exp.get('caps'))
    chk('capoverflow', row['capoverflow'], exp.get('capoverflow'))
    chk('seedcount', row['seedcount'], exp.get('seeds'))
    chk('seedoverflow', row['seedoverflow'], exp.get('seedoverflow'))
    chk('writecount', row['writecount'], exp.get('writes'))
    chk('writeoverflow', row['writeoverflow'], exp.get('writeoverflow'))
    # completeness invariant: every invocation accounted for. lowering's
    # nodecount clamps at the 64-row table while parse's invocationcount is
    # the logical total; the oracle (LOWER-OVF) deliberately leaves the
    # overflow-case count disposition unpinned, so the gate pins exactly the
    # honesty invariant — represented rows plus explicit overflow rows must
    # equal the parse total — plus the exact overflow count itself.
    chk('lowernodeoverflow', row['lowernodeoverflow'], exp.get('invocationoverflow'))
    if 'invocations' in exp:
        total = row['lowernodecount'] + row['lowernodeoverflow']
        if total != exp['invocations']:
            bad.append(f"lowering completeness: nodecount {row['lowernodecount']} + nodeoverflow {row['lowernodeoverflow']} = {total}, want {exp['invocations']}")
    if 'arms' in exp:
        chk('lowerarmcount', row['lowerarmcount'], exp.get('arms'))
    # lowering must not refuse well-formed generated source
    chk('lowerrefusalcount', row['lowerrefusalcount'], 0)
    # byte-exact span spot checks
    chk('itstart0', row['itstart0'], exp.get('item0start'))
    chk('itend0', row['itend0'], exp.get('item0end'))
    chk('itstart15', row['itstart15'], exp.get('item15start'))
    chk('itend15', row['itend15'], exp.get('item15end'))
    for r in (0, 7, 31, 63):
        chk(f'call{r}start', row[f'call{r}start'], exp.get(f'call{r}start'))
        chk(f'call{r}end', row[f'call{r}end'], exp.get(f'call{r}end'))
        chk(f'verb{r}start', row[f'verb{r}start'], exp.get(f'verb{r}start'))
        chk(f'verb{r}end', row[f'verb{r}end'], exp.get(f'verb{r}end'))
    chk('arm0start', row['arm0start'], exp.get('arm0start'))
    chk('arm31start', row['arm31start'], exp.get('arm31start'))
    chk('capname0start', row['capname0start'], exp.get('capname0start'))
    chk('capname0end', row['capname0end'], exp.get('capname0end'))
    return bad

def main():
    if not OUT.exists() or '--rebuild' in sys.argv:
        b = run(['koruc', 'build', 'parser_scale_bench.k', '-OReleaseFast'])
        if b.returncode != 0:
            sys.stderr.write(b.stdout + b.stderr)
            raise SystemExit('parser-scale probe build failed')

    try:
        pin = subprocess.check_output(['git', '-C', str(ROOT), 'rev-parse', 'HEAD'], text=True).strip()
    except Exception:
        pin = 'unknown'

    exps = {(e['workload'], e['scale']): e for e in json.loads((ROOT / 'parser_scale_expectations.json').read_text())}

    raw_rows, failures = [], []
    for i in range(RUNS):
        r = run([str(OUT)], timeout=1800)
        if r.returncode != 0:
            sys.stderr.write(r.stdout[-3000:] + r.stderr[-3000:])
            raise SystemExit(f'parser-scale probe run {i} failed rc={r.returncode}')
        for line in r.stdout.splitlines():
            line = line.strip()
            if not line.startswith('{'):
                continue
            row = json.loads(line)
            if row['scale'] == 0:
                continue  # process warmup row, not a measurement
            row['workload'] = WORKLOAD[row['workloadcode']]
            row['run'] = i
            row['tree'] = pin
            row['clock'] = 'std/time:now monotonic Instant, process-relative ns'
            row['parse_increment_ns'] = row['parse_ns'] - row['itemize_ns']
            row['lower_increment_ns'] = row['lower_inclusive_ns'] - row['parse_ns']
            exp = exps.get((row['workload'], row['scale']))
            if exp is None:
                failures.append((row, ['no expectation row for workload+scale']))
                continue
            row['source_bytes'] = exp['source_bytes']
            bad = validate(row, exp)
            row['correct'] = 1 if not bad else 0
            if bad:
                failures.append((row, bad))
            raw_rows.append(row)

    if failures:
        for row, bad in failures[:12]:
            print(f"CORRECTNESS FAILURE {row['workload']} scale {row['scale']} run {row['run']}:", file=sys.stderr)
            for b in bad:
                print(f'  {b}', file=sys.stderr)
        raise SystemExit(f'correctness gate failed on {len(failures)} rows; no benchmark summary written')

    stamp = time.strftime('%Y-%m-%dT%H:%M:%S%z')
    with (ROOT / 'parser-scale-log.jsonl').open('a') as f:
        for row in raw_rows:
            row['logged_at'] = stamp
            f.write(json.dumps(row, sort_keys=True) + '\n')

    summary = {'tree': pin, 'runs': RUNS,
               'estimator': 'min ns across process runs; max/min spread reports variance on this noisy host',
               'correctness': 'all rows exact-match generator expectations: verdicts, counts, overflow counters, byte-exact span spot-checks',
               'workloads': {}, 'rows': len(raw_rows)}
    for workload in WORKLOAD.values():
        summary['workloads'][workload] = {}
        for scale in sorted({r['scale'] for r in raw_rows if r['workload'] == workload}):
            rows = [r for r in raw_rows if r['workload'] == workload and r['scale'] == scale]
            out = {'source_bytes': rows[0].get('source_bytes')}
            for k in ('itemize_ns', 'parse_ns', 'parse_increment_ns', 'lower_inclusive_ns', 'lower_increment_ns'):
                vals = [r[k] for r in rows]
                out[k] = {'min': min(vals), 'max': max(vals), 'spread': max(vals) - min(vals), 'values': vals}
            for k in ('itemcount', 'invocationcount', 'armcount', 'capcount', 'itemoverflow', 'invocationoverflow', 'armoverflow'):
                out[k] = rows[0][k]
            summary['workloads'][workload][str(scale)] = out
    (ROOT / 'parser-scale-summary.json').write_text(json.dumps(summary, indent=2, sort_keys=True) + '\n')
    print(json.dumps(summary, sort_keys=True))

main()
