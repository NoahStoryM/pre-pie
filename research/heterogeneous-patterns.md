# Fixed heterogeneous products and irrefutable patterns

Research note for [#11](https://github.com/NoahStoryM/pre-pie/issues/11).
No macro, Null, Values or matching facility is introduced here.

## Encoding and the unit question

For positive arity alone, encode the singleton as its field and a longer
tuple as a right-associated product. This is expressible in existing Σ.
For a *uniform null-terminated* encoding, (List)=Null and
(List A B C)=Pair A (Pair B (Pair C Null)); even (List A)=Pair A Null, not A.
This latter choice requires a small unit type not established by current Σ.
An inhabited large polymorphic identity type is not a small unit, has no
unit elimination, and does not make neutrals judgmentally equal. If needed
separately, study Null/null and β-only dependent unit elimination; do not
import Pie's stronger [Trivial](https://docs.racket-lang.org/pie/) equality rule.
A wildcard can simply leave the actual tail in scope. Matching literal null
when the result depends on the tail needs an elimination rule or other
explicit evidence.

## Lowering

For the positive-arity encoding, given p:Pair A (Pair B C) and
f x y z:R(pack x (pack y z)), the dependent expansion is

```racket
(lambda (p)
  (split p (q (R q))
    ((x t)
     (split t (s (R (pack x s)))
       ((y z) (f x y z))))))
```

In the uniform-tail encoding add a third split, whose motive is
R(pack x (pack y v)); the branch receives the actual tail n. Only a
nondependent result can generally ignore it without additional evidence.
For p:Σ(A:U).A the second field retains the type named by the first.
Replacing a neutral p by reassembled projections is not valid without η.
Associations/nesting and curried vs product arguments admit explicit adapters,
not judgmental identifications.

An ordinary definition handles fixed arity when types/motives are explicit.
A hygienic macro handles variadic notation and binders, obtains one scrutinee
binding, and emits a pattern request. Elaboration exposes Σ heads, checks
arity and scopes, and infers or requires motives/ascriptions. Kernel checks
only the resulting core terms. Begin with one exhaustive irrefutable clause;
do not silently inherit [Racket's repeated-name tests](https://docs.racket-lang.org/reference/match.html),
guards, literal matches, or general coverage/failure.

A Refine pattern binds one carrier. Coarsen patterns bind two representatives
of the same carrier. Annotations see the enclosing context; fields are in
scope only in the predicate/relation; reject duplicate names in the joint
scope. Choose the lowering explicitly: a split with constant branch may stay
stuck on a neutral, while projection substitution into a constant ignores the
scrutinee. Do not claim those lowerings are definitionally equal. Quotient
respectfulness is independent of binder syntax.

Tests before adoption: zero/one/three/malformed arity, nested shadowing,
duplicate names, large type incorrectly ascribed U, genuinely dependent
field, neutral η counterexample, and ignored tail vs null matching. No
implication for PreRacket multiple-return ABI, allocating vs unboxed
representation, or linear copy/drop permissions.
