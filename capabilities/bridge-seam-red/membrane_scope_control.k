// MEMBRANE-SCOPE-CONTROL — substrate control for the bridge seam probe.
//
// Green today. It proves that the existing Koru runtime substrate already
// performs registration-derived dynamic dispatch for pure Koru capabilities:
// `produce` and `consume` are registered by spelling, looked up through
// `get-scope`, and invoked through the returned dispatcher. This control is
// deliberately wire-driven because it measures the EXISTING substrate only.
// The membrane oracle separately forbids wire reparse as the Aburo envelope
// path; nothing here is offered as that membrane.
//~ run
//~ expect: PASS MEMBRANE-SCOPE-CONTROL registration-derived-dynamic-dispatch consume-received-777 returned-778

import std/runtime
import std/interpreter
import std/io

pub tor produce { } -> i64
produce -> 777

pub tor consume { value: i64 } -> i64
consume -> value + 1

std/runtime:register(scope: "membrane-probe") {
    produce
    consume
}

std/runtime:get-scope(name: "membrane-probe")
| scope s |> std/interpreter:run(source: "produce()", s.dispatcher)
    | result _ |> std/interpreter:run(source: "consume(value: 777)", s.dispatcher)
        | result r1 |> std/interpreter:value.stringify(r1.value): j
            |> if(j == "{\"branch\":\"ok\",\"fields\":{\"value\":778}}" or j == "{\"branch\":\"ok\",\"fields\":[778]}" or j == "778" or j == "{\"branch\":\"\",\"value\":778}")
                | then |> std/io:print.ln("PASS MEMBRANE-SCOPE-CONTROL registration-derived-dynamic-dispatch consume-received-777 returned-778")
                | else |> std/io:print.ln("RED MEMBRANE-SCOPE-CONTROL unexpected-consume-value {{ j:s }}")
        | unhandled-branch _ |> std/io:print.ln("RED MEMBRANE-SCOPE-CONTROL consume-unhandled")
        | exhausted _ |> std/io:print.ln("RED MEMBRANE-SCOPE-CONTROL consume-exhausted")
        | parse-error e |> std/io:print.ln("RED MEMBRANE-SCOPE-CONTROL consume-parse-error {{ e.message:s }}")
        | validation-error e |> std/io:print.ln("RED MEMBRANE-SCOPE-CONTROL consume-validation-error {{ e:s }}")
        | dispatch-error e |> std/io:print.ln("RED MEMBRANE-SCOPE-CONTROL consume-dispatch-error {{ e.message:s }}")
    | unhandled-branch _ |> std/io:print.ln("RED MEMBRANE-SCOPE-CONTROL produce-unhandled")
    | exhausted _ |> std/io:print.ln("RED MEMBRANE-SCOPE-CONTROL produce-exhausted")
    | parse-error e |> std/io:print.ln("RED MEMBRANE-SCOPE-CONTROL produce-parse-error {{ e.message:s }}")
    | validation-error e |> std/io:print.ln("RED MEMBRANE-SCOPE-CONTROL produce-validation-error {{ e:s }}")
    | dispatch-error e |> std/io:print.ln("RED MEMBRANE-SCOPE-CONTROL produce-dispatch-error {{ e.message:s }}")
| not-found |> std/io:print.ln("RED MEMBRANE-SCOPE-CONTROL scope-not-found")
