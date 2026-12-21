# Coarsen: what a split classifier actually gives

Research for [#18](https://github.com/NoahStoryM/pre-pie/issues/18). See
[ordinary executable terms](experiments/coarsen/split-classifier.pp) and
[checks](experiments/coarsen/check.rkt). No Kernel or public syntax change.

## Explicit input and derivation

Take c:A→I, supplied s:I→A, and r(i):Id(I,c(s i),i). Define R(x,y) as
Id(I,c x,c y), or give an explicit comparison both ways for a separately
specified R. Reflexivity, symmetry and transitivity use refl and J.
The cover sends i to (s i,r(i)); this is split surjectivity, not merely
existence. The representation is I, with class map c. Soundness and
effectivity (paths of classes imply R) are the same identities in this
representation. An internal isSet(I) certificate makes the kernel
relation proposition-valued. No such certificate is postulated for Word
or the example's function labels.

For small B and f:A→B, require respects: R(x,y)→Id(B,f x,f y).
Take g(i)=f(s i). Then g(c x)=f x **as a path** by applying respects
to r(c x) and the two representatives s(c x),x. If g and h agree on
all c x, their paths at c(s i) transport along r(i), giving pointwise
uniqueness. Conversely any pointwise factorization forces respects:
compose the inverse factor path at x, congruence of g on R(x,y),
and the factor path at y. These derivations neither identify functions
by Id nor identify classes by conversion. They do not establish
contractibility of a type of all chosen proofs of respectfulness:
arbitrary higher codomains can carry nontrivial proof coherences. A
dependent variant would require invariance under transport and use
transport along r(i) on the branch result; the implemented API is
nondependent.

## Concrete witness and abstraction

Use two selector labels L and R:Word→Word→Word. Data is a pair of labels,
and c selects the first. The pairs (L,L) and (L,R) have the same class;
(L,L) and (R,L) do not in the finite Set model Word={0,1}, since L and R
differ at inputs (0,1). The first projection respects the relation and
descends. The second distinguishes the first two representatives, so it
cannot factor in that model. The program's failed refl tests alone only
establish failure of judgmental equality, not an empty identity type.

The actual opaque package exports its abstract class type and class
map, soundness/effectivity, respect-gated descent, propositional β and
pointwise uniqueness. A class is not raw Data, raw Label or a known
Σ; cdr/car or an unproved descent is not a way out. The package does
not publish a cover or an internal merely-surjectivity theorem. The
representation has a checked section before sealing; exporting its
untruncated cover would give back a choice of representative. A lawful
observer can still reveal a class label, or even compute a deliberately
chosen invariant representative (s∘c). This is not recovery of the
original data. In this fixture, the separately visible section plus the
public observer and uniqueness law even derive a cover: compare
cls(section(observe(v))) with v on every generator by the observer β,
section law and soundness, then apply uniqueness. The independent review
checked this. It is not an unqualified raw coercion or a claim that
split surjectivity follows for every such sealed interface. The concrete
construction is a quotient of this kernel relation in Set, not a native
universal type former.

## Boundaries: section, image, quotient

A setoid is a carrier plus equivalence and respectful maps. Keeping
representatives private does not create identity paths for its
relation. An actual image of an arbitrary classifier uses
Σ(i:I).‖Σ(x:A).Id(I,c x,i)‖ in the usual intensional account. Raw Σ
remembers x and does not implement mere support. Merely surjective maps
suffice for pointwise uniqueness into hSets by eliminating the witness
into an identity proposition; they do not generally give a section
or eliminate arbitrary images into general types.

Two independent discriminants:
- In equivariant sets for C₂, the free two-point action has a quotient
  onto 1 for the total relation, but there is no equivariant section
  (no fixed point). Thus even a true quotient need not have split data.
- At the categorical level exactness is additional: in the category of
  injections of sets, take constant two-element A₀→A₁ and a relation
  which is diagonal at stage 0 and total at stage 1. For any sound q into
  another injection, both q₁ images agree; naturality and injectivity
  force the q₀ images to agree, contradicting effectivity at stage 0.
  This illustrates the distinction between a coequalizer and an effective
  quotient even in locally cartesian closed settings; no interpretation
  of the full Pre-Pie universe in this model is asserted.
  See [Garner–Lack on quasitoposes](https://arxiv.org/abs/1106.5331)
  and [Hofmann on intensional quotients](https://era.ed.ac.uk/items/7bd8019c-9f3d-4e18-9d5d-ddab830cae1a).

No uniform native effective quotient has been derived. This is not a
syntactic nondefinability proof for every possible encoding of Pre-Pie.
A future native **set** quotient would need a class former, paths
for related representatives, a set-level condition, respectful
elimination and a specified computation rule; test effectiveness
separately. No raw representative projection or new conversion by R.
Compare [HoTT Book §6.10](https://homotopytypetheory.org/book/).

## Combinations

Split classifiers compose: if d:I→K splits by t with law u, the section
of d∘c is s∘t and its law is congruence of d on r(t k), then u(k).
This gives a coarser kernel (first paths map to second paths). The
experiment checks composition of the covers.

For a proposition-valued P on A, refining before and after coarsening
agrees over classes when P descends, for example P(x)↔Q(c x) with Q
proposition-valued. In the split case take Q(i)=P(s i) if P is invariant
under R. Transport along r yields a section of the restricted classifier.
In Set, for any subset S, its restricted quotient always identifies
with the image of S in A/R. Treating that image predicate as the original
predicate on every representative requires saturation; {0} modulo parity
has image the even class but its inverse image contains every even integer.
No arbitrary small image or quotient is implemented here.
