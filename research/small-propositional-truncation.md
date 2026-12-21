# Small, reduction-inert propositional truncation

Paper design and independent mathematical review for [#20](https://github.com/NoahStoryM/pre-pie/issues/20).
**No rules added to Pre-Pie.** The goal is an internal type of mere
inhabitation, not judgmental proof irrelevance or runtime erasure.

## Four-form candidate

Write isProp(C)=Π(u,v:C).Id(C,u,v). Proposed well-typed forms, with all
arguments needed for the reduction proof explicit in core syntax:

- T(A):U if A:U;
- box(A,a):T(A) if a:A;
- squash(A,u,v):Id(T(A),u,v) if u,v:T(A);
- rec(A,C,h,f,z):C if A,C:U, h:isProp(C), f:A→C and z:T(A).

There is **no** root reduction for these forms. Squash proves isProp(T(A)).
The point β law is an ordinary proof h(rec(A,C,h,f,box(A,a)),f(a));
no fifth syntax node is necessary. Pointwise uniqueness of recursors into
C is likewise obtained by h, not by equating functions. No extraction
into an arbitrary target or into U itself is allowed. Cross-size
elimination is a separate question, not an implicit resizing rule.

For C(z):U with each C(z) a proposition, D=Σ(z:T(A)).C(z) is a
proposition: lift the squash path of first fields and use fiberwise
propositionhood after transport. Recurse into D using
a↦(box(A,a),f(a)), then transport the result's second field along
squash from its first field to the requested z. The desired point β
path now follows from isProp(C(box(A,a))). This gives dependent
proposition-only elimination, not judgmental β or unconstrained
elimination. Compare [HoTT Book §3.7](https://homotopytypetheory.org/book/).

## What the current core does and does not establish

If A already has a local isProp witness, use A and the identity. If an
inhabitant a₀ of A is supplied, derived Unit is another special case:
use the constant introduction and eliminate via f(a₀), with point β by h.
For arbitrary small A, a Church candidate is
Π(P:Σ(X:U).isProp(X)).((A→fst(P))→fst(P)).
It has introductions and evaluations into individual small propositions,
but is **large** in this predicative language, and the standard proof
that the entire function type is a proposition uses Π-proposition
closure (e.g. via funext). Pointwise uniqueness alone is not an Id of
functions. Double negation additionally requires a suitable Empty and
its elimination is only to targets with the needed stability. Sealing
evidence does not add paths. These are failures of particular encodings,
not a nondefinability theorem for every ΠΣId term. No general same-small
derivation is established. The familiar higher-inductive approach
adds the point and path constructors and restricts the eliminator;
its computation rules are additional design choices.

## Metatheory of the inert candidate

It is useful to separate this paper argument from the implementation
of any new checker. Interpret the four new forms as saturated
applications of an ordered fresh telescope of rigid assumptions in the
old open kernel:

    T : Π(A:U).U
    box : Π(A:U).A → T(A)
    squash : Π(A:U)(u v:T(A)).Id(T(A),u,v)
    rec : Π(A C:U)(h:isProp(C))(f:A→C)(z:T(A)).C

Their types are legal large Π formations, not terms in a supposed
large universe. After ordered transparent unfolding, retain opaque
identities as rigid assumptions of translated types as in the old
proof. The translation preserves formation, typing and simultaneous
substitution by induction. Every non-δ contraction maps to a positive
compatible contraction, including under binders and inside all explicit
arguments. The application scaffold cannot create a head contraction.
An infinite old-centred step sequence would contradict open-context SN
of the previous calculus; a δ-only suffix is still ruled out by the
ordered declaration weights.

Raw parallel contraction adds only component cases; confluence follows
by the existing substitution/complete-development argument. Preservation
adds congruence and conversion for endpoints, supplied proposition
certificates and instantiated arguments; there are no new root cases.
This gives unbounded normal-form conversion on eligible inputs at paper
level. Old-term conversion is unchanged in a fixed old signature by
forward closure and raw confluence. This is not logical conservativity,
a machine verification, or a fixed-fuel completeness claim.

**Cost:** old-style closed canonicity does not extend as-is. In the empty
signature take small A=Word→Word and its closed identity a; let
S=Σ(y:A).Id(A,a,y), a proposition by based J. Recursing on box(A,a)
into S with constant branch pack(a,refl) stays stuck; even its first
projection is a closed neutral of A, propositionally equal to a.
Neither SN nor a β path constitutes computational extraction.

## Why not start with judgmental β?

[Kraus–Escardó–Coquand–Altenkirch](https://lmcs.episciences.org/3217)
show the extensional force of judgmental truncation β under Πη.
The following pressure test avoids a primitive Boolean. Given small
X, B(x), f,g:Πx.B(x), and e:Πx.Id(B(x),f(x),g(x)), let
S(x)=Σ(y:B(x)).Id(B(x),f(x),y) (a proposition), Z=Πx.S(x),
z₀=λx.(f(x),refl), z₁=λx.(g(x),e(x)). For D=Z→Z→Z use its two
selector functions b₀,b₁. Define
K(t)=λx.fst(rec(D,S(x),hₓ,λb.(b z₀ z₁)(x),t)).
With judgmental rec β, K(box(D,b₀)) and K(box(D,b₁)) are the two
lambda expansions of f and g. Congruence of K on squash equates
those expansions by Id. With even propositional Πη this yields full
small dependent funext. The inert candidate cannot make the same
endpoint identifications by conversion; its point paths do not
automatically combine into a function Id.

An η-free countermodel separates the stronger rule from **full** funext.
Use hereditary-finite set codes for U, ordinary Σ and discrete Id, and
interpret Π as dependent sections ×{0,1}. Lambda assigns tag 0 and
application ignores the tag, validating β but not η. Interpret T(A) as
empty or singleton according to inhabitance; rec selects the unique
element of the proposition target when applicable and even validates
point β. Two differently tagged sections with the same action are
pointwise equal but not Id-equal. This is a semantic nonimplication
check, not an argument against all encodings or a canonicity proof.
In the same model, when A is a singleton, isProp(A) has at least two
inhabitants because of the outer function tag. So the uniform claim
isProp(isProp(A)) also fails in the η-free core, even with the candidate
truncation. This is stronger than noting that the usual proof uses funext.

A left-linear judgmental rec(box(a)) rule might admit a candidate proof
requiring all reachable boxes to have realizing contents. It needs a
separate audit of normalization, confluence, consequences and useful
closed computation; the inert proof does not cover it. Recommend the
four-form contract only as a research interface until a use case
justifies its noncomputing cost.
