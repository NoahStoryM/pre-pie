# Architecture audit #49 fixtures

Research-only examples. No Kernel, production language, public API or CI change.
Run at frozen master plus this directory, with Racket CS 9.3:

```sh
raco test research/experiments/architecture-audit-49/check.rkt
```

Expected: 10 tests passed. These are actual object-language checks via the public `read-program` entry, not host-language mock proofs.

- `path-category.pp` is a standalone stock .pp input (14 definitions), including path identity, composition, the two unit laws, associativity and congruence. `path-wrong-endpoint.pp` must be appended separately and rejected.
- `path-end-category.pp` is appended to the existing `../ctp/category.pp` by the runner, 58 declarations total. It constructs a large Category telescope over the path × endomorphism arrows, proves pointwise Setoid laws, and tests two non-definitional-equal selector objects with noncommuting flip/dup loops. `path-end-negatives.rktd` holds five individual rejected source snippets.
- Hom equivalence in the mixed model deliberately forgets the first path component; it does not identify packs by Id or license arbitrary functions to respect that equivalence. No new axioms, UIP or funext.
- The two selector objects are not definitionally equal. This is not an internal proof of inequality, nor is a Word inhabitant assumed.
- The check-only `refl` syntax is stock .pp, not the surface `#lang pre-pie` public transparent function.
- General OppositeCategory, ProductCategory, Functor, NaturalTransformation library interfaces and their ideal Base syntax are the next **design/verification scope**, not implemented by these fixtures. Historical specific cases already exist; this directory does not claim a complete ctp port.

See [architecture audit and next acceptance plan](../../architecture-audit-49.md).
