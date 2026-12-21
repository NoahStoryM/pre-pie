# Pre-Pie core: single-universe experiment

This is the mathematical specification of the current prototype. A sort in this
document is a metatheoretic classification, not a term. There is neither an
object-level large universe nor a rule treating a type as its own type.

## Syntax and contexts

Core expressions are variables, declared constants, `U`, `Word`,
`Pi ([x : A]) B`, `lambda (x) e`, unary application `(f a)`, and the
three dependent-pair forms specified in [Sigma](sigma.md), and the three
identity forms in [Id and J](identity.md).
Term ascription `(ann e A)` lets an explicitly typed term synthesize; it leaves
no trace in the core. `Word` is an atomic type, not a commitment to word size
or representation. `Pair` is surface syntax, not a type former in the core.

A context consists of a checked signature followed by local assumptions.
Each declaration has a fresh identity, an earlier-context type, and a checked
body. A transparent declaration makes that body available to conversion;
an opaque declaration exposes only the type and identity. No declaration is
visible in its own signature or body. The signature order is part of the
fragment; local variable binding is lexical, and the binder of a Pi is not
in scope in its domain. Renaming never changes binding identity. A local name
may shadow an outer name, including a declaration. Duplicate top-level names
and duplicate names within a single surface binder list are rejected.

## Formation and typing

Write `Γ ⊢ A type^s` for formation, with `s ∈ {small, large}` and
`small < large`. Write `Γ ⊢ e ⇒ A` for synthesis and `Γ ⊢ e ⇐ A` for checking.
A type expected by checking is already well formed. These are the rules:

- `U type^large`, without a synthesis rule for `U`.
- `Pi ([x : A]) B type^max(s,t)` if `Γ ⊢ A type^s` and
  `Γ,x:A ⊢ B type^t` with a fresh identity for `x`.
- Otherwise, if an expression synthesizes a type convertible to `U`, it
  forms a small type. In particular a neutral `F A` can be a small type;
  formation does not require evaluation to a primitive type.
- An accessible variable or constant synthesizes its context type.
- `Word ⇒ U`. See [Sigma](sigma.md) and [Id and J](identity.md) for
  their formation, introduction and elimination rules.
- A Pi synthesizes `U` precisely when its formation is small. A large Pi
  can annotate a term or be another Pi's domain or codomain. It cannot be
  passed as an inhabitant of `U`. This fragment has no type-level
  variables ranging over the *large* formation class.
- To synthesize `(f a)`, synthesize the type of `f` and normalize it
  to a Pi `([x : A]) B`; check `a ⇐ A`; return `B[a/x]`.
- To check `lambda (x) e` against a type, normalize the type to a Pi
  `([y : A]) B`, extend the context with fresh `x:A`, and check the body
  against `B[x/y]`. A raw lambda does not synthesize.
- Otherwise, check by synthesis and conversion to the expected type.
- To synthesize `(ann e A)`, form `A`, check `e ⇐ A`, return `A`.

Examples: `Pi ([x : Word]) Word` is small. `Pi ([A : U]) A` and `U -> U` are
large but legal types. A constant declared with type `U -> U` can accept a
small type as a term. It cannot accept `U` itself at that domain. Higher-order
constructors can nevertheless accept ordinary terms of type `U -> U`, by using
that explicitly large type as their domain. This is not quantification over
an object universe of large types.

## Elaborated core invariant

The rules above are rules for *checking source*. Erasing an ascription or
instantiating a Pi codomain need not produce syntax that can synthesize again
as written. The result is an internally typed term, not another source input.

For the invariant, use the declarative core judgment `Γ ⊢ t : A`: variables,
constants, `Word`, and small Pi have the corresponding rules above
without synthesis/check modes. Add the ordinary Pi introduction and
elimination rules:
- If `Γ ⊢ A type^s`, `Γ,x:A ⊢ B type^t` and `Γ,x:A ⊢ e : B`,
  then `Γ ⊢ lambda (x) e : Pi ([x : A]) B`.
- If `Γ ⊢ f : Pi ([x : A]) B` and `Γ ⊢ a : A`,
  then `Γ ⊢ (f a) : B[a/x]`, regardless of the syntax of `f`.
- If `Γ ⊢ t : A` and well-formed `B` is convertible to `A`, then
  `Γ ⊢ t : B`. Declarative formation uses the same small/large clauses,
  with `Γ ⊢ t : U` sufficient for small formation. This judgment does not
  add a typing rule for `U` itself. See [Sigma](sigma.md) for the
  declarative dependent-pair rules and [Id and J](identity.md) for identity rules.

The intended invariant is that source elaboration yields terms of this
declarative judgment (or the stated formation class). Core substitutions must
preserve both typing and formation, using the substituted context when later
bindings depend on the binder being removed. Core reduction must preserve the
typing or formation judgment. These are proof obligations, not consequences
of the source algorithm or of its passing tests.

Example: with `F : (-> U U)`, `(F Word)` forms a small type. Applying a
consumer of `F` to `(lambda (T) T)` can create the core codomain
`((lambda (T) T) Word)` during substitution. This is declaratively typed
and normalizes to `Word`. Writing that same lambda-headed application
directly in source requires annotating its head so it can synthesize.

## Conversion

Declarative conversion is the equivalence generated modulo alpha by
compatible lambda beta, delta, split-beta and J-beta. The prototype compares normal forms
when it obtains them; see the [Id proof boundary](../research/id-based-j.md#full-contextual-strong-normalization). Lambda beta substitutes a
term for a binder in the body of a lambda application; [split-beta](sigma.md#core-rules)
substitutes both fields for the branch binders. [J-beta](identity.md)
returns the branch only on an actual refl proof. Delta replaces a
transparent constant by its checked body; it never expands an opaque
identity. Reduction is congruent underneath binders and in every term component. Ascription is erased after checking. Substitution is
capture-avoiding, including placement under nested Pi codomains and lambda
bodies. The arrow uses a fresh inaccessible binder.

No eta rule, proof irrelevance, host evaluation, external solver, or arbitrary
rewrite rule is part of conversion. A stuck neutral application is not an
error if typing allows it. Two different opaque identities are not
definitionally convertible, which is not a proposition claiming they are
unequal. A normalization budget failure is inconclusive, never a negative
equality decision. The implementation and differential tests are evidence for
the rules, not a machine-checked metatheorem.

## Surface and implementation choices

A file is an ordered sequence of adjacent `(: name type)` and
`(define name expression)` or `(define (name x ...) body)` declarations.
`define-opaque` behaves like `define` during checking, then seals the body.
There is no unchecked `postulate` form. Top-level forward references are not
accepted even when the forward references would form an acyclic graph.
Multi-binder Pi and lambda group syntactic binders; application with several
arguments nests to the left and arrows associate to the right (an arrow with only a result is that result). ASCII syntax
is normative; Unicode `Π`, `λ`, `→` are aliases. Reserved syntax names cannot
be rebound. Inspection and conversion commands belong to the driver, not to
the core language.

The first frontend reads s-expressions; it is not a Racket macro expander
and does not load user files as Racket. Racket modules are used for
implementation abstraction. A future hygienic Racket macro frontend may
resolve identifiers by namespace and binding identity before constructing
the same core; host macros must never inject unchecked core. Cross-module
interfaces, linking and import/re-export identity have not yet been specified
or implemented. No dependency on PreRacket, resources/ABI, recursion, or
further universe levels.
