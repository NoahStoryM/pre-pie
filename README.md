# Pre-Pie

An independent Racket experiment in static type computation, dependent types,
and mathematical proofs. Pre-Pie aims to derive a useful programming language
from a small mathematical core, using Racket's macros and modules.
See the [research roadmap](https://github.com/NoahStoryM/pre-racket/issues/186),
the [design proposal](https://github.com/NoahStoryM/pre-racket/issues/185#issuecomment-7915045342),
and the [core specification](spec/core.md).

The repository now includes an installable Racket collection and
`#lang pre-pie`. The current development baseline is
[10cc67e1](https://github.com/NoahStoryM/pre-pie/tree/10cc67e1bc75d31f25e64051898083758000091e):
the [#70 Base migration](https://github.com/NoahStoryM/pre-pie/pull/70),
[#73 explicit product functions](https://github.com/NoahStoryM/pre-pie/pull/73),
[#76 match binding](https://github.com/NoahStoryM/pre-pie/pull/76), and
[#77 native modules](https://github.com/NoahStoryM/pre-pie/pull/77) are merged.
The language is still experimental; no release is implied.

## Getting started

Use Racket CS 9.3 (full distribution). From the repository root, link this
checkout into your Racket installation:

```sh
raco pkg install --link --name pre-pie "$PWD"
racket docs/tutorial-zh/examples/01-functions.rkt
```

Save the following as `hello.rkt`, then run `racket hello.rkt`:

```racket
#lang pre-pie
(define (id [A : Type0] [x : A]) : A x)

(define (same [w : Word]) : (= Word (id Word w) w)
  (refl Word w))
```

Successful instantiation means the definitions and proof checked; it is
normally silent. `Word` is an abstract small type, not a machine integer.
`Type0` is the public type of small types; it is not itself an inhabitant of
Type0. Neither U nor Type is provided as a public alias; U remains the
internal core spelling and an ordinary user-defined name at the surface.

## Mathematics and learning

- [中文入门教程](docs/tutorial-zh/README.md): step-by-step examples for Racket
  and Typed Racket programmers.
- [用户侧语言参考 / Language reference](docs/reference-zh.md): implemented
  syntax, mathematical meaning, and current boundaries.
- [Ordinary mathematical library](math.rkt):
  [identity](math/identity.rkt) (transport, symmetry, transitivity, congruence),
  [unit](math/unit.rkt) (elimination and contractibility), and
  [products](math/products.rkt) (swap, associativity, unit maps and pointwise
  inverse laws).
- [Research roadmap after Stage 1](docs/research-roadmap.md).
- [阶段收尾索引与推荐阅读顺序](docs/research-closeout-20261225.md).

A mathematical library uses native Racket module imports. Checked definitions
are recognized automatically when referenced in mathematical source:

```racket
#lang pre-pie
(require pre-pie/math)

(define (back [A : Type0] [a : A] [b : A] [p : (= A a b)])
  : (= A b a)
  (sym A a b p))
```

Native require modifiers preserve lexical identity. The consumer retains the
whole referenced provider checking unit (G1); native require still instantiates
its modules. Racket host values are
not mathematical definitions; a host macro that constructs mathematical syntax
can explicitly import the corresponding Pre-Pie syntax bindings. The current
module adapter does not implement arbitrary ordered top-level macro expansion
or bootstrapping of imported aliases for native host directives.

The tutorial runner can be used without installing the package. It sets up its
own temporary collection and instantiates complete examples, including expected
failures and a small category-theory acceptance fixture:

```sh
python3 docs/tutorial-zh/run.py
python3 docs/tutorial-zh/run.py --recheck
```

The second command also independently rechecks the same ordered checked source
closures. For an installed collection, `PREPIE_VERIFY_SOURCE=1 racket hello.rkt`
enables this second gate for one program. The original source checks always run.

## The mathematical core and its boundary

The current calculus has local variables and ordered nonrecursive definitions,
one universe `U` (public spelling `Type0`) with an external small/large formation distinction, the
abstract type `Word`, dependent functions (Π, λ, unary application), dependent
pairs (Σ, pack, split), and intensional identity (Id, refl introduction, based
J). Conversion is α and compatible β/δ, including split and J β rules.
Transparent definitions unfold; opaque definitions expose only their checked
type and identity. Ascription is a checking aid erased before core reduction.

Base exposes the core pack/split rules directly and derives arrows and
automatic currying, explicitly typed anonymous lambdas, explicitly typed
nested function headers, inline or ascribed variable definitions, and
nonrecursive transparent local let/let*/internal definitions and sequential
local set! (fresh checked binding versions, not mutation) from the same ordinary
source checking path, Pair/Pairof,
first-class explicit small-product cons/car/cdr and dependent
cons*/car*/cdr*, the contractible Null/null,
finite List*/List and dependent list*/list, anonymous `_` binders,
structural dependent records, and restricted irrefutable matching (ordinary
result annotation or bounded expected-type checking; variable scrutinees
abstract by binding identity, general expressions use constant families). Public
`refl` is a transparent first-class function over small types; its private
introduction form is not exported. These conveniences do not add mathematical
rules. There is no implicit η, equality reflection, function extensionality,
proof irrelevance, UIP, or additional universe level.

Racket's native require/provide independently export structural Record type
schemas, ordinary constructors/accessors and other checked definitions. Record
patterns follow the constructor's lexical identity across rename/prefix/re-export;
the type name is structural, not nominal or a new universe inhabitant.
Native module bindings and hygienic
`define-syntax-rule`/`define-syntax` provide the present surface abstraction;
`for-syntax` retains Racket's phase semantics. The language
does not yet have a general module-signature calculus, nominal records,
arbitrary pattern matching or motive inference, recursive lists, fully general large-type formation with local definitions, immediate-lambda
application specialization or implicit conversion, Refine/Coarsen, propositional truncation, or a runtime
backend. The ctp examples are acceptance tests of mathematical expression,
not a complete category library. PreRacket/Storage, resource semantics and
cross-language execution remain research directions, not installed features.

## Legacy CLI and implementation

The original mathematical s-expression reader and query API remain available
independently of the Racket collection:

```sh
racket main.rkt examples/four.pp
racket main.rkt examples/pairs.pp
racket main.rkt examples/identity.pp
raco test tests/core-test.rkt
bash tests/cli.sh
```

The [first example](examples/four.pp) defines `Integer`, `PairOf`, `Point`,
`Twice`, and `Four` using ordinary definitions. In the output, `Four` has type
`U` and a nested Sigma normal form convertible to `(Pair Point Point)`.
This old reader is not the macro-enabled `#lang pre-pie` surface language.

- `private/core.rkt`: scoped core syntax with de Bruijn indices and fresh
  global identities.
- `private/check.rkt`: formation, bidirectional source checking, and
  declaration checking.
- `private/normalize.rkt`: indexed substitution, β/δ normalization and
  comparison with checked transparent unfolding. This remains the syntactic
  normalizer, not NbE.
- `elaborator.rkt` and `kernel.rkt`: checked-source and independent scoped
  core verification interfaces; source evidence is not itself typing authority.
- `base.rkt`, `lang/reader.rkt`, and `private/surface.rkt`: Racket-derived
  surface syntax, bindings and module closure checking.
- `main.rkt`: legacy file reader, CLI, and checked query API with opaque
  program handles.
- `tests/oracle.rkt`: independent named-substitution normalization oracle.
  See [migration tests](tests/migration/README.md) for bounded differential,
  source, verification, surface and documentation acceptance.

See the [dependent pair rules](spec/sigma.md), [Id and J](spec/identity.md),
and [research plan](research/roadmap.md) for mathematical details.
Budget exhaustion means no judgment was obtained, not a mathematical rejection.
Paper metatheory and finite differential checks do not constitute a
machine-checked correctness proof of the entire implementation.
