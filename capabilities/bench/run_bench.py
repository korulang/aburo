#!/usr/bin/env python3
"""Repeatable Aburo stream-driver benchmark runner.

Runs the committed native probe N times, validates correctness gates, writes
machine-readable raw rows to bench-log.jsonl, and writes aggregate min/max
statistics to baseline-summary.json. Compile time is intentionally excluded:
koruc compilation is harness build cost, not Aburo parser performance.
"""
import json, os, pathlib, subprocess, sys, time

ROOT = pathlib.Path(__file__).resolve().parent
KORUC_DIR = pathlib.Path('/Users/larsde/src/koru-membrane-substrate/zig-out/bin')
RUNS = int(sys.argv[1]) if len(sys.argv) > 1 else 3

def run(cmd, **kw):
    env = os.environ.copy()
    env['PATH'] = str(KORUC_DIR) + os.pathsep + env.get('PATH', '')
    return subprocess.run(cmd, cwd=ROOT, env=env, text=True, capture_output=True, **kw)

if not (ROOT / 'a.out').exists() or '--rebuild' in sys.argv:
    b = run(['koruc', 'build', 'stream_driver_bench.k', '-OReleaseFast'])
    if b.returncode != 0:
        sys.stderr.write(b.stdout + b.stderr)
        raise SystemExit('benchmark probe build failed')

try:
    pin = subprocess.check_output(['git', '-C', str(ROOT), 'rev-parse', 'HEAD'], text=True).strip()
except Exception:
    pin = 'unknown'

raw_rows = []
for i in range(RUNS):
    r = run([str(ROOT / 'a.out')])
    if r.returncode != 0:
        sys.stderr.write(r.stdout + r.stderr)
        raise SystemExit(f'benchmark probe run {i} failed rc={r.returncode}')
    for line in r.stdout.splitlines():
        row = json.loads(line)
        row['run'] = i
        row['tree'] = pin
        row['clock'] = 'std/time:now monotonic Instant, process-relative ns'
        row['lower_increment_ns'] = row['lower_inclusive_ns'] - row['parse_ns']
        row['driver_post_lowering_ns'] = row['driver_total_inclusive_ns'] - row['lower_inclusive_ns']
        raw_rows.append(row)

bad = [r for r in raw_rows if r.get('correct') != 1]
if bad:
    for r in bad:
        print(json.dumps(r), file=sys.stderr)
    raise SystemExit('correctness gate failed; no benchmark summary written')

stamp = time.strftime('%Y-%m-%dT%H:%M:%S%z')
with (ROOT / 'bench-log.jsonl').open('a') as f:
    for row in raw_rows:
        row['logged_at'] = stamp
        f.write(json.dumps(row, sort_keys=True) + '\n')

summary = {'tree': pin, 'runs': RUNS, 'estimator': 'min ns across process runs; max/min spread reports variance on this noisy host', 'phases': {}, 'rows': len(raw_rows)}
for scale in sorted({r['scale'] for r in raw_rows}):
    rows = [r for r in raw_rows if r['scale'] == scale]
    out = {'invocations_expected': rows[0]['invocations_expected']}
    for k in ('parse_ns', 'lower_inclusive_ns', 'lower_increment_ns', 'driver_total_inclusive_ns', 'driver_post_lowering_ns'):
        vals = [r[k] for r in rows]
        out[k] = {'min': min(vals), 'max': max(vals), 'spread': max(vals) - min(vals), 'values': vals}
    summary['phases'][str(scale)] = out
(ROOT / 'baseline-summary.json').write_text(json.dumps(summary, indent=2, sort_keys=True) + '\n')
print(json.dumps(summary, sort_keys=True))
