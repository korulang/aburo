#!/bin/bash
# usage: buildrun.sh <file.k> — clean compile + run, evidence to stdout
cd "$(dirname "$0")"
rm -rf zig-cache .zig-cache zig-out a.out backend backend.o build.zig build_output.zig build_backend.zig backend_output_emitted.zig output_emitted.zig compiler_env.json program.ast.json compile.log 2>/dev/null
PATH="/Users/larsde/src/koru-membrane-substrate/zig-out/bin:$PATH" koruc "$1" > compile.log 2>&1
rc=$?
if [ $rc -ne 0 ]; then echo "COMPILE-FAIL rc=$rc"; tail -20 compile.log; exit 1; fi
./a.out 2>&1
