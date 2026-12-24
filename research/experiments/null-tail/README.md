# Uniform finite telescopes and a derived Null (research #57)

The mathematical core has not changed. The raw source and the experimental
Racket surface are distinct entry points. From the repository root, run
`racket research/experiments/null-tail/measure.rkt` (Racket 9.3; it uses the
frozen public main checker and performs repeated bounded checks). The
fixture generator is not a proposed hygienic user macro.

## Mathematical results and boundaries

The existing `examples/identity.pp` defines Null as the total path space
`Σ (x : A). Id A a x` for the closed type A = Word→Word and its chosen
identity function a. Null has a center, a contraction, a dependent eliminator
and the computation at that center. The stock example proves its contraction,
not judgmental unit eta. This experiment additionally checks a genuinely
dependent large target indexed by an arbitrary Null element; its center beta
computation passes using the raw checking-form refl. The experimental
public first-class refl is restricted to small carriers; for example
`(refl U Word)` is not supported by that surface. That restriction must
not be confused with mathematics of large Id.

The proposed zero-binder `(Π () R)` and `(Σ () R)` both mean repeat the
binder zero times, i.e. R, for large or small R. They are not unit types
or thunk introductions. The *empty record* chooses R = the standard small
Null. Existing raw .pp rejects empty Pi/Sigma; the frozen experimental
surface accepts empty Pi, lambda and application, but rejects empty Sigma
and empty record. The isolated proposed surface is tested separately.

For n >= 1 fields, the old record representation terminates in its final
field: n-1 Sigma nodes, and the last value is just the tail (n=1 is the
bare field). Null-tail representation has n Sigma nodes, folds constructor
pack from null, and uniformly projects field i via car of i cdrs. It
also supports n=0. A finite heterogeneous List can use this encoding
without field labels; dependency requires a telescope in which earlier
values bind occurrences in later field types. This is not an unbounded
inductive list, nor is it an implementation of a variadic List surface API.

The representations are not definitionally equal. In the one-field case
A and Pair A Null are related by concrete pack/projection maps;
a neutral arbitrary pair's round trip requires propositional contraction
of its Null component, not refl alone. The script demonstrates both
directions for a dependent three-field Marked schema: split and reconstruct,
and on the new-to-old-to-new round trip use unit-contract plus J to
transport the tail equality to the entire record. These are pointwise Id
proofs, not function equality or an appeal to function extensionality.
Likewise zero fields (Null) and one Null field (Pair Null Null) are not
definitionally equal. Any standard library choice must refer to the same
transparent checked Null definition. Other contractible types need not be
definitionally equal; no erasure/ABI theorem follows.

The typing of every field and the terminal type determines formation:
a record containing A:U remains large despite small Null. Test
`size-and-eta.pp` (appended to identity.pp) demonstrates formation, large
field extraction and beta, empty and single records, pointwise inverses,
and structural same-order label renaming. Incorrect small classification,
opaque unit eta, and null versus one null field fail with exact diagnostics.
Labels are surface metadata; they do not grant nominal identity. Field order
and dependent scoping matter, and a reorder is at most an explicit
appropriate equivalence, not an automatic definitionally equal type.
Nominal Struct and generative modules remain separate research questions.

## Actual frozen entry-point cost comparison

The same mathematical specifications were checked with unchanged
normalizer and same fuel definition. The exact minimum successful budget
is found by binary search with no-judgment below it. Times are local
observations, affected by concurrent work.

| Fixture | Declarations | Old ticks | Null-tail ticks |
|---|---:|---:|---:|
| identity prefix only | 23 | 2191 | 2191 |
| Marked certificate extraction | 26 | 3321 | 4159 |
| Category prefix only | 86 | 1,666,446 | 1,666,446 |
| Same Category law extraction and observed-laws | 90 | 11,822,848 | 12,083,695 |

Marked added costs 1130 vs 1968, and expansion 537 vs 750 characters.
Category added costs 10,156,402 vs 10,417,249 (about 2.57% more), and
expansion 2735 vs 3206 characters. Both Category cases use a nontrivial
existing mixed PathEnd example. Three local timings for old
1260/1148/1316 ms versus new 1364/1412/1529 ms, not a reliable speed ratio.
This is a controlled comparison of the same exposed mathematical law
and proof extraction, **not** equality of the record representations.
It neither proves a general performance theorem nor claims that this
encoding makes normalization cheaper.

Independent width/cost fixtures and ordinary language boundary checks
appear in the companion #57 baseline experiment. User-facing convenience
depends on a sound checked expansion of labels, constructors and motives.
The uniform terminal may reduce surface special cases while increasing
core representation; decide using the Base experience, not ctp alone.
Do not change previously exported record meanings silently. Keep frozen
core, previous releases and historical comparisons.
