# AoC-0 execution-driver red lane

Artifacts in this directory pin the smallest complete-program execution-driver loop before implementing it. The oracle uses generic `produce`/`consume` plain-int capabilities only; it contains no AoC puzzle logic and no custody/reference semantics.

Files:

- `driver-surface-proposal.md` — proposed minimal surface and implementation seam.
- `driver_seam_control.k` — green control measuring existing parse/lowering/evaluator behavior in complete-program mode.
- `aoc0_driver_oracle.k` — red-first oracle requiring the real driver loop: parse/lower, evaluate next dispatch, invoke membrane, feed tagged receipts back, continue/stop, and expose machine-readable failure rows.
- `suite.k` — programmable regression board.

Board measurements are recorded below after each measured run; do not copy stale counts forward without rerunning.
## Measured 2026-12-02

Measured tree: `/Users/larsde/src/aburo-aoc-driver-red`, branch `aoc-driver-red`, base HEAD `faa9020412a326b624f23efe4d6d1c2335d08fad`. Compiler: `/tmp/koru-home-overlay-probe/zig-out/bin/koruc`, with the same overlay first in `PATH` because nested regression runs spawn bare `koruc`.

- `capabilities/aoc-driver-red`: **1/2 passed** — `driver_seam_control.k` green; `aoc0_driver_oracle.k` red at compile time with `error[KORU002]: module not found: 'aburo/driver'` at `aoc0_driver_oracle.k:59`. Classification: **missing implementation**, precisely the runtime driver seam.
- Control executable output before the suite run: all four `PASS A0DRV-CONTROL-*` lines green in complete-program mode.
- `capabilities/bridge-seam-red`: **3/3 passed** — the manual membrane receipt-feedback oracle remains green.
- repository root: **1/1 passed** — structural itemizer conformance remains green.

`capabilities/execution-red`: **39/39 passed** — the existing lowering/evaluator oracle board remains green.
