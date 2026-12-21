# Identity types and based J

This is the core contract. [Paper metatheory](../research/id-based-j.md)
provides preservation, confluence and strong normalization for the
mathematical rules, not a formal correctness proof of the executable
checker. The budget remains an independent implementation limit.

## Formation and introduction

If A forms at size s and a,b check at A, then (Id A a b) forms
at s; it synthesizes U only if s is small. In particular,
(Id U Word Word) is large and legal; (Id U U U) is not well formed.
Nullary refl checks against an expected identity type exactly when
its endpoints are definitionally convertible. Bare refl never
synthesizes a type; use (ann refl (Id A a a)) when needed.

## Based elimination and computation

    (J q (y p C) k)

Synthesize q and reveal its identity type Id(A,a,b). Form C under
fresh y:A, p:Id(A,a,y), in that order. The binders scope only over
C, not q or k. C may be small or large, including U. Check k at
C[a/y,refl/p] in the surrounding context. The result synthesizes
C[b/y,q/p]. Both substitutions are simultaneous, capture-avoiding
instantiations of the telescope. Declarative rules drop source mode
restrictions, not the typing premises. There are no hidden endpoint
arguments in the core J term.

The only new root contraction is J(refl; y,p.C; k) → k. It matches
actual refl, not convertible endpoints. Transparent definitions can
expose a refl; opaque proofs and open neutral proofs can leave J stuck,
even if endpoint equality is known. Compatible reduction applies inside
all Id fields and J components, including the open motive. Conversion
remains α and β/δ, now including J's one β rule. An identity proof never
makes its endpoints definitionally equal. No equality reflection, η,
UIP/K, function extensionality or proof irrelevance is added.

## Derivation witnesses

[The example](../examples/identity.pp) defines transport, sym, trans,
cong and dependent congruence as ordinary terms. It uses the small total
path space Sigma(x:A).Id(A,a,x) as a derived unit with constructor
pack(a,refl), where a:A is the identity function on Word. Dependent unit
elimination takes one split β and one J β on that constructor; the
contractibility proof lives in Id, not conversion. Zero-, one- and
three-field right-associated products use the same unit tail. Null,
null and tuple names in the example are declarations, not language
syntax or new primitives. There is no judgmental unit η rule.
