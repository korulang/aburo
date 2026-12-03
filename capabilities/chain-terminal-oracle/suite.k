// Chain terminal oracle lane suite. Run from this directory:
//
//   cd capabilities/chain-terminal-oracle
//   /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc suite.k test

std/compiler:paths {
    koru: {{ ENTRY }}/../../../../../koru-libs
}

import koru/regressions

koru/regressions:case(chain terminal ownership oracle) {
  "file": "chain_terminal_oracle.k",
  "category": ["execution", "driver", "host-output", "oracle"],
  "tags": ["chain-terminal-oracle", "terminal-arm", "chain-ownership", "print-int", "end-to-end"]
}
