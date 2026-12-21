# Truncation interface experiment

Isolation for [#22](https://github.com/NoahStoryM/pre-pie/issues/22).
The source [trunc-interface.pp](trunc-interface.pp) uses no new core
primitive, postulate, unchecked global, or module system. T, box, sq
and rec are ordinary local parameters. The fixture checks **what clients
can prove from their types**; it does not construct a uniform
implementation for those parameters. The visible ordinary declaration
named Prop is the small predicate IsProp, not a language sort.
Likewise Set means IsSet, not evidence that Word is a set.

From the repository root, using Racket CS 9.3:

    racket main.rkt research/experiments/truncation/trunc-interface.pp
    raco test research/experiments/truncation/check.rkt

## What is exercised

- Dependent elimination into small proposition fibers. For input z,
  synthesize a branch at P(z) by transporting f(a) along
  sq(box(a),z), then use nondependent rec. The β proof is h(box(a))
  at the two endpoints, not a new rewrite.
- RefineT stores x with **truncated** evidence; its inclusion projects
  x and reduces on a constructed pair. Exists truncates the entire
  pair and offers no such projection.
- Img packages each label with a mere fiber. Factor computes by
  ordinary pair β. Cover certifies mere surjectivity; it is not a
  section. The identity of two image elements can be lifted from the
  common label using ref-path.
- Output at a label is a pair of a candidate value and mere evidence
  from compatible source data. output-eq uses two nested proposition
  eliminations into Id(C,z,z′), with **local** IsSet(C) and the
  function's respectfulness. This makes Output itself a proposition.
  Its first projection gives a unique output, not a raw representative.
  descend-beta and descend-unique are pointwise proofs with no funext,
  no selection and no global proof irrelevance.
- The concrete Endo singleton makes the distinction visible:
  example-proof is accepted, but example-stuck stays neutral after
  abstract rec rather than converting to identity-word. Unlawful raw
  extraction, fabricated propositionhood, a U target and refl used as
  the missing judgmental β are rejected.

## Writing cost and what can be shortened

There are 39 ordinary declarations. In this deliberately explicit
fixture, 23 signatures repeat the T parameter and seven repeat all
four operation binders. The repeated path proofs are already shared
as ordinary definitions (sym, trans, move, sub-path, ind, ref-path).
Call sites can use these libraries instead of writing repeated J's.
A large checked Σ interface could carry the four parameters together;
it cannot be disguised as an ordinary code in U. Future hygienic
notation could shorten telescopes and projection paths without
changing semantics. An elaborator can infer endpoints and some
transport arguments when determined by checked types. It must still
check propositionhood, IsSet evidence, respectfulness and layout
obligations; no inference convention should invent them or make
abstract rec reduce.

This is a working proof/interface experiment, not an execution or
extraction trial. See [proof and execution](../../proof-and-execution.md)
for the separate runtime boundary and remaining design decision.
