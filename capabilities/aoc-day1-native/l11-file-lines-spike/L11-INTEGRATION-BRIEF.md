---
artifact: l11-file-lines-host-spike-brief
status: measured-spike
measured-base-tree: 7b02b5a4f490544e3e0384f18be4610c5ed6284c
measured-base-branch: main
spike-branch: l11-file-lines-spike
compiler: /Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc
compiler-tree: /Users/larsde/src/koru-membrane-substrate
compiler-head: 1a383b5ef2f6f22e05f216117d7d4f4f9c1e92a0
created: 2026-12-02
---

# L11 generic file-lines host producer — integration brief

## Verdict

A target-native `.kz` host proc can read a cwd-relative text file line by line,
parse decimal integer lines, emit each integer through the registered
dynamic-dispatch effect surface, and terminate through ordinary outcome
dispatch. This is compiled and executed evidence, not prose inference.

The working spike is deliberately generic: no frequency table, no counting
beyond the terminal line count, no top-three logic, and no AoC puzzle shape.

## Compiled proof

Files:

- `file_lines.kz` — host capability implementation.
- `file_lines_valid_oracle.k` — registered dynamic-dispatch positive oracle.
- `file_lines_failure_probe.k` — runtime input-shape classifier.
- `input/l11-lines.txt` — valid three-line input fixture: `101`, `202`, `303`.

Commands run from this spike directory:

```sh
/Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc run file_lines_valid_oracle.k
/Users/larsde/src/koru-membrane-substrate/zig-out/bin/koruc build file_lines_failure_probe.k
```

Positive output:

```text
PASS L11H-001 file-backed-three-line-ordered-generations keys-1,0,0,1,1,2,2,-1
PASS L11H-002 exact-file-payload-flow-101-202-303 done-count-3
PASS L11H-003 terminal-after-activations complete no-eval-or-driver-failure
```

The important positive evidence is not merely that the host proc ran. The
driver observed one producer invocation, two handler invocations for each of
the three file lines in generation order, then the terminal `done` invocation.
The exact payload flow was `101, 101, 202, 202, 303, 303`, because both the
first and second handler in each generation received the same delivery value,
followed by terminal count `3`.

## Input mechanics proven

`file_lines.kz` uses the aoc2026 sidecar shape in the ways that matter for the
Q1 steelman:

- the path is host-configured and cwd-relative (`input/l11-lines.txt`);
- text never crosses the Aburo membrane;
- the host owns decimal decoding;
- membrane deliveries are plain integers.

Unlike both the current aoc2026 capability and current `std/fs:read-lines`, the
spike does not slurp the whole file. It reads chunks and completes one line at
a time, so memory follows the longest line rather than file size. That is a
host implementation detail, not a membrane requirement. The fs model remains
relevant because its surface shape is per-line effect plus terminal outcome,
but its implementation comment at `koru_std/fs.kz:13-28` correctly marks true
constant-memory streaming aspirational for the existing stdlib implementation.

Line treatment in the spike:

- LF terminates a line;
- a trailing CR is stripped for CRLF input;
- horizontal whitespace around the decimal token is ignored;
- a trailing final newline does not create an extra empty line;
- an interior empty line is malformed decimal input;
- EOF without a trailing newline terminates the final line.

These are host-contract choices, not Aburo language semantics.

## Failure shapes measured

One compiled failure probe binary was run against four runtime input shapes.
The binary did not need recompilation when the file changed.

Missing file:

```text
file-lines: cannot open input/l11-lines.txt: FileNotFound
PASS L11F-001 missing-file failed-open-class1 no-deliveries
exit=0
```

Malformed first line:

```text
file-lines: malformed integer line: bad
PASS L11F-002 malformed-first-line failed-malformed-class3 no-deliveries
exit=0
```

Malformed line after one valid line:

```text
file-lines: malformed integer line: bad
PASS L11F-003 malformed-after-valid failed-malformed-class3 partial-first-line-delivered
exit=0
```

Empty file:

```text
PASS L11F-004 empty-file done-count0 no-deliveries
exit=0
```

So the loud failure shapes already available are:

1. host stderr diagnostics with exact path or malformed line text;
2. ordinary terminal outcome dispatch through `failed` with a plain-int class;
3. no membrane fallback or silent continuation;
4. valid empty input represented as `done 0`, not failure.

The partial-emission case is important: if line 1 is valid and line 2 is
malformed, line 1 is already in the invocation's delivery batch when the host
terminates `failed`. That is honest synchronous batch semantics. The consumer
must not interpret `failed` as erasing already admitted deliveries. If atomic
all-or-nothing file input is ever required, that is a different capability
contract, not a quiet patch to this one.

The spike's integer failure classes are lane-local evidence encodings:
`1` open failure, `2` read/allocation failure, `3` malformed decimal line.
They are sufficient for the membrane oracle because text outcomes do not cross
the current plain-int substrate. They are not proposed as final public error
vocabulary.

