# Explicitly typed lambda and definition orthogonality (#65)

Reference master: 2529ea51d504e920b495b0cdc0dbcccfdc43bdfc
(tree 8c639f03f9cdb9f154b4d713d828986187b4109c). Scope is the Base adapter
and ordinary user source syntax only; raw .pp, mathematical rules,
elaborator, independent verifier and normalization are unchanged.

For a telescope of explicitly annotated binders and an explicit result,
typed lambda lowers to the original source ascription:

    (λ ([A : Type0] [x : A]) : A x)
    = syntax for (ann (λ (A x) x) (Π ([A : Type0] [x : A]) A))

The Pi domain types see preceding binders only; the result and lambda body
see the whole telescope. Independent fresh scoped identities preserve these
lexical binding relations. Empty binders lower to (ann e R), not a new unit
parameter or a discarded assertion. Anonymous typed terms can synthesize
by ordinary ann and also check against an external expected type.

A named inline header uses this same typed-lambda lowering, then its
explicit outer ascription yields the original ordered declaration pair.
Likewise both direct top-level (define v (ann e T)) and (define v : T e)
mean (: v T) (define v e),
so the original term and type are both checked. This is not arbitrary
type synthesis or an unchecked type query. The definition's opacity flag
is retained. If a separate annotation already precedes a definition, its
RHS ascription/typed lambda remains an expression; both assertions must
be checked, not selected by the adapter.

An explicitly typed nested function head preserves each parameter group
(syntactic recursion in the header, not a recursive function definition):

    (define ((id [A : Type0]) [x : A]) : A x)
    = (define id (ann (λ (A) (λ (x) x))
                     (Π ([A : Type0]) (Π ([x : A]) A))))

The parser collects groups from the innermost named head outward,
then builds nested Pi and lambda; it never flattens distinct groups.
Every binder is a unary abstraction and later binders may shadow earlier
ones even within the same group. The old duplicate.rkt and
nested-head-duplicate.rkt inputs retain their exact historical source but
are now run as positives. Every group,
including an empty one, uses the existing lexical/zero-currying rules.
An inline opaque variable or nested typed function header is still
checked before its body is hidden. The old ordinary untyped nested
function-header spelling is not newly accepted.

Direct raw syntax is the bounded contract: no unannotated ordinary
definition inference, no new top-level macro-to-definition inference,
no new general implicit motive inference, no typeof or new cons/list
semantics. Typed anonymous body sequencing follows the existing rule of
leading match-define plus a final expression. An explicit ann may supply
the same visible-type match motive adapter already used for declared
bodies. A visible scrutinee type borrowed from an earlier binder group is not
reinserted when a later group shadows its name or any identifier in that type.
This intentionally conservative rule avoids raw-annotation capture; rename the
shadowing binder or supply a correct explicit scrutinee annotation where available.
Late or general motives still need explicit annotation.

## Actual checks

From the repository root with Racket CS 9.3:

    python3 tests/migration/typed-lambda/run.py

The script creates a fresh local collection mount and actually instantiates
each positive and negative module in ordinary source-only and optional
independently verified modes. All positives serialize their checked source
closures; the existing scoped comparison oracle checks type/body/opacity
under a bijection of declaration-order identities. In particular all seven
notation fixtures have exactly equal checked signatures after this mapping,
not just equal outcomes at selected applications. Opaque bodies remain
unobservable through the checked handle; their original source is checked
and, in audit mode, independently verified by the existing facade.

The stage-1 surface regression group invokes this test in addition to its
historical same-source/differential corpus. The tutorial runs the new
positive example and retains a real no-explicit-annotation rejection. No
changes to the historical pinned checkout or statuses are required.
