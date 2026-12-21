# Executable export is a judgment, not a predicate on U

Design research for [#24](https://github.com/NoahStoryM/pre-pie/issues/24).
Keep separate a representation fact Repr_abi(A,ρ) (similar in role to Reg)
and a judgment on checked terms under a target and linked environment:

    Σ; Γ_static; Δ_runtime ⊢ e : A ⇓exec c : ρ ! ε

Here c is the retained implementation, ρ the representation/ABI,
ε the promised operational behavior, Σ the validated imports, and Δ
tracks runtime values and ownership. An interface could expose the
certificate as a qualification; it is not Refine[A:U](Executable? A).
The [fixture](experiments/executable/README.md) has both a known executable
algorithm and a sealed-proof neutral at Label. Whether the neutral has a
separately certified lowering is another question. Refusing a term is
not a theorem that its mathematical function cannot be computed.
A transparent untruncated Σ witness may actually carry an algorithm;
mere or unique existence alone does not grant code or an available link.

## Conservative acceptance and erasure contract

First check the source normally. At an explicit export, traverse a finite
syntax-directed whitelist over elaborated terms and an approved calling
convention; resolve concrete or certified layouts and retained operations;
close the retained dependency graph over validated imports. Reject
unsupported operations, unresolved representations or relevant opaque
dependencies without a certificate. An opaque module may still provide
an executable artifact, checked ABI, ownership/effect contract and a
theorem relating it to its abstract specification. Use linkage validation,
not a promise read from opacity.

Use separate static and runtime contexts so discarded terms cannot guide
retained branch selection, addresses, layouts, dispatch, drop/borrow
actions or observable effects. A resolved compile-time index can
specialize layout; a runtime-dependent layout may require passing or
reconstructing the relevant index with proof. A proof-dependent cast
must be separately shown representation- and behavior-preserving, or
use an explicit certified runtime adapter. Arbitrary recursion may be
allowed at executable runtime; claiming totality then requires a
different restricted fragment or an explicit checked certificate.
Executability is not strong normalization or closed canonicity, and a
complete termination search is not the target checker.

For erasure state the observation contract before proving simulation:
same retained inputs and related ownership state should yield related
ABI results and runtime-resource transitions, effect order, failure/Trap
tags, and termination or divergence as applicable. Private steps/
representation may differ under an explicit relation. If runtime source
evaluation would execute a discarded strict argument, one must establish
it is silent, nontrapping and terminating or carry out the relevant
actions. Static annotations that the source never evaluates are a
different case. Returning a proposition or unit does not make a
write, Trap, or linear cleanup erasable. A singleton's first projection
may even be a required data output. The finite fixture checks particular
refinement erasure, not this general simulation.

## Three levels and the next gate

Racket expands and links interfaces; its output is checked. Pre-Pie
checks static types, pure definitions and proofs without evaluating a
machine effect or general runtime recursion for conversion. PreRacket
extends a **shared computational fragment**, not all of Pre-Pie, with
machine operations, resource semantics, failure and potential divergence.
A shared definition can serve both levels when retained representations
and pure/machine evaluation agree on the promised domain (including
overflow and layout). Use explicit certified exports before attempting
uniform extraction or an automatic bridge; a runtime value can also
index a static theorem symbolically without running it during conversion.

QTT-like uses 0/1/unrestricted could help check retained relevance and
linearity, but not totality, representation, effects, or trust in
a linked implementation. See [Lean's axioms and computation](https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/),
[Agda runtime irrelevance](https://agda.readthedocs.io/en/stable/language/runtime-irrelevance.html),
[Rocq extraction](https://rocq-prover.org/doc/master/refman/addendum/extraction.html),
[Idris 2 multiplicities](https://idris2.readthedocs.io/en/stable/tutorial/multiplicities.html),
and [F* Ghost](https://fstar-lang.org/tutorial/book/part4/part4_ghost.html).
These are precedents, not imported semantic guarantees.

Next: write a tiny, explicit representation relation and evaluator
correspondence for the retained classifier (including rejection outside
its represented domain), then add one observable failing or linear case
as a negative erasure test. Keep unique existence and opaque neutral
terms outside the initial executable profile. Native truncation is
not needed to validate this boundary and is not recommended as a
production addition on the strength of this trial.
