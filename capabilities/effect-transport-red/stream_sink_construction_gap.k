// ST03 sink-construction gap probe. This is intentionally minimal: the only
// pure-.k compound spelling is a record literal, and integer zero is offered
// for both fields solely so the compiler names the real required field types.
// It is not a proposed callback syntax. The streaming surface requires a
// DeliveryAdmissionSink whose ctx is *anyopaque and whose admit is a native
// function pointer; pure .k has no measured spelling that mints either half.
import std/runtime
import std/io

tor sink-construction-probe { scope: string } -> i64
sink-construction-probe = std/runtime:get-scope(name: scope)
| scope s |> std/runtime:invoke-ordinal-stream(dispatcher: s.streaming_ordinal_dispatcher, sink: { ctx: 0, admit: 0 }, capability: 0, argcount: 0, fieldrows: [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }, kinds: [8]i64{ 1, 1, 1, 1, 1, 1, 1, 1 }, plainints: [8]i64{ 0, 0, 0, 0, 0, 0, 0, 0 }): r
    |> if(r.outcome == 0)
        | then -> 1
        | else -> 0
| not-found -> 0

sink-construction-probe(scope: "streaming-gap-probe"): _
