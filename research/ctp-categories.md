# ctp as an acceptance test for Pre-Pie

Research for [#34](https://github.com/NoahStoryM/pre-pie/issues/34) and
[PreRacket #186](https://github.com/NoahStoryM/pre-racket/issues/186).
The reference is [ctp 0493b4f](https://github.com/NoahStoryM/ctp/tree/0493b4f800b0940c132ea5053b7da377d1a78ae1).
This records candidate abstractions, not new Kernel rules.

## Objects, hom setoids and laws

Start with separate Ob and Arr(A,B), not objects encoded as identity arrows.
A packaged arrow with unknown endpoints is a dependent pair of its indices and
payload; known endpoints are carried by its type. For each pair of objects
choose an equivalence relation on Arr and supply reflexivity, symmetry and
transitivity. Supply identities, typed composition, its compatibility with
both arrow arguments, and both unit and associativity witnesses. Judging
f : Arr(A,B) already settles static membership and endpoints; dynamically
recognizing untyped data or deciding equality requires separate procedures and
soundness/completeness. A relation returning a type of witnesses is not a
Boolean decision procedure, and its witnesses need not themselves be proof
irrelevant. Id and definitional equality are not interchangeable with the
chosen relation.

ctp's check-cat and check-ntf test supplied inputs; its subcategory wrapper
replaces the predicate and its quotient wrapper replaces the Boolean equality.
In the checked library, a subcategory also certifies identities, composition
and, if using setoid arrows, compatibility with the inherited relation.
Congruence on parallel arrows with the same objects merely replaces the
setoid equality. A genuine quotient requires an effective quotient/factorization
property. Quotienting objects adds endpoint alignment and independence of
reindexing; equality of objects in a chosen setoid is not Id transport. Do not
infer any of those laws from a wrapper passing a type check.

## Functors and derived Hom

A functor has object and arrow actions, arrow-congruence and laws for identity
and composition. A type constructor alone is only a candidate object action.
Given i:A'→A and j:B→B', Hom maps f to j∘f∘i. Composition works because
j'∘(j∘f∘i)∘i' ≈ (j'∘j)∘f∘(i∘i'); the reversed order in the i factor is
essential. Congruence is inherited from compose, and identities from the unit
laws. The target is setoids and extensional functions, compared **pointwise**
by their output relation, not via function Id or equality of proof fields.
Use Set only when arrows are appropriately set-valued.

A record that ranges over A:U is large in the current calculus. It is not
therefore unformable: the calculus admits certain large dependent pairs
and functions. With fixed small carriers and fixed relation families,
hom carriers, their proof types and maps between them can be small.
Bundling a varying type-valued relation is a large operation even with the
carrier fixed. A category of all small setoids cannot be used as the Ob:U
field of the same small interface. Start with fixed boundaries, explicit
large packaging or the indexed Hom family and laws. A generic hierarchy of
small/large categories quantified uniformly over universes, not the first
Hom proof, gives a real motivation to investigate universe levels/polymorphism.

## Components and diagonals

For F,G:C→D, store a component η_A:F(A)→G(A) and require
G(f)∘η_A ≈ η_B∘F(f). Offer the ctp-style arrow application as a **derived
operation** d(f)=G(f)∘η_A. Alternatively a primary diagonal must satisfy
d(f)≈G(f)∘d(id_A) and d(f)≈d(id_B)∘F(f); then η_A=d(id_A).
The former construction followed by the latter agrees by F/G identity
preservation and the unit law; the other round trip uses the first
factorization. Congruence of d follows by factoring and using congruence
of G and composition. The round trips are pointwise equivalence, not Id of
function or record terms. The identity transformation has d(f)≈F(f).
Storing both actions adds coherence data without adding power.

A counterexample to just supplying a typed d: in a one-object category with
arrows 1,a and a²=a≠1, F=G=id and d constantly 1 yields natural identity
components but the reconstructed d sends a to a. A counterexample to accepting
arbitrary components: on a walking arrow with F constantly Unit and G
constantly Bool, choosing opposite truth values at the two objects violates
naturality.

Vertical composition uses β_B∘dα(f), equivalently dβ(f)∘α_A; composing the
two diagonals directly is not generally typed. Horizontal composition may
use dβ(dα(f)); its component compares β_{GA}∘H(α_A) with
K(α_A)∘β_{FA} via naturality. Interchange follows by moving a component
through the other transformation using naturality and reassociating.
These are mathematical derivations, not claims that every law is included
as a checked term in the small probe.

## Next milestones

Form fixed-boundary functor hom categories with pointwise equivalence.
Then assess global category-of-categories size, well-typed horizontal
boundaries and interchange before choosing an encoding of strict 2-categories.
Propositional rather than judgmental law witnesses alone do not force
bicategorical semantics; weakening the laws to specified coherent
isomorphisms is a different decision. Enrichment needs a specified monoidal
base, unit, tensor, hom objects and coherent composition; reuse the diagram
ideas without assuming today's Setoid API solves general enrichment.

Ordinary definitions should derive Hom actions, diagonal application and
usual composites. Hygienic macros and modules can later provide record
telescopes, named bundled fields, imports and reexports. An elaborator
can infer omitted endpoints and insert checked projections and transport;
it cannot make equality decidable or manufacture missing laws. No new
universe, funext or proof-irrelevance axiom is needed for the fixed,
pointwise first milestone. Intensional equality of arbitrary functions
would be a stronger requirement; use pointwise equivalence instead.

## What this round checks

The isolated `experiments/ctp/category.pp` checks 43 declarations with the
frozen Π/Σ/Id checker. Concrete data include the one-object category of
endomorphisms, with pair-valued endomorphisms whose compositions differ
in opposite orders, identity and constant functors, and a nonidentity
diagonal from a natural transformation of the constant functor. Generic
Hom and component/diagonal lemmas are checked **under the supplied** category
and functor laws. They do not assume those laws for any purported instance.
The regression checks cover incorrect reflexive naturality and putting a
large bundle in U. The concrete noncommutation witness is a statement about
the two reductions; a set model with two words independently separates them.
No library implementation of all-small Setoid, full functor categories,
higher categories, quotient carriers, or general theorem extraction is
claimed here.
