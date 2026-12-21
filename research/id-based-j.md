# Intensional Id and based J

Candidate for [#7](https://github.com/NoahStoryM/pre-pie/issues/7). Design
only. This is a classical paper proof extending the
[Σ proof](sigma-metatheory.md). A fresh blind reviewer independently
reconstructed the normalization argument and checked the reduction and typing
rules. No equality reflection, η, proof irrelevance, UIP/K, or funext is added.

## Rules

If Γ forms A at size s and a,b:A, then Id(A,a,b) forms at s; it types at U
only if small. Thus Id(U,Word,Word) is large and legal, while Id(U,U,U) is
not legal. Nullary refl checks at Id(A,a,b) if a≡b. There is no bare
synthesis rule for refl. Declaratively one may introduce refl at
Id(A,a,a) and then convert.

For J(q; y,p.C; k), take q:Id(A,a,b). Fresh y:A and p:Id(A,a,y) scope
**only** over C, in that order. Form C there at either size, including C=U.
In Γ check k:C[a/y,refl/p]. The result has type C[b/y,q/p]. Both
instantiations are capture-avoiding telescope substitutions; binder names
do not scope over q, k, or the inserted terms. Source J synthesizes from
a synthesizing scrutinee; if needed ascribe q. Declarative J keeps the same
premises without source modes.

The sole new root step is J(refl; y,p.C; k) → k. It matches the actual
nullary constructor, not names, carrier or endpoint syntax. Every component
of Id and J reduces compatibly, including C under both binders. Endpoint
equality alone does not trigger J; a sealed proof can make a **closed**
well-typed J stuck.

## Raw confluence and declarative preservation

Add compatible Id/J cases to parallel contraction. For original q≠refl use
component development even if a new root redex appears. For original
q=refl, the component path still contracts J and the root path reaches
the developed k by its parallel triangle. Both paths erase the motive only
when the J root contracts. The parallel substitution lemma extends under
two motive binders. This establishes the complete-development triangle
with β/split, independent of typing and SN. Id has a rigid head;
a common reduct gives injectivity of its carrier and endpoints.

Weakening and substitution recurse through the two-binder motive and
compose instantiated motives with ambient substitution. Refl is preserved
by substitution congruence. Root preservation follows by inversion on
the actual refl, Id injectivity and context conversion, yielding a≡b
and hence C[a/y,refl/p]≡C[b/y,refl/p]. The scrutinee and motive congruence
cases use conversion of changed instances and the branch case uses the
induction hypothesis. Id formation is preserved componentwise, converting
endpoint typings when the carrier reduces. The ordered δ expansion from
the Σ proof still strictly simulates non-δ contractions, including J, and
the same occurrence weights exclude infinite δ-only tails. Opaque
declarations never expand.

For a fixed old signature, conversion of two old terms is unchanged:
raw confluence gives a common forward reduct, and old β/split/δ forward
steps do not introduce Id syntax. This is not a general claim about all
declarative typing derivations with new intermediate types.

## Full contextual strong normalization

In the δ-free proof, add an Id key to either raw-class candidate table
when the carrier key is available at that level. Interpret it by

    I(a,b) = { q ∈ SN | q→*refl implies [a]=[b] }.

The zero-step path counts. Id rigidity separates new keys from seeds and
other constructors. Injectivity makes the carrier and index classes
independent of presentation. The staged countable closure still works.
The raw table need not test index normalization; the typing premises for
a formed Id separately establish it. Refl and Id are not CR3 neutrals.
All J nodes, including redexes, are; a neutral can reach refl only through
a direct reduct. Thus I is a candidate by reachability and neutral
saturation. A neutral proof in I does not make its endpoints convertible.
The small-table interpretation of U continues to saturate the extended
normal-neutral seeds.

In the fundamental induction, Id formation uses the carrier and endpoint
hypotheses and refl uses endpoint conversion. For J after a realizing
substitution, form the fixed result candidate Q at C[b/y,q/p]. The
motive is SN as an open term by extending with two sequential fresh
variable realizers; k is SN by its branch hypothesis. If q→*refl, I
implies a≡b, and q≡refl. The instantiated motive keys are then equal and
k∈Q. Keep this conditional branch property while inducting on
h(q)+h(C)+h(k) and applying CR3. Reducing q narrows reachability and
preserves Q. Reducing C preserves its key by substitution. Reducing k
preserves the conditional property by CR2. The rule at the root is
covered by the zero-step case of the condition. This is full reduction,
not weak-head reduction and not motive erasure. Identity realizations and
the ordered δ argument then give SN for formed types and declaratively
typed terms in well-formed open contexts and checked finite signatures.

Confluence plus SN decides unbounded conversion by comparing α-normal
forms. Ideal mode-directed elaboration checks by typed head exposure and
preserves declarative typing, not the source's synthesis mode. Fixed fuel
can be inconclusive; neither implementation refinement nor mechanization
nor arbitrary annotation inference is included in this proof. No claim of
propositional independence of omitted axioms is made.

## Derived terms and gates

For p:Id(A,a,b), q:Id(A,b,c), P an appropriate family, u:P(a), and f:A→B:

- transport(P,p,u) = J(p; y,r.P(y); u) : P(b).
- sym(p) = J(p; y,r.Id(A,y,a); refl).
- trans(p,q) = J(q; y,r.Id(A,a,y); p).
- cong(f,p) = J(p; y,r.Id(B,f(a),f(y)); refl).
  For dependent f use motive Id(B(y),transport(B,r,f(a)),f(y)).
  Its branch checks by the computation of transport on refl.

Use ascriptions where synthesis needs them. Test both canonical and
opaque scrutinees; proof-dependent motive Id(Id(A,a,y),p,p); large carrier
and motive C=U without U:U; genuinely endpoint-dependent transport from
Word to a neutral X:U; fresh and shadowed binders; reductions in motives
and branches even when root contraction would erase them; wrong endpoints,
branch and universe; and frozen Σ examples. In an open context p:Id(A,a,b),
do not convert a to b. With opaque o:Id(U,Word,Word), J(o;y,p.U;Word)
must stay stuck even though its endpoints are definitionally equal.

**Recommendation:** ready for an independently reviewed, isolated Id
implementation only after maintainer approval. Do not add Refine,
quotients, proof erasure, additional conversion principles, or universe
changes with it.
