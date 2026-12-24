# Null-terminated telescopes as structural records (isolated prototype)

This is a separate `#lang pre-pie` collection, not a replacement for the
existing experimental surface or the production Kernel. It copies the #56
surface adapter and uses the unchanged stock `private/check.rkt`,
`private/core.rkt`, and `private/normalize.rkt`. It makes no new
mathematical assumptions, and does not define nominal/generative Struct.

## Short executable example

Use the alternate collection path, rather than the existing
`research/experiments/pre-pie-surface` path:

```sh
export PLTCOLLECTS="$PWD/research/experiments/null-record-surface:"
racket research/experiments/null-record-surface/examples/quickstart.rkt
```

```racket
#lang pre-pie
(record Marked
  ([A : U]
   [x : A]
   [proof : (Id A x x)]))

(: Self (-> (Record Marked) U))
(define (Self p)
  (Id (get Marked p A) (get Marked p x) (get Marked p x)))
(: certificate (Pi ([p : (Record Marked)]) (Self p)))
(define (certificate p)
  (with-record Marked p ([proof witness] [A T] [x n])
    witness))
```

This actually checks the entire named record, independent of the order of
its supplied labels. A user writes neither nested split expressions nor a
motive. The record's shape is

```racket
(Sigma ([A : U] [x : A] [proof : (Id A x x)]) Null)
```

and the constructor is an annotated nest of packs ending in `null`.
The selector of **every** field is a car after the corresponding number
of cdr projections. There is no special case for the last field. The
zero-field record is precisely Null, not a separate type. The one-field
record is `Pair T Null`, **not** T. The empty `(Sigma () R)` and
`(Pi () R)` both expand to R before stock elaboration. The stock .pp
reader still rejects raw empty binder groups; the prototype does not change it.

## The binding and checking boundary

Racket syntax objects and its macro scopes remain the source binding
mechanism. Record field labels are metadata local to a schema; field value
binders are ordinary hygienic names freshened by the adapter. Construction
reorders labels to the declared telescope; the dependent field types are
compiled in the telescope's prefix scope. An unused schema is still formed
and checked via the existing identity witness. No host metadata can
substitute for the stock checker.

`with-record Schema expression ([label binder] ...) : Result body`
is an ordinary annotated-result binder (the colon is a literal). It constructs
nested split motives by abstracting the **resolved identifier** of the
scrutinee in the already-scoped expected result type and reconstructing
the prefix with Pack; the annotations are ordinary stock Ann syntax.
For a non-identifier expression the motive is constant, and the stock
checker determines whether it is valid. There is no arbitrary expression
rewriting or η assumption. For an empty telescope an annotated
lambda ignores the checked Null argument, with no special elimination rule.

The short spelling without colon works only in the outer body of a direct
annotated declaration: visible Pi binders must match the actual lambda
binders, or a visible nondependent arrow must supply the exact number of
arguments (and the codomain must not mention a same-spelled binder).
A non-lambda definition inherits the visible declared result. Else the
caller supplies the ordinary `: Result` annotation. This is a bounded
elaboration experiment, **not** general bidirectional motive inference
for arbitrary type aliases, nested/macro-generated implicit forms, or
arbitrary partial telescope application. Large dependent result types are
permitted without forming a U-valued motive function, as tested by the
actual dependent Σ and Π targets in `hygiene.rkt`, with an automatic visible
nested-Pi case in `large-auto.rkt`. An explicitly annotated
outer partial function can use the latter; the bounded inference adapter
does not automatically peel a partial telescope.

The legacy `split-record` has a different two-field representation.
It explicitly refuses in the Null-tail collection rather than silently
changing its meaning. The new `with-record` uses all arities uniformly.
Nested or partial label patterns and exporting record schemas across Racket
modules remain future work; checked mathematical type aliases, operations
and proofs may be exported/reimported. As in the old surface, ordinary
Racket modules are not a sandbox for arbitrary host code.

## Null and representation equality

The small public Null/null bindings are **ordinary transparent checked
prelude definitions**, the same singleton idea as product-layout:

```text
Anchor = Word -> Word
anchor = lambda (x) x
Null   = Sigma ([f : Anchor]) (Id Anchor anchor f)
null   = pack anchor refl
```

The prelude uses the already-existing check-only internal Refl introduction,
not a new public primitive; existing public first-class small-carrier
`refl` is unchanged. The center does not require a closed inhabitant of Word.

