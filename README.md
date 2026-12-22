# Pre-Pie

An independent Racket experiment in static type computation. See the
[research roadmap](https://github.com/NoahStoryM/pre-racket/issues/186), the
[design proposal](https://github.com/NoahStoryM/pre-racket/issues/185#issuecomment-7915045342),
and the [core specification](spec/core.md).

For the isolated experimental Racket frontend, start with the
[Chinese progressive tutorial](docs/tutorial-zh/README.md) and its runnable fixtures.
The [phase summary](docs/tutorial-zh/phase-summary.md) distinguishes the pilot from the core.

Run from the repository root with Racket CS 9.3 (full distribution):

```sh
racket main.rkt examples/four.pp
raco test tests/core-test.rkt
```

The [first example](examples/four.pp) defines `Integer`, `PairOf`, `Point`,
`Twice`, and `Four` using ordinary definitions. In the output, `Four` has type
`U` and a nested `Sigma` normal form convertible to `(Pair Point Point)`.
`Pair` is now surface syntax for a nondependent Sigma. See the
[dependent pair rules](spec/sigma.md), or run `racket main.rkt examples/pairs.pp`
for large-package introduction and projection.

## Initial scope

The small core has one writable universe, a separate metalevel formation
class, Pi, lambda, application, Sigma, pack, dependent split, Id, refl, based J,
nonrecursive definitions, opacity, and beta-delta conversion. Arrows and curried surface forms are syntax.
`Word` is an abstract primitive type and does not specify a machine layout.
`cons` aliases `pack`; `car` and `cdr` elaborate into dependent `split`.
See [Id and J](spec/identity.md) and run `racket main.rkt examples/identity.pp`
for derived transport, dependent congruence, and unit elimination.

The first reader handles s-expressions. A separately scoped experimental
[#lang pilot](research/experiments/pre-pie-surface/README.md) elaborates
through Racket macros and modules into the same checked fragment.
No PreRacket dependency, solver, resource model, universes hierarchy, or backend.
There is no implicit eta rule. See [the research plan](research/roadmap.md)
for open decisions and staged acceptance criteria.

## Implementation boundaries

- `private/core.rkt`: scoped core syntax; bound occurrences become de Bruijn
  indices and global declarations get fresh identities.
- `private/check.rkt`: shape elaboration, formation and bidirectional typing;
  declaration order prevents recursive unfolding. Opaque bodies are checked
  and then discarded.
- `private/normalize.rkt`: indexed substitution, beta-delta reduction and
  comparison; receives a callback that only reveals checked transparent
  constants. The prototype uses syntactic normalization, not NbE.
- `main.rkt`: file reader, CLI and checked query API. The opaque program handle
  cannot be fabricated through this API.
- `tests/oracle.rkt`: independent named, alpha-refreshing substitution model
  for differential checks. It tests normalization on accepted fixtures, not
  the correctness of the type checker or strong normalization on all terms.

A normalization budget failure is reported separately from a typing diagnostic.
Tests are witnesses, not a mathematical proof.
