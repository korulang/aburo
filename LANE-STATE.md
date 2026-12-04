# class23 lane state (recover after context summarization)

Lane: /Users/larsde/src/aburo/.lanes/class23 (worktree on 46a48b8, detached)
koruc: /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc
compile: cd capabilities/aoc-day3-native && rm zig-cache .zig-cache zig-out a.out backend* build*.zig output_emitted.zig compiler_env.json program.ast.json; koruc <file.k>; ./a.out  (~3min)

## DONE
- ROOT CAUSE of driverc0=23: NOT topology. Guard `[0 < k + 1]` uses `<` which was
  absent from cmpop grammar (src/itemizer.k). Line fails shape parse -> scan-ok=0
  -> arm row never written -> zeroed row = phantom kind-0 outcome arm ->
  contract validation 23. Evidence: probe_struct.k lowering rows an12=0..0.
- FIX APPLIED (3 files, uncommitted):
  - src/itemizer.k cmpop grammar: added `[ \t]*<[ \t]*` alternative
  - src/parse_api.k cmpop-of: added `| [text[0] == 60] -> 3`
  - src/evaluator.k cmp-values: added `| [op == 3 and a < b] -> 1`
- RESULT: driverc0=23 GONE. Now: evalf=1 evalc0=6 driverf=0 inv=1 nodes=5 exprs=111
  (both L16-001 and L16-002; 002 evalc0=6). Class 6 = operand legibility/type failure.

## NOW
- Diagnosing evalc0=6: need evalfailurenodes[0]+activations. probe_eval.k being built.
- probe_struct.k = lowering-only evidence printer (compiled faster, keep it).
- Oracle text positions map: node0 grid-ints-all@339 armless; arm5 `| done n`@666 kind0;
  loop2 699-976; loop3 chain 977-2260; print-int@2275 in arm14 done@2261.
- Guards in oracle: loop3 first guard `[0 < k + 1]` = always-true calc arm, default is no-op.
- Controls to verify at end: L14 186276, COUNTIDX, ROWS34, BARELEAF, EXPWIDTH, CTL, probe_count 5/5/5.
- Commit needs ## World Model + ## Membrane sections (membrane skill in .claude/skills/membrane).
- Do not edit main; lane only. Do not weaken oracle expects (30 then 5 + PASS lines).

## UPDATE 2
- probe_eval.k: oracle day3-source verbatim + evalfailure node/class diagnostics.
  First compile failed: driver run Output has NO evalfailureactivations field — removed.
  Recompiling in background shell pecompile2.
- buildrun.sh in capabilities/aoc-day3-native: clean+compile+run helper.
- cmp-values op3 added in evaluator.k BUT NOTE line ~499 has op==3 in arith-op
  (multiply) — unrelated, fine.
- class 6 sites in eval-expr: leaf kind not in {2 literal,3 capture,4 store-index,
  5 store-count} or row/depth invalid; binding references are leafkind 1 resolved
  elsewhere (eval-expr-bound with bind1/bind2 params).

## UPDATE 3
- probe_eval: E complete=0 evalf=1 evalc0=6 evaln0=-1 driverf=0 inv=1 r0=5 r1=0
  (node -1 = write-schedule keyed failure; print-int never fired)
- BISECT battery (probe_bisect.k, one compile 3 variants):
  A (oracle verbatim) evalc0=6; B (loop3 body reduced to count+1) evalc0=6;
  C (calc.q literal) evalc0=6 — ALL SAME. Failure is in nested-loop3 expansion
  itself or earlier, NOT in calc expressions nor binding k.
- count_in_index_pin shape (loop2 off done n) is GREEN on main — the new territory
  is exactly loop3 chained off loop2's done arm.
- struct2 running: probe_struct.k extended with forcount/forlinestarts/forlo/hiexprs,
  armcontrolparents, guard rows — structural evidence for loop3 control rows.
- Suspects: (1) loop3 forrow hi/lo expr rows invalid -> eval-expr(row<0) fail 6;
  (2) armbody-for-shape or ctl-second-pass not recognizing `| done |> for` chained
  line as a for control (scan suppressed, for row missing); (3) armcontrolparents
  mis-parenting loop3 arms at indent 8 vs done at indent 4.
