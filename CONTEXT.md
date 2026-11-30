# Aburo

Aburo is a pure-Koru language implementation project building a tracer-bullet-driven parser, evaluator, runtime, and resource-bridge nucleus. Its glossary exists to keep architecture discussions aligned around ownership boundaries rather than implementation convenience.

## Language

**Seam**:
An ownership boundary in the architecture. A seam defines what one component knows, what it must never know, what data crosses it, and which failures belong on each side.
_Avoid_: layer, phase, stage when ownership is meant

**Vertical**:
A thin executable tracer bullet that crosses every relevant seam for one ruled behavior. A vertical exists to prove that the seams are roughly aligned before components grow into the wrong shape.
_Avoid_: milestone, slice, vertical layer

**Parse evidence**:
Source-global machine-readable facts produced by parsing, such as spans, ownership indices, ordering, verdicts, and refusal classes. Parse evidence is not automatically execution input.
_Avoid_: AST, parse tree, evaluator record when used loosely

**Execution input**:
The representation the evaluator actually consumes to dispatch invocations, resolve bindings, and produce outcomes. Its exact shape is unresolved and must not be assumed to be the same as parse evidence.
_Avoid_: parse output, AST, IR until ruled

**Ambient vocabulary**:
The resource verbs and capabilities available to an Aburo program because the composed bridge exposes them. They are operative by presence in the bridge environment, never by source import or module qualification inside Aburo.
_Avoid_: imports, modules, imported capabilities

**Binding**:
A language-visible name in one runtime's binding environment. A binding is ergonomic access to a value or result; it is not ownership and not the same thing as a bridge reference.
_Avoid_: variable, pointer, handle when language naming is meant

**Bridge reference**:
An opaque bridge-owned identity or custody handle for a result or resource. A bridge reference may be serializable or transferable across runtimes under explicit bridge rules; it is not a language-visible binding name by itself.
_Avoid_: canonical name, binding, pointer

**Plain value**:
Immutable serializable data that can cross a runtime boundary by value rather than by custody reference. Plain values may be internally shared for efficiency but carry no resource authority.
_Avoid_: resource, handle, bridge object when copied data is meant

**Resource activation**:
A live bridge-hosted custodied entity behind an opaque bridge reference. It carries contract state, obligations, provenance, and lifecycle metadata until discharged or expired under explicit bridge policy.
_Avoid_: object, pointer, variable, silo when the hosted entity itself is meant

**Argument protocol**:
The small typed grammar allowed inside invocation arguments. It is for named fields, literals, binding references, and field access; it is not a general expression language and never contains nested invocation.
_Avoid_: expression language, argument AST when used loosely

**Bridge attachment**:
One runtime's governed connection to a resource bridge. Authority is enforced against the attachment and its session/custody context, not merely against source text.
_Avoid_: runtime, connection, session when the security/dispatch relation is meant

**Grammar profile**:
The active language and vocabulary surface exposed to one bridge attachment. It shapes what can be expressed conveniently but does not by itself grant dispatch authority.
_Avoid_: security boundary, import set, module surface

## Example dialogue

Dev: “Should the evaluator consume the parse record directly?”
Domain expert: “Not by assumption. The parse record is parse evidence; execution input is a separate seam until we prove they coincide.”
Dev: “Then how do we keep the design honest?”
Domain expert: “Pick one vertical, such as `produce(): p |> consume(value: p)`, and trace it through every seam without letting one component steal another component's responsibility.”
