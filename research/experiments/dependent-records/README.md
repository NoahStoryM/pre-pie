# Dependent record surface over stock Pre-Pie

```sh
raco test research/experiments/dependent-records/check.rkt
racket research/experiments/dependent-records/check.rkt
```

The input `ctp-records.pp` declares named, ordered fields. For example:

```racket
(record Category
  ([Ob : U]
   [Arr : (-> Ob Ob U)]
   ...))
(get Category Cdemo Arr)
```

The scoped datum adapter replaces record forms with ordinary Sigma, checked
pack and annotated projections. Nonempty telescopes use their last field
as the tail type, so the final projection is the appropriate cdr chain.
A parameterized template is expanded and checked at each used instantiation.
The adapter has a deliberately restricted input grammar; it is not a
general Racket macro expander or #lang. It checks lexical names at
declaration, rejects unused parameters rather than discarding arguments,
and leaves type formation to the stock checker at use. It does not yet
provide named pattern syntax. A closed record instance
makes no nominal identity or equality assertions. The reader and handwritten
fixtures do not authorize arbitrary external macros.

The bridge reuses the checked Setoid, category and functor laws from #37.
It adds ten checked declarations; the nontrivial Hom route maps (a,b) to
(b,b), and the derived diagonal is definitionally the same function as the
old generic instance. The user-facing accessors eliminate positional cdr
chains, but the bridge still passes named fields explicitly to the old
theorems; it has no new endpoint inference and does not duplicate their
proofs. The 100-million-step replay budget is deliberately explicit:
repeated normalization of projected large signatures exhausts the stock
one-million default. This is an engineering cost, not a universe theorem.
