# Constructor/projection/inline declaration mathematical baseline

This directory validates mathematical targets of #60 syntax research
without implementing that syntax. User's approved spelling is:

```racket
(record marked ([A : U] [x : A] [proof : (= A x x)])
  #:type-name Marked)
(define (id [A : U] [x : A]) : A x)
```

## Executable frozen core witnesses

- `ordinary.pp` 35 ordinary declarations, stock/coarse/precise exact
  erased type/body comparison and independent prefix verification pass.
  `marked` is an ordinary curried function with Π-domain
  `A : U, x : A, proof : Id A x x`, result the explicit Null-tail
  telescope. Its first-class values partially apply to a type and then
  a value. `marked-A`, `marked-x`, `marked-proof` depend on a shared
  structural package; the latter returns the exact supplied proof,
  including an opaque proof. No proof irrelevance/η.
- `empty` is an ordinary Null value; zero call and lambda grouping are
  surface folds, not a new thunk/application. One is `Pair Word Null`.
- A polymorphic ordinary `pair-cons` and fixed arity `list2` are checked
  and partially applied. A dependent cons is separately expressed with
  explicit family. A variadic syntax macro is not thereby a first-class
  variadic term or an automatically inferred function.
- `scoped-equality.rkt` compares source annotated shorthand versus
  explicitly equivalent λ with corresponding binder renaming, for
  identity and dependent projection. Within one signature the scoped
  core types and bodies are literally equal; so are the emitted evidence
  erasures. This is the desired baseline for the proposed typed inline
  declaration, **not a test of the yet-unimplemented surface spelling**.
- `negative-suffixes.json` checks eight precise ordinary failures:
  large record not U, wrong dependent projection, partial constructor
  not completed package, opaque proof not judgmental refl, pair vs
  Null-tail list not definitionally same, old reserved cons not a
  first-class term, old = unbound, old .pp zero grouping unsupported.
- `ctp-finite.pp` 30 actual ordinary declarations stock/coarse/precise
  exact/prefix pass. Noncommutative one-object endomorphism category:
  partial constructor with fixed identity, finite law bundle and
  dependent accessors, two composition orders of flip and dup reduce
  observably to (x,x) vs (y,y), generic neutral contract law extraction
  both projected and explicitly split. Pointwise laws only, not claimed
  function extensionality. This is a finite validation fixture, not ctp
  port or a reason to enlarge the core.

## Candidate surface acceptance matrix (test after proposal freezes)

The exact match/list pattern grammar is the prototype author's choice.
Tests below say what a chosen grammar must check, rather than imposing syntax.

| ID | Proposed case | Required reading/results |
|---|---|---|
| N1 | `(record marked ... #:type-name Marked)`, use bare Marked in Π signatures | structural large schema, valid as annotation but not value : U |
| N2 | omit #:type-name, same constructor/type name, repeated type-name keyword | reject explicit invalid/missing name; no inferred default |
| N3 | duplicate record constructor or type name; collide with already defined mathematical term/accessor; generated accessor equals own type name | reject namespace collision, no silent rebinding |
| N4 | duplicate field labels, earlier field mentions later field | reject invalid telescope/forward reference |
| N5 | separately declared differently labeled record with same ordered dependent field types, ordinary conversion alias | structural compatibility (not nominal identity); record name itself does not enforce tags |
| C1 | use `marked` as function value against explicit dependent Π; `(marked Word)`, then `(... x)` | partial application with exact dependent result, not only saturation macro |
| C2 | use completed constructor with wrong proof/type, or treat partial application as record | reject ordinary math mismatch |
| C3 | `(marked-A r)`, `(marked-x r)`, `(marked-proof r)` as function values; actual beta, opaque proof preserved | real constructor/accessor definitions; no proof identity conflation |
| C4 | empty record with different explicit type/constructor names; bare empty ctor and `(empty)`; one-field type Pair T Null | zero identity fold, no thunk, no old bare-field coercion |
| C5 | local `marked`, local `marked-x`, local `Marked : U` shadow declared origin | resolve local lexical binding; same spelling no capture |
| E1 | `(= A x y)` vs equivalent Id formation in expanded source | alias only; neither observational equality nor host Racket = |
| E2 | wrong endpoints / neutral reconstructed record refl | reject; no η/proof irrelevance |
| I1 | inline typed id and signed id plus dependent proof function, compare emitted scoped types/body | alpha-renamed exact erasure, not just normal-form equality |
| I2 | typed inline dependent domain refers to later binder, conflicting explicit annotation, duplicate binder | clear rejection; exact diagnostics depend chosen supported grammar |
| L1 | fixed length List zero/one/multi with list constructor syntax | Null/Pair shape and correct order; no indefinite inductive List claim |
| L2 | attempt to alias and partially apply cons vs list | mark pass only if checked actual first-class function; if macro-only, retain explicit limitation. No synthetic partial application claim |
| M1 | record pattern of declared schema on suitable package; bind carrier, value, proof, use correct dependent proof | static irrefutable unpack to checked ordinary terms; no nominal/tag test |
| M2 | pair/list pattern of correct fixed shape, nested if advertised, use freshly bound names, pattern binding shadows outer | hygiene and explicit dependent motive; no implicit runtime failure |
| M3 | record/list pattern wrong shape/length, duplicate binder, wrong field/label | reject; not runtime match failure or inserted coercion |
| M4 | empty pattern on unrelated type | reject; empty pattern still typechecks input against Null |
| M5 | match-define binding at chosen supported scope, later declarations use bound carrier/value/proof | visibility starts after RHS check and respects dependency order; negative forward reference/unknown scope. If only top-level or no local body, distinguish limitation |
| M6 | pattern on opaque record; attempt to equate opaque fields with hidden representation via refl | projections checked, equality not leaked |
| P1 | actual previous #58 finite ctp modules migrated, plus first-class category ctor and dependent law accessors | finite proof checks; noncommuting composition orders maintained |

Candidate runner should instantiate modules, check exact negative diagnostic
(not budget failure), serialize the checked-source closure, run #55
independent file-check + #58 precise compare at same budget, and retain
old/new/core diff (literal comparison modulo fresh identities and alpha
names). A trace of already elaborated declarations is not an independent
proof of faithful native module identity or every surface expansion.

Reproduce frozen source with Racket 9.3, from the repository root.
`EVIDENCE` points to the separate #58 checkout, exact HEAD
`d74fd51844f634db607ad3d5774dedf51ff7db4a`.

```sh
racket "$EVIDENCE/research/experiments/checked-core/sharing/compare.rkt" \
  --budget 100000000 --compare-coarse research/experiments/typed-base-math/ordinary.pp \
  research/experiments/typed-base-math/ctp-finite.pp
racket research/experiments/typed-base-math/scoped-equality.rkt "$EVIDENCE" \
  research/experiments/typed-base-math/ordinary.pp
python3 research/experiments/typed-base-math/check-negative.py "$EVIDENCE"
```

The scoped equality check receives the evidence checkout dynamically so the
two independently stacked research branches remain reproducible without a
specific working-directory name. These targets leave all production and
research base code unchanged; no new mathematical assumption.
