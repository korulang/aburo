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

## Measured implementation 2026-12-02

Measured tree: `/Users/larsde/src/aburo-aoc-driver-impl`, branch `aoc-driver-impl`, base HEAD `d667000ecbeebdc1b3cd41d22604afaeb472356d` plus the lane's `src/driver.k` implementation diff. Compiler: `/Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc` (`koruc 0.1.7`, substrate HEAD `846cdb14b7a785d5bbf01f844731b7eaf13690b7`), with that directory first in `PATH` because nested regression runs spawn bare `koruc`.

- `capabilities/aoc-driver-red`: **2/2 passed** — control and execution-driver oracle green with oracle expectations unchanged.
- `capabilities/bridge-seam-red`: **3/3 passed**.
- `capabilities/execution-red`: **39/39 passed**.
- repository root: **1/1 passed**.

## Driver-integrated literal evidence 2026-12-02

Measured tree after merging plain-integer literal arguments into main and rebuilding `/Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc` at substrate HEAD `06c8a9390`: `capabilities/aoc-driver-red` **3/3 passed**. The new `driver_literal_oracle.k` proves `consume(value: 777)` returns `778` and `combine(a: 1, b: 2)` returns `12` through the real `aburo/driver:run` loop, not through a hand-fed membrane oracle. Prior merged-board evidence after the literal merge: parse-api-red **18/18**, execution-red **40/40**, bridge-seam-red **4/4**, aoc-driver-red **2/2** before the new case, root **1/1**.
