# Isolated #lang pre-pie pilot

From the repository root, with Racket CS 9.3:

```sh
export PLTCOLLECTS="$PWD/research/experiments/pre-pie-surface:"
raco test research/experiments/pre-pie-surface/check.rkt
racket research/experiments/pre-pie-surface/examples/records.rkt
racket research/experiments/pre-pie-surface/examples/modules/client.rkt
racket research/experiments/pre-pie-surface/examples/modules/macro-client.rkt
racket research/experiments/pre-pie-surface/examples/ctp/endomorphisms.rkt
racket research/experiments/pre-pie-surface/examples/ctp/client.rkt
```

These are actual modules; successful instantiation is the checked result
and emits nothing. `raco make` or macro expansion alone is **not** proof
verification. The `#lang` is available only with the experimental collection
path. No default user package or production lexer/checker is changed.

- [Dependent record example](examples/records.rkt): named construction,
  dependent field type, and two-field named split with an explicit motive.
  A macro introduction and two distinct variables test lexical hygiene.
- [Module client](examples/modules/client.rkt): native relative require,
  rename/reexport, a transparent exported equation and a distinct opaque
  definition. [Macro client](examples/modules/macro-client.rkt) exercises
  the definition-site binding across modules despite a same-spelled local.
- [ctp example](examples/ctp/endomorphisms.rkt): a concrete Setoid and a
  noncommutative one-object category, opposite composition, product
  associativity, Hom action, a conjugation functor and its naturality
  witness. [ctp client](examples/ctp/client.rkt) calls the diagonal
  through a renamed import.

Racket provides syntax objects, real module binding and phase distinctions.
`imports` authorizes specific resolved host binding origins to enter
mathematical terms: equivalent native aliases of that origin also refer
to it. At instantiation, the adapter admits only its internal mathematical
export values and rechecks the dependency closure together with the new
module. A private definition can participate in unfolding a transparent
export without its name being available in the consumer. A definition
written `define-opaque` instead contributes no public delta equation.
This is not a security sandbox for arbitrary Racket require/transformer
code, a native generative functor system, a durable checked module
interface cache, or a proof about opaque runtime-link artifacts. Native
Racket provides can reexport host bindings, but these cannot be consumed
as checked mathematical imports.

The pilot preserves source locations into checker input. Some diagnostics
still print canonical internal names; improve their display without
weakening binding identity. Supported record surface is intentionally
small (fixed telescopes, named or positional constructors, two-field
named split). It reuses Sigma and the stock type checker; no new
conversion rule, macro-based proof marker or automatic naturality rewrite.

## Follow-up #42 / #43: public reflexivity and zero-length spines

In this isolated successor to #41, the public `refl` is an ordinary
transparent checked value of type `(Pi ([A : U] [x : A]) (Id A x x))`,
not a check-only special form. Its one internal host prelude declaration
lowers the private introduction operation to the unchanged stock Refl
marker. No binding named `#%refl` is exported, and public mathematical
syntax rejects it both directly and in operator position. If a host
module is trusted to run arbitrary Racket code, that is already a separate
trust boundary, not the promise of this surface. Ordinary refl aliases,
partial applications, shadowing and reexports are ordinary native
binding operations, not syntax-directed overloads.

See [refl and empty spines](examples/identity/refl.rkt) and
[renamed client](examples/identity/client.rkt). `(Pi () A)`,
`(lambda () e)`, `(f)` and `(define (f) e)` lower to their
empty-fold forms; the current single-result arrow remains unchanged.
The compiler validates proper telescope/parameter lists, handles native
macro dispatch first, and rejects malformed reserved forms, empty Sigma
and empty records. Zero grouping does not synthesize a type for
non-synthesizing syntax, add a Unit, or provide a thunk.

The ctp, module and record examples now use explicitly typed ordinary
reflexivity. J reduces with a genuinely transparent Refl, not with an
opaque or open proof just because the endpoints are convertible.
There is one intentional incomplete migration: large-carrier Id proofs
such as `(Id U Word Word)` were possible with stock check-only refl but
cannot be made by applying this small-carrier function to U. The original
.pp checker and examples are unchanged. A fixed-carrier, separately
checked transparent helper with type `(Pi ([X : U]) (Id U X X))`
could be implemented inside the trusted prelude without a new core rule;
adding it as a public facility needs a distinct surface policy. This
experiment does not expose such a helper, overload refl, or introduce
U : U. The user must decide how large identity introductions should
eventually be made accessible.
