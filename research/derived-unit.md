# A derived small unit for finite products

Design for [#11](https://github.com/NoahStoryM/pre-pie/issues/11),
conditional on the [based Id/J rules](id-based-j.md). Independent review
checked typing and reduction. Not implemented.

Choose small A=Π(x:Word).Word and a=λx.x, requiring no Word inhabitant.
Define NullD=Σ(x:A).Id(A,a,x) : U and nullD=pack(a,refl) : NullD.
For C formed under z:NullD, k:C[nullD/z] and p:NullD:

    elim(p; z.C; k) =
      split(p; z.C;
        x,e. J(e; y,q.C[pack(y,q)/z]; k))

In the split branch e:Id(A,a,x). The J motive substitutes a well-typed
pack(y,q); its reflexive instance is C[nullD/z], and its result
C[pack(x,e)/z] is exactly the split branch type. On nullD there are two
root steps: split β and J β, yielding k. A bare source pack in the
scrutinee needs an ascription. C can be large, including U, by direct
or type-directed elaboration, not by quantifying over all large families.
Taking C(z)=Id(NullD,nullD,z) and k=refl gives pointwise propositional
contractibility. It does not give judgmental η, UIP, or proof irrelevance;
a neutral p can leave split stuck, and neutral evidence can leave J stuck.

The transparent encoding exposes Σ structure; an opaque alias would hide
its conversion too. A primitive β-only alternative (Null:U, null:Null,
unit-elim with a null-headed reduction) is mathematically straightforward:
seed [Null] by SN and extend candidate saturation for unit-elim using
scrutinee, motive and branch heights. It is unnecessary for the displayed
contract after Id. A native abstraction or judgmental unit η would be a
different proposal; compare [Pie Trivial](https://docs.racket-lang.org/pie/)
and [Agda record η](https://agda.readthedocs.io/en/latest/language/record-types.html).

The uniform finite-product encoding is foldr Pair NullD: (List) is
NullD, (List A) is Pair A NullD, and larger products associate right.
The right-unit maps are explicit and their inverses hold pointwise by
split and unit elimination; neither Pair A NullD≡A nor function equality
without a separate principle follows. Positive arity can already use
the final field as tail if a zero-arity convention is not needed.

The cartesian terminal object is not the linear tensor unit:
a linear unitor retains every owner, and a zero-slot owner does not have
empty ownership footprint. No change to PreRacket Values, layout or ABI.

Recommendation: prioritize Id. Only add derived Unit when a concrete
zero-arity/dependent pattern needs it; add no dedicated Null primitive
without a reason beyond formation, introduction and β elimination.
