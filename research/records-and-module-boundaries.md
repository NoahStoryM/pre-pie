# Dependent records are telescopes; modules also control visibility

Research for Pre-Pie #38, following #14, #34, #36 and #37 and
[PreRacket #186](https://github.com/NoahStoryM/pre-racket/issues/186).
The production kernels are unchanged.

## The shared mathematical part

An ordered transparent record is a telescope:
`R = Sigma (x:A). Sigma (y:B(x)). C(x,y)`. Construction takes the fields
in order and nests packs. A projection has substitution in its result:
`r.y : B(r.x)`; `r.z : C(r.x,r.y)`. The names and their source locations
are surface metadata, not new equality rules. An empty record may use the
previously derived unit; a surface implementation must choose and consistently
use its tail convention. Use nested split for patterns, with one evaluation
of the scrutinee and a dependent motive when necessary. Packing and then
projecting computes by beta. Splitting and repacking can give a propositional
eta proof by split/refl; this is not judgmental eta for a neutral record.

Field declarations scope over later fields, not earlier fields or themselves.
Use binding identities rather than mere spellings, or restrict the prototype
so that substitution cannot capture. Reject duplicate names, mistakes in
field order/references and falsely asserted law proofs. Do not infer record
equality by forgetting fields: when first fields are propositionally equal
via p, later fields are compared only after explicit transport along p.
For example a new length index does not make the old vector inhabit the new
fiber merely because its machine layout happens to match. Pointwise equality
of operations and equality of proof fields are separate; no funext or proof
irrelevance is needed to assemble or project a telescope.

## Where modules add semantics

One signature can be described by a telescope `T:U; make: ... T; use:T→...;
law:...`. A provider may be type checked by packing the private witness,
operations and proofs. A client can likewise be checked independently as a
term parameterized over exactly the public telescope. Keep transparent and
manifest equations when the signature grants them; otherwise only the
abstract type and publicly certified laws are in scope.

A transparent Sigma value is not an ML-style opaque module: one can project
its witness and reduction can reveal its body. At the mathematical level
first-class packages can be eliminated with a motive that prevents their
abstract type from escaping independently of the package. At the module
level a stable opaque export also needs identity and a visibility policy,
and linking needs to know what imports a client was checked against.
An opaque value, a generative seal, a transparent alias and an equal
representation are four distinct notions. Renaming and reexport preserve
the original declaration identity; distinct seals need not be convertible
even on identical shapes. Never claim the failure of conversion proves an
internal negated Id. A parameterized module with deterministic path identity
and one producing fresh seals per instantiation require different policies;
neither policy falls out of beta reduction of an ordinary function.

Do not put a telescope ranging over `T:U` back into U. Existing large
judgments are adequate for a fixed package or client theorem within their
scope; there is no evidence here for prematurely introducing universe
polymorphism. This matters for reusable libraries parameterized by all
small categories, not for a single finite telescope of small dependent fields.

## Ownership of language layers

| Layer | Responsibility |
| --- | --- |
| Kernel | Existing formation, dependent elimination, conversion and checking of explicit terms. |
| Elaborator | Resolve dependencies and names, infer motives/implicit fields where unambiguous, and submit explicit obligations to the Kernel. |
| Hygienic macros | Expand record declarations, constructor notation, accessors and patterns; preserve lexical provenance and source locations. |
| Module adapter | Public export namespace, signature satisfaction, identity, allocation policy for new seals, export permissions, version and dependency checks. |
| Base library | Common mathematical constructs; derive Hom composition and ctp diagonal application. |

[Racket phases](https://docs.racket-lang.org/guide/phases.html) and
[syntax objects](https://docs.racket-lang.org/reference/syntax-model.html)
can supply scoped binding, module paths, phase separation and expansion
tooling. They cannot validate a mathematical law, equate abstract types
judgmentally, or guarantee target ABI. Racket phases, logical/executable
relevance, and universe sizes are independent axes. An experimental
`#lang pre-pie` front end can start with checked declarations and record
sugar. A future `for-logic` should import checked signatures, versioned
identities and allowed transparent equations only; phase-1 code is not
authority to grant either equalities or runtime ABI/ownership. Module
linking should consume artifacts from an independently checked/pinned
pipeline, not a claim that representation alone proves semantic equivalence.

## ctp and next steps

Keep Category's objects distinct from indexed arrows; store data,
operations and law proofs together, not duplicate telescopes at each use.
Hom remains derived from composition and natural transformations store
components plus naturality, deriving the diagonal call. The #37 model is
sufficient for a first library pilot and an isolated surface experiment,
not a completed all-small Setoid ecosystem, generic elaborator, or
production language. Compare author-facing declarations against the raw
telescope while keeping mathematical proof checking identical. Do not
measure erased source repetition by counting internal macro-generated
bindings as new mathematical definitions. Before formalizing arbitrary
module and ABI behavior, test published signatures, independently validated
phase boundaries and stable identity through changed providers. Defer
linear translation until ownership, lifetimes, failure and teardown are in
the representation contract; this round's pure fragment does not prove them.

Related designs: [Agda dependent records](https://agda.readthedocs.io/en/v2.8.0/language/record-types.html),
[OCaml modules](https://ocaml.org/manual/5.3/moduleexamples.html), and
[The F-ing Module System](https://people.mpi-sws.org/~rossberg/f-ing/).

## Sealed-interface witness

The fixed schema `T; make; pick; law` is read as inert public data. The
provider implementation supplies a checked Sigma package twice, with the
same concrete pair behind two separate abstract identities. Only the
public telescope is used in each client check; applications through an alias
and facade type check. Projecting the hidden representation, naming a
private value, or applying the other seal's pick is rejected by the stock
checker. The restricted loader rejects changed schemas and links only
exact revisions, accepted proof-bearing source and the generated target
payload. Treating version changes as distinct seals is this prototype's
policy, not a proposed universal compatibility rule.

A scalar specialization of pick(make(x,y)), compiled from one provider and
certified with the public law, is then called through a real stock
PreRacket relative import. Path A and WABT (optimization off and on)
observe -27. The ABI-only replacement returns 19 with identical signature
but the research link gate rejects its bytes. The client theorem and target
specialization share the public law, but the entry is an explicit fixture,
not the executable result of a general opaque-client compiler.

## Record bridge evidence

The ctp bridge presents Setoid, Category, Functor and natural transformation
as named dependent records. Hom and the diagonal remain ordinary derived
operations and call the existing #37 definitions. The packed End category
reuses all its old laws; the examples compare a nontrivial Hom action and
the diagonal with the stock implementation. Replacing positional
`cdr(cdr(...))` with named access helps when reading an example, although
explicit endpoints and repeated projection terms remain in the adapter.
This prototype checks template name scope at declaration and rejects
unused parameters. It type checks employed telescope instances, not all
unused templates; it reserves new form names, alpha-renames supported
binders, and checks all emitted core. It is not a scope-set-preserving Racket
surface. Normalization on the integrated example requires an explicit
higher test budget. A next pilot should use genuine scoped syntax,
measure normalization on neutral parameters, and test named patterns and
selective transparent exports before settling a public surface.