`laws.rkt` proves contraction with split/J, proves that the chosen record
is definitionally the explicit Null-ended Σ telescope, and checks both
directions of the ordinary Word ↔ one-field record equivalence. The
Word roundtrip is judgmental; the open record roundtrip is propositional
using contraction. Neither Null's arbitrary inhabitant nor the neutral
record re-packing is definitionally equal by fiat. Negative examples reject
refl on a neutral Null, refl for a neutral repack, and using a one-field
record as Word. The terminal witness can matter in dependent result types;
it is not proven judgmentally erasable. No resource/ABI erasure claim is made.

Naming fields does not create a nominal type identity: two separately
declared schemas with the same ordered field types definitionally equal
under corresponding binders are structurally convertible,
as `examples/modules/client.rkt` tests through a renamed import.
Large records (e.g. with a field A : U) remain large; no U : U.
For fixed-length heterogeneous lists use nondependent Pair ending in Null;
the dependency-aware list uses Σ ending in Null. An ordinary Racket helper
module [list-syntax.rkt](examples/list-syntax.rkt) supplies variadic
`(List A ...)` and `(tuple x ...)` as recursive `syntax-rules` macros, **not**
a new parser special form. The helper's base cases reference the actual
definition-site Null/null bindings, so caller shadowing does not affect
the terminal. `laws.rkt` checks zero/one/multiple fields and a beta example,
using `(require "list-syntax.rkt")`. There is no globally installed List
primitive or automatic Base export. This construction does not define an
inductive variable-length List.

## Validation and scope

Run all modules with actual instantiation (not just macro expansion):

```sh
python3 research/experiments/null-record-surface/check.py "$PWD"
```

Optional independent recheck uses the pinned #55 prototype in a **separate**
checkout (or the same tree if combined locally, not merged to production):

```sh
PREPIE_EVIDENCE_CHECK=/path/to/55/research/experiments/checked-core/evidence/file-check.rkt \
python3 research/experiments/null-record-surface/check.py "$PWD"
```

The adapter's optional `PREPIE_PRINT_EXPANSION=1` trace prints the entire
**already stock-checked** declaration closure after each module
instantiation. It serializes uninterned names consistently by identity
(not their printed spellings), avoiding interned-name collisions.
The runner takes the last closure and passes ordinary .pp forms through
the independent #55 evidence producer/rechecker and exact stock-erasure
comparison, at 100M normalization ticks. This is an independent replay of
ordinary syntax with renamed names, **not** persistence of native Racket
module identity or a general proof of all macro expansions.

Eight positives (one independently supplied by the mathematical reviewer): empty/single/multi, zero grouping, explicit shape and unit
laws, dependent small/large results, field ordering, macro hygiene,
module rename and structural identity, original noncommutative ctp
example and its module client. The ctp fixture also extracts a five-field
associativity proof through the generated dependent binder and reuses it
for the noncommutative opposite category. Thirteen negatives distinguish
surface/label failures from actual mathematics: large-as-U, missing
judgmental η, wrong dependent field result, incompatible representation.
Budget exhaustion is not accepted as expected rejection.

The exact same original ctp fixture (without the added `with-record`
consumer) is compared with last-field versus Null-tail representation:

```sh
python3 research/experiments/null-record-surface/profile.py "$PWD"
```

The script adds a trace-only hook to a **disposable copy of the legacy
surface**, replays both complete serialized closures using the same
unchanged stock checker, and binary-searches exact budget thresholds.

| Variant | Checked declarations (including prelude) | Trace bytes | Minimum stock ticks |
|---|---:|---:|---:|
| Last field terminates | 37 | 17,321 | 30,900 |
| Null terminates | 39 | 18,033 | 31,325 |

Additional declarations are the checked Null/null prelude. 425 extra ticks
(~1.38%) are this finite same-source workload only; two entire closure
replays observed CPU/wall 10ms and 6ms respectively, too small and
load-dependent to interpret as speedup. Null-tail uniformity is a user-facing
structural decision, not a general optimization. Larger dependent-record
workloads, representation-specific checked-evidence DAG sharing and general
normalization strategy remain separate studies.

The original surface is not migrated in place; formal semantics, #55/#56
drafts, previous source and catalogue remain unchanged. Recommend evaluating
this syntax and both representations before deciding any migration.
