# A checked Racket-hosted Pre-Pie surface pilot

Research for [#40](https://github.com/NoahStoryM/pre-pie/issues/40) under
[PreRacket #186](https://github.com/NoahStoryM/pre-racket/issues/186);
keep the [#39 baseline](https://github.com/NoahStoryM/pre-pie/tree/research/records-interfaces-baseline).
All new code is research-only. This is not a language release.

## Layering and authority

| Task | Recommended owner |
| --- | --- |
| Syntax objects, module paths and relative imports, host phases, rename/reexport | Racket |
| DSL binder grammar and scope-aware references | surface expansion over syntax objects |
| Infer uniquely determined information and synthesize explicit annotations and motives | elaborator, followed by trusted checking |
| Type formation, conversion, check/synth and correctness of proofs | existing Pre-Pie kernel and checker |
| Logical definition provenance, visibility and manifest vs opaque type policy | Pre-Pie module interface layer |
| Setoid, Category, Hom action, naturality, convenience for records and exports | ordinary library and surface macros |

The [Racket syntax model](https://docs.racket-lang.org/reference/syntax-model.html)
supplies scope sets and phase-aware identity. Reuse these to resolve host
references, and only then translate to identities suitable for core
checking. `free-identifier=?` correlates names with original bindings;
it does not prove Id or grant definitional equality. A phase-1 transformer
can build syntax; it must not mark a proof as already trusted. An opaque
checked definition remains neutral under client conversion. A merely
unexported name is not automatically opaque if an exported transparent
body intentionally reveals its value. Make the distinction legible at the
export boundary.

Use [syntax-parse](https://docs.racket-lang.org/syntax/Parsing_Syntax.html)
for clauses and diagnostic locations. [syntax-spec](https://docs.racket-lang.org/syntax-spec-v3/Specifying_languages.html)
is worth testing for declarative DSL binders and binding spaces once the
language grammar expands. It can reduce custom binding traversal, not
validate dependent types or theorem manifests. No extra dependency is
necessary for this pilot. Racket macro/phase policies are distinct from
Pre-Pie transparency, erasure, universe levels or PreRacket run time.

## ctp as a pilot, not yet a standard library

Keep objects and endpoint-indexed arrows separate, choose pointwise setoid
equality for mathematical records of arrows, and check every lawful
instance. Compose opposites in the reversed order; compose products
componentwise. Hom is a derived action by pre- and postcomposition.
For a natural transformation store components and a proof of naturality.
Implement diagonal application as the ordinary function
`d f = G(f) ∘ component(A)`. Evaluating `d(id A)` agrees with the
component by identity preservation and the unit law, not a new kernel
reduction. A callable-record surface could expand to this application, but
in the experiment prefer a named ordinary function or an explicitly bound
`alpha` wrapper. If both source and target category have laws only up to
their hom equivalence, a rewrite justified by those laws does not add a
new judgmental equality.

Naturality proves agreement of two typed paths, not equal cost. Composition
may reduce through different transparent code paths or call different
runtime implementations of F(f) and G(f), particularly in examples like
conjugation; opaque definitions can prevent conversions in either
direction. Compare measured reductions, not counts of visual composition
signs. Do not automatically optimize from propositional or pointwise
naturality into judgmental reduction, or infer an execution export
contract from it.

## Decision gates

Proceed with an isolated front end and ctp library pilot; do not yet
publish a formal surface API. Before promotion, decide what must be
well-scoped and checked before importing a module, transparent/opaque
default and equation visibility, stable identities across versions versus
generative instances, and exactly which endpoints the elaborator may infer.
Test namespace separation and forged/malformed proofs and preserve source
locations through expansion. Keep eventual cross-language `for-logic`
imports and runtime artifact provenance separate. Nothing here authorizes
linear-resource translation, an extra universe, proof irrelevance, record
eta or a new normalization semantics.

The checked ctp workshop example is deliberately one-object and
noncommutative. Two category records share the exact same carrier of
arrows but choose different composition, which is a counterexample to
inferring the category from an arrow's type alone. In this setting a
lexically bound ordinary `alpha` is sufficient for `(alpha f)` and
`(alpha idE)`. Full dependent source/target endpoint inference and
generic callable records are not required to achieve that notation.
The product fixture proves componentwise associativity, not every
generic product-category law; the Hom fixture checks the action rather
than repackaging an all-small Setoid category.

## What actually runs

The isolated collection has native Racket `#lang pre-pie` reading,
`require`/`provide`, rename/reexport and `define-syntax-rule`. Its
`imports` form makes checked mathematical dependencies explicit by origin.
The adapter rechecks the dependency DAG at module instantiation; compiling
syntax alone does not certify a module. Exported checked definitions can
depend on private support declarations, and transparent support may still
compute by design. Opaqueness is requested by `define-opaque`, not by
deleting a name from provide. A genuine static signature language,
generative parameterized modules, and separate persistent checking are
not implemented by this adapter; the prior #39 signature prototype
remains a distinct and complementary experiment.

The [examples](experiments/pre-pie-surface/examples) are kept apart from
the negative-test harness. Fail-closed tests include a forged macro proof,
a quoted proof, inaccessible private spelling, same-representation opaque
type mismatch, record constructor and formation errors, wrong Hom order,
and a host binding used as though it were a checked import. Type errors
preserve source locations. The pilot is suitable for iteration, not a
promotion of its present syntax, instantiation model or error wording
as public policy.
