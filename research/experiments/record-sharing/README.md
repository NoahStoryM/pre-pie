# Dependent packages and normalization cost (isolated)
 
This is a follow-up to #52 and #54 under the research decision of 2026-12-24. The
ctp mathematical subset is an **acceptance suite**, not a migration target.
The frozen Π, Σ, Id system is unchanged; universe levels are a future design.

From the repository root with Racket 9.3:

```sh
racket research/experiments/record-sharing/check.rkt
racket research/experiments/record-sharing/profile.rkt
```

## A normal mathematical construction, not a new core rule

Instead of recomputing a neutral large Category several times, package its
result with the operations and proofs that refer to that particular result.
The following is mathematical notation (the actual large sigma and its nested
split motives are generated as ordinary source terms in check.rkt, not a new
surface syntax):

```text
ProductWithProjections :
  Π K:Category. Π L:Category.
  Σ P:Category. Pair (FunctorBetween P K) (FunctorBetween P L)
```

The construction uses one set of explicit dependent splits and the existing
ProductCategory / Proj1Functor / Proj2Functor definitions. Consumers take the
already-produced dependent package and recover a projection whose domain is
`car R`: for example `(define (FromPackage1 K L R) (car (cdr R)))`.
The complete producer and both consumer signatures are in check.rkt. The
small generic Shared / SharedUse example demonstrates the same idea without
categories. See also ../base-sharing/README.md for independently tested
ordinary user-facing macro and record examples.

The package specifies one object and its two arrows of functor types, not the
universal property of a product. In particular it does not assert that a
neutral result P is definitionally equal to an independently expanded
ProductCategory K L. This is an alternative interface, not a proof of the
original BundledProj1 type judgment. Values are not erased; no eta, proof
irrelevance, function extensionality, or new kernel axiom is assumed.

## Frozen public entry point, actual experiments

A stock run at 100,000,000 normalization ticks produced:

| Case | Result |
|---|---|
| Existing prefix | 100 declarations |
| Original neutral bundled projection | no judgment (budget) |
| One packaged product and two projections | 101 declarations |
| Two consumers of a neutral package | 103 declarations |
| Concrete package, noncommuting flip and open path observation | 104 declarations |
| Wrong endpoint | rejected |
| Small general shared record and consumer | 2 declarations |
| Neutral sigma eta via refl | rejected |
| Sigma eta via split, as a proposition | 1 declaration |
| Large sigma as a member of U | rejected |

The small record and the nontrivial observations exercise actual typechecking,
not just surface expansion. A separate neutral accessor that constructs the
product again from K and L still exceeds 100M. The generator uses fixed
symbols for this test fixture; it is not a proposed general hygienic macro.

## Measured bottleneck

Instrumented copies of the frozen modules run in a separate namespace;
profile.rkt never changes production files. It records ticks in shift,
instantiate and weak-head normal form; counts include the tick triggering
budget exhaustion.

| Variant | Prefix ticks | Original neutral bundled projection |
|---|---:|---|
| Stock | 2,608,573 | 100M: no judgment |
| Zero-shift shortcut | 2,559,190 | 100M: no judgment |
| Recursive WHNF compare + zero shift | approx. 2.6M | 100M: no judgment |

Original stock target: instantiate 84,636,331; shift 2,221,297;
weak-head 13,142,373. This workload is dominated by substitution traversal
rather than weak-head reduction itself. The stock ordinary package passed at
36,044,032 ticks, neutral consumers at 55,419,774 ticks, concrete observations
at 39,339,909 ticks (independently profiled research run). A separate
single-projection package passed at 16,980,876 ticks.

An exploratory closed-subterm support cache and its combination with recursive
WHNF comparison also failed to complete the original bundled target. Some
cases reduced tick counts but increased wall time. Tick definitions differ
between algorithms; neither these measurements nor fifteen finite
normal-form/conversion comparisons constitute an algorithm correctness or
general performance theorem. Wall times also vary with concurrent workload.
The support-cache variant is not included as a production recommendation or
part of the stock test. Prefer the simpler ordinary mathematical package and
better measurement before changing normalization.

## Classify the failure honestly

* Mathematical boundary: the Category schema is large, not an element of the
  one small universe U. A larger universe is a separate future decision.
  Definitional eta is deliberately unavailable; propositional eta for sigma
  can be proved by existing elimination.
* Surface boundary: the raw .pp input does not offer named records; hygienic
  expansion and explicit motives can express useful patterns without extending
  the core. The Base experiment independently demonstrates this.
* Engineering boundary: the original neutral bundled projection consumes the
  normalization budget. No judgment is not a mathematical rejection.
  Independent evidence rechecking has similar measured blowup. We retain
  the original failing case instead of adding a special rule.

Both existing research PRs remain draft, and no production change follows
from this experiment without a separate decision.
