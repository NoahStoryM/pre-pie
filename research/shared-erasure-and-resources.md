# Erasure, resources, and a replaceable shared semantics

Research for [#26](https://github.com/NoahStoryM/pre-pie/issues/26)
and [PreRacket #186](https://github.com/NoahStoryM/pre-racket/issues/186).
The [scalar replay](experiments/shared/README.md) intentionally does not
translate resource operations. [Frozen probes](experiments/shared/erasure-probes.rkt)
and these counterexamples define gates, not a general erasure theorem.

| Candidate deletion | What fails | Evidence |
| --- | --- | --- |
| Drop debox because it returns unit | The EBox owner is left unused; the edited source is rejected. | Actual frozen source/Path A: original returns 7. |
| Ignore a trapping RHS because its result is discarded | The first Trap becomes a successful result. | Deliberate evaluator-only checked-IR fixture: unreachable vs 7. Not a source-level Trap primitive or a validated closed source program. |
| Treat any checked Id as erasable | Forcing a sealed proof in J leaves a neutral retained result. | Checked Pre-Pie negative export, same literal carrier and a checked source certificate. |
| Delete or reorder strict computation | Deleting an unused self-call changes nontermination to 7 (finite Path A fuel witness). Reordering observable effects, or a write across Trap, changes the trace. | Frozen source/fuel probe and schematic effect example, respectively. |
| Delete a static layout fact | Changing element width changes allocation/release and addressing even if both examples return 42. | Frozen i32 versus Void capacity-three vectors: unoptimized WAT free-12 vs no free-12; still two logically consuming programs. |
| Treat a borrowed View as its owner | The release becomes available inside the borrow; identity/authority changes. | Frozen source rejects debox on a View. Moving or reviving a consumed owner would also break provenance, independently of slot count. |

## Boundary and proof obligations

Separate Repr(A,ABI,ρ) from the judgment that a *checked term in a
linked environment* has retained code with a specified effect/ownership
profile. Static Γ supports types and proofs; runtime Δ tracks actual
values, live owned identities and lexical borrow regions. A semantic
relation must relate represented inputs and outputs, not just bit
patterns when one side can consume, split, or reborrow. A proof term can
disappear while checked metadata (bounds, widths, offsets, ABI, or
permissions) remains. If it is actually evaluated by a strict source
semantics, dropping it additionally needs totality, silence,
nontrapping and preservation of ownership; or a stage rule under which
it was never evaluated.

A compositional claim must be stable under linking and runtime
contexts, with a relation on intermediate states and a frame condition
for unused resources. Specify returned values, agreed ordered effects,
first Trap, divergence if permitted, and surviving authorities. A proof
of equal values on successful termination does not prove the operational
contract. QTT's 0/1/ω may help track relevance and linear uses; it does
not supply ABI, termination, trap analysis or a frame theorem.

Opaque imports may export a checked mathematical contract *and* a
separately validated executable artifact, with stable declaration and
artifact identity, representation, phase availability and effect/interface
obligations. Linkage must prove the two are paired rather than relying
on the name. This is a future contract, not an implemented linker.
Proof-only imports remain unavailable to runtime unless independently
certified.

## Architecture

Racket handles hygiene, module organization and notation; the checker
still validates its output. Reusable mathematical terms and proof
combinators belong in ordinary libraries. Inference, checked imports,
known static specialization and eligibility belong to the elaborator or
separate validator. Kernel responsibilities are trustworthy formation,
normalization/typechecking and core resource/state judgments as
appropriate to each language, not host expansion or machine effects.

Share a small total pure fragment or a typed retained IR with separately
checked source and target interpretations. The experiment does not
require a shared implementation or imply that all of Pre-Pie runs as
PreRacket. PreRacket can extend the shared fragment with runtime
recursion, machine operations and resources, but such operations must
not enter static definitional equality. Compare a direct certified
compiler with shared IR only after another fragment tests both
abstraction boundaries.

The frozen release does not implement for-logic. A future explicit
compile-time import could expose checked signatures, normalized pure
static equations and opaque laws under pinned declaration identity.
A separately certified runtime export refers to the same mathematical
contract through that identity. An import must not turn an opaque
proof into executable code, execute arbitrary runtime recursion in
conversion, or treat a bare host verdict as kernel evidence. Separate
phase checks can preserve the unified user experience without collapsing
the trusted implementations.
