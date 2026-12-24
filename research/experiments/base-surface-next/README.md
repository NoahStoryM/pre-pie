# Base surface: structural named records, lists and checked patterns (isolated)

Research continuation of the accepted Null-tail design (#59, HEAD
`1ce439cb`). New experimental collection copied from that adapter;
production Core, normalizer, reader and existing collections remain frozen.
No new mathematical construction, equality axiom, or nominal type identity.

## Programmer example

The complete fifteen-line [quickstart.rkt](examples/quickstart.rkt) is a
real checked module:

```racket
#lang pre-pie
(record marked
  ([A : U] [x : A] [proof : (= A x x)])
  #:type-name Marked)

(define (certificate [p : Marked])
  : (= (marked-A p) (marked-x p) (marked-x p))
  (match p [(marked A x proof) proof]))

(define (example [w : Word]) : (= Word w w)
  (certificate (marked Word w (refl Word w))))

(define (swap [p : (List Word Word)]) : (List Word Word)
  (match-define (list a b) p)
  (list b a))
```

To instantiate, select **only** this collection (rather than either old
surface experiment):

```sh
export PLTCOLLECTS="$PWD/research/experiments/base-surface-next:"
racket research/experiments/base-surface-next/examples/quickstart.rkt
```

### Structural record

`#:type-name` is mandatory, and constructor and type-name must differ.
A schema shares the mathematical namespace with ordinary definitions,
imports, other schemas, and generated accessors. Duplicate names are
rejected; there is no capitalization heuristic or automatic type-name.
Local mathematical binders still have their usual lexical scope.

The above record denotes the same ordered telescope:

```text
Marked = Σ [A:U] [x:A] [proof:Id A x x]. Null

marked       : Π [A:U] [x:A] [proof:Id A x x]. Marked
marked-A     : Π [p:Marked]. U
marked-x     : Π [p:Marked]. marked-A p
marked-proof : Π [p:Marked]. Id (marked-A p) (marked-x p) (marked-x p)
```

The four generated names are **ordinary transparent checked definitions**.
Construction uses Pack at each field, ending at null; a selector is car
after the corresponding sequence of cdr projections. The selector
codomain is the declared field type with previous field references
replaced by earlier projections, so its type is definitionally equal to
the accessible selector-based signature above. A constructor can be
partially applied (`(marked Word)`), passed as a higher-order argument,
and a selector can be stored as an ordinary value. It is not a macro that
only works at full arity.

The empty constructor is an ordinary Null inhabitant (a zero-argument
application surface form is the same value); empty schemas do not hide
their shape. With a single field, the type is Pair T Null, not T. Field
labels do not establish type identity: two independent records with the
same ordered field types definitionally equal under corresponding
binders are structurally convertible, even if names differ. No η
principle is added. In contrast, **nominal Struct remains a future design**.

The type-name is a scoped structural type schema expanded in the
definition's context, not an independent nominal object. A small schema
can serve as an ordinary U-valued type expression; a large schema such
as Marked cannot be forced into U. Giving its name does not create
`U : U`. Type-scheme export is deliberately not implemented by this
prototype (no unchecked host marker grants mathematical identity). Actual
constructor/selector functions are exported and reimported as checked
bindings with native Racket rename; a client can use a structurally
equivalent explicit schema. Repeated shape definitions remain convertible.

### Pair, equality, and finite lists

- Preferred `Pair A B` is the stock nondependent Σ form; `Pairof` is an
  ordinary Racket alias macro. This includes large-carrier formation,
  not merely the small universe.
- `(= A x y)` elaborates to ordinary `Id A x y`. It is a type-form
  spelling, not numerical comparison, equality reflection, or a new
  polymorphic value that assumes U contains every type. Both Id and =
  remain valid. Large Id formation is not a promise of generic public
  large-carrier refl.
- `Null` and `null` remain the checked transparent singleton encoding
  of #59. No new unit elimination, judgmental η, or primitive constant.
- `List` and `list` are native recursive hygienic syntax-rules macros,
  e.g. `(List A B)` expands to `(Pair A (Pair B Null))` and
  `(list a b)` expands to `(cons a (cons b null))`. The zero forms
  are Null/null. Their definition-site terminal binding is hygienic
  under caller Null/null shadowing. These are finite heterogeneous
  products, not recursive runtime lists.
- The stock `cons` (or `pack`) is a **checking form**, not a universal
  synthesizing first-class function. `(car (cons x null))` lacks
  a pair type; `(car (ann (cons x null) (Pair Word Null)))` is checked.
  Nonempty list has the same limitation. Record constructors can be
  ordinary functions because their telescope is known and checked.
- Unicode Π, Σ, λ, → and ASCII Pi, Sigma, lambda, -> continue to lower
  to the unchanged stock syntax; zero Π and Σ groups fold to the body.
  All ordinary raw source and checking-only core introductions remain
  unchanged outside this experimental surface.

### Irrefutable patterns and result motives

A local `match` has exactly one clause, with a fixed-shape record
constructor or `list` pattern. Identifier binders and repeated ignored
`_` are supported. Patterns with literals, nested patterns or multiple
clauses are rejected rather than pretending the language supports
failure or arbitrary branching.

There are three checked forms:

```text
(match value [(marked A x proof) body])
(match value : Result [(marked A x proof) body])
(match value #:motive (whole ResultDependingOnWhole)
  [(marked A x proof) body])
```