## Emission ABI and capacity

The producer does not know delivery capacity ahead of time. Its only emission
act is the generated effect callback spelling:

```zig
line(value);
```

The registration-generated collector records that payload into an
invocation-local batch. `koru_std/runtime.kz:292-299` shows the generated
recording helper: it checks foreign effect identity, checks current batch
capacity, mints the dense producer-local ordinal from the current count, and
stores kind-1 plain-int evidence. `koru_std/runtime.kz:300-315` copies that
batch beside the terminal `DispatchResult` once when the invocation ends.
`koru_std/interpreter.contracts.kz:32-66` fixes the current batch at 16 rows
and defines the delivery envelope. `koru_std/runtime.scopeverbs.kz:57-64`
projects at most 16 deliveries through `invoke-ordinal`; `:88` refuses larger
counts loudly.

A 17-line valid input was run against the compiled probe. Result:

```text
exit=134
thread ... panic: ordinal effect delivery capacity overflow
output_emitted.zig:351:83: ... in __koru_recordEffectDelivery
```

This panic happens before driver admission. It is loud, not silent truncation.

Consequence for the 21-line sample: nothing in the host-capability spelling or
producer implementation needs a capacity parameter or prescaling knowledge.
Once L00 scales or honestly windows the substrate batch, invoke projection,
driver admission rows, receipt rows, and evaluator schedule rows, the same
producer shape should carry 21 lines. That is not yet proven today because
those capacity lanes are exactly L00; the compiled proof here covers three
lines, and the 17-line run proves the present ceiling is enforced loudly.

There is also a receipt-row ceiling independent of delivery capacity. Three
lines with two handlers per line exactly fill the current eight receipt rows:
one producer receipt, six generation handler receipts, one terminal receipt.
A 21-line sample with the same two-handler chain needs 44 receipts. L00 must
scale or window that side too; increasing only the 16-delivery batch is not
enough.

## Exact minimal capability spelling recommendation

Under the Q1 steelman — host-configured path, plain-int deliveries — the
minimal honest host capability contract is the spelling already compiled in
this spike:

```koru
~pub tor file-lines { }
! line i64
| done i64
| failed i64
```

Recommended registration alias for the oracle lane:

```koru
std/runtime:register(scope: "l11-file-lines") {
    linefixture.file_lines:file-lines -> file-lines
    consume-line
    finish-lines
    fail-lines
}
```

Recommended Aburo-facing protocol shape:

```text
file-lines()
! line l |> consume-line(value: l)
| done n |> finish-lines(value: n)
| failed f |> fail-lines(value: f)
```

The contract facts are:

- no input arguments, because the path is host-configured under Q1;
- `line i64` is the only stream delivery;
- `done i64` carries the number of emitted lines;
- `failed i64` carries a small host error class until text transport exists;
- empty input is `done 0`;
- malformed or missing input is `failed` plus host stderr detail;
- partial valid deliveries may precede `failed`.

If Lars rejects even integer failure classes as premature vocabulary, the
smaller compilable variant is payloadless `| failed`; the substrate's typed
outcome adapter explicitly accepts integer payloads and empty-struct payloads
(`koru_std/runtime.kz:535-558`). I do not recommend panic as the normal
contract because it bypasses the effect protocol and destroys the host process
before the driver can observe terminal evidence. Panic remains appropriate for
substrate invariants such as capacity overflow, not for ordinary missing or
malformed input.

## What remains blocked

Blocked on Q1:

- whether this host-configured-path/plain-int contract is the authoritative
  Day 1 input contract at all;
- whether decimal whitespace treatment and signed decimal input are part of
  the generic contract;
- final public failure vocabulary. The integer classes in this spike are test
  evidence, not a language ruling.

Blocked on L00:

- 21 deliveries in one producer invocation;
- 44 receipt rows for the canonical two-handler-per-line chain;
- honest scaling or windowing of batch/admission/receipt/schedule evidence.

Not blocked by this host capability:

- target-native file reading;
- cwd-relative sidecar input;
- decimal parsing in the host;
- plain-int effect emission through registered dynamic dispatch;
- terminal outcome selection for `done` versus `failed`;
- empty-file and malformed-file loud behavior.

## Integration instruction for the L11 oracle lane

Use `file_lines.kz` as the reusable host fixture shape, but rename the input
sidecar to the oracle's checked-in sample path when L11 is commissioned. Do not
put frequency logic in the host. The oracle should assert ordered payload
activations, terminal-after-activations, missing-file failure, malformed-file
failure, and empty-file `done 0`. Treat the 21-line sample as red until L00
capacity scaling lands; a smaller three-line host-side control is already green
here and must not be represented as proof of sample-scale transport.
