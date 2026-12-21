# Refine and Coarsen: carrier, equality, and authority

Research note for [#10](https://github.com/NoahStoryM/pre-pie/issues/10). No new
rules or implementation. The ctp [subset](https://github.com/NoahStoryM/ctp/blob/master/scribblings/code/category/sub.rkt)
and [quotient](https://github.com/NoahStoryM/ctp/blob/master/scribblings/code/category/%25.rkt)
combinators replace just the membership and equality fields of a category interface.
They do not prove identity/composition closure or homwise equivalence and composition congruence.

## Common mathematical interface

Start with a setoid (A, ≈). Refine uses an ≈-invariant proposition P, restricts
A to its satisfying members, and inherits ≈. Coarsen keeps A as the carrier of
representatives and installs a coarser equivalence R containing ≈. Retained
operations must preserve membership or respect R, respectively. These are
complementary operations, not inverse constructions or an unrestricted categorical duality.

For a classifier f:A→I, its fibres over i are {a | f(a)=i}; tagging by f and
projecting off the tag give mutually inverse maps between A and the dependent
sum of its fibres. This construction and fibrewise maps witness Set/I ≃ Set^I
for I discrete. For g:I→J, dependent sum and product along g are left and right
adjoints to reindexing, given by fibrewise disjoint union and product. The
kernel pair A×_I A classifies equality of labels. The map [a]↦f(a) is bijective
onto the image (not necessarily all I): parity into {0,1,2} has two classes.
In intensional type theory a corresponding image uses mere existence,
Σ i. ‖Σ a. Id(f(a),i)‖, rather than an unsquashed witness.

A refinement descends through the quotient exactly when P is R-invariant;
then restricting before or after quotienting canonically agrees. The test x=0
does not descend modulo parity; “some representative equals zero” is a
different predicate, true of the whole even class. Equalizers restrict by
equality; coequalizers quotient by the equivalence closure of the generating
identifications. In Set, small limits are compatible tuples in products and
colimits are quotients of tagged coproducts (including the empty diagram).
The pushout of inclusions of subsets over their intersection is their union;
coproduct instead remembers the tags. None of this grants Pre-Pie closure
under the corresponding universe, family, or truncation constructions.

## Language decision gates

* **Evidence-pair, not automatic subtyping.** Σ x:A.P(x) packages a value and
  witness. Two witnesses need not agree. Propositional truncation or a
  proof-irrelevant family may identify proofs propositionally; neither implies
  judgmental equality, implicit coercion or erasure. Each is a separate design.
* **Setoid/image first.** Library setoids use explicit respectful morphisms.
  A classifier with a proof of exactness permits an image or canonical
  representation. A Boolean decision procedure for R alone gives neither
  a cheap canonicalizer nor a type-theoretic quotient.
* **Native quotient only with an unmet need.** A set quotient requires class
  introduction, soundness, elimination into sets with respectfulness evidence,
  and a representative β rule. Exactness (equality implies R) is an explicit
  theorem/obligation; dependent elimination needs transported coherence.
  Id/J transports paths already present; it cannot introduce arbitrary new
  identifications. Truncating A alone collapses all inhabitants, not only the
  intended equivalence classes. R must not enter kernel conversion. Compare
  [Lean’s quotient](https://lean-lang.org/doc/reference/latest/The-Type-System/Quotients/)
  and [HoTT Book §6.10](https://homotopytypetheory.org/book/); neither design can
  be imported as a conservative macro over bare Σ and Id.
* **Witnesses.** even? descends modulo parity, but returning the original
  integer fails (0~2). Over mathematical integer pairs, a+d=b+c is the
  kernel of (a,b)↦a−b; difference descends, first projection fails.
* **Resources.** Restrict or quotient a copyable, appropriately frozen
  observation first. A refinement of an owning handle may preserve that
  same owner with checked evidence; state-sensitive evidence must expire
  or be re-established across mutation. Two empty boxes can have equal
  observations yet distinct live identities. Resource congruence would
  need a separate world-indexed simulation, compatible with framing,
  independent update, borrowing and failure.

Recommendation: keep Refine/Coarsen as names for the two experiments. After
the Σ proof and Id design, try proof-irrelevant refinement and lawful
setoid/classifier libraries before proposing a native quotient. No kernel
addition follows from this note.