The ordinary `: Result` is not a kernel motive. From the previous
prototype, the adapter abstracts a resolved scrutinee identifier in the
already-scoped result type, reconstructs each prefix, and emits ordinary
nested Split/Pack/Ann. An arbitrary scrutinee expression with a plain
result annotation has a constant motive; the explicit `#:motive`
instead provides an actual whole-value binder. The branch is always
checked at the generated dependent result. Even a zero-length pattern
first checks its complete scrutinee type; it does not assume
judgmental equality of an arbitrary Null with null. Empty local pattern
uses an ordinary annotated lambda; top-level empty pattern still checks
the hidden definition.

The no-annotation convenience is deliberately bounded: in a direct
annotated definition a visible Π grouping whose names match the lambda
binders, or a compatible visible nondependent arrow, supplies the
expected result. A visible local `List ...` parameter can supply the
whole List shape. Other contexts need an ordinary result annotation,
and List matching with unknown visible shape needs `(ann value (List ...))`.
A zero-item pattern may also use the visible Null itself. A Pair with
the wrong tail is rejected by stock checking; the syntactic pattern
arity alone is not accepted as typing evidence. Type alias unfolding for
shape inference, arbitrary nested inference and renamed imported schema
patterns are deliberately not claimed.

Local `match-define` is sequencing sugar before a final expression,
lowered to the same single-clause match. One outer pattern gets the
bounded automatic result; subsequent leading patterns may supply
explicit `: Result` and their scrutinee List type if needed. This
example actually checks (see lists.rkt):

```racket
(define (two-bindings [p : (List Word)] [q : (List Word)]) : Word
  (match-define (list x) p)
  (match-define (list y) (ann q (List Word)) : Word)
  x)
```

Top-level `match-define` introduces ordinary checked bindings rather
than inspecting an arbitrary host value. The adapter first emits a
single new hidden typed ordinary global for the scrutinee, then
transparent dependent projection aliases in field order for the pattern
binders. Top-level List patterns need an explicit List annotation
(except zero-length Null); the bound type/proof can depend upon earlier
projections. A top-level ignored field does not add a binding. A zero
pattern has no exports but still checks the hidden declaration. An
opaque mathematical input remains opaque under these aliases, so a
proof cannot extract its unknown type as Word. The actual exported
functions and top-level aliases can be renamed and imported through
the current checked module closure.

Each supplied result and generated field type is still checked by the
ordinary frozen checker. Internal scope-aware syntax substitution
does not authorize a new equation, and no trusted host metadata is
attached to grant mathematical validity. No record η, UIP, opacity
reveal or new equality law.

### Typed Racket-style inline annotations

The following two forms lower to the same annotated lambda; the
prototype emits ordinary declarations before elaboration:

```racket
(: id (Π ([A : U] [x : A]) A))
(define (id A x) x)
(define (id-inline [A : U] [x : A]) : A x)
```

A standalone test reads the generated source trace, elaborates with
the stock checker, and compares the last two **exact scoped core types
and lambda bodies** (not just a normal form). Dependent field order
and forward-reference rejection remain the same. Inline
`define-opaque` follows the same checked opacity rule, and its attempted
judgmental reduction is rejected. No general unannotated type inference,
default currying arities, or pattern failure semantics is added.

## Verification

The runner instantiates modules, not just compiles macros:

```sh
python3 research/experiments/base-surface-next/check.py "$PWD"
```

Optional separate #55 and #58 research checkouts independently recheck
**every positive serialized closure** at 100M budget, comparing exact
stock erasure (aggregate ordered signature recheck):

```sh
PREPIE_EVIDENCE_CHECK=/path/to/55/research/experiments/checked-core/evidence/file-check.rkt \
PREPIE_PRECISE_CHECK=/path/to/58/research/experiments/checked-core/sharing/compare.rkt \
python3 research/experiments/base-surface-next/check.py "$PWD"
```

The inherited trace serializer maps every uninterned name by identity
without merging printed spellings, after actual stock checking. It
emits ordinary declarations for the fully checked dependency closure.
Independent checkers re-read these ordinary forms (no surface macro,
host property, or generated claim is trusted). This does not claim
native module identity persistence or a sandbox around arbitrary Racket
host code.

Nine positive modules and 31 expected negative modules cover:
first-class/dependent/partial constructor and selectors; explicit and
bounded automatic motives; nested dependent large Π; local and top-level
irrefutable bindings and ignored slots; opaque pattern aliases; checked
cross-module import/rename; inline exact scoped comparison; surface
and mathematical negative boundaries. The runner requires a source
file, line and column in each negative diagnostic and does not accept
budget exhaustion as a type error.

The existing nontrivial ctp one-object noncommutative endomorphism
fixture and renamed-module client were migrated to the new surface,
including opposite composition, pointwise laws, nonidentity naturality,
and five-field dependent proof reuse with ordinary generated selectors
and match. The example is an acceptance test, not a special ctp
elaboration rule.

No production migration: legacy `Record`, `make-record`, `get`,
`with-record` remain in this copy as alternative spellings, but the
old record declaration syntax without explicit type-name is rejected.
Legacy two-field `split-record` still explicitly rejects the old
last-field interpretation. The formal old collection and all research
baselines remain intact. Future decisions: schema cross-module
interface, complete expected-type-directed elaboration, richer
irrefutable nesting and nominal Struct. No Storage or new kernel
mathematics.
