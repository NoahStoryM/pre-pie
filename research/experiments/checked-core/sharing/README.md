# Precise evidence placement and scope-preserving sharing (isolated)

Based on #55 (`03cf0e08`), its conservative evidence exporter, #53's independent
core checker, and the frozen mathematical implementation. No change to the
Kernel, verifier rules, legacy exporter, parser, or mathematical semantics.
ctp remains a test suite, not the architecture.

## Small abstraction barrier

```text
source -> conservative exporter (#55)
       -> precise evidence projection (untrusted; this experiment)
       -> independent verify-signature (#53, unmodified)
       -> checked core (Ann erased)
```

The new path is deliberately a pure syntax transformation. At any fixed
syntactic node there are three modes, corresponding to the verifier's
ordinary judgments:

- **form** a type: recurse into Pi/Sigma domains and ranges and the Id
  carrier; the endpoints are checked.
- **check** against a supplied type: peel Ann; recursively check the
  introductions Lam, Pack, Refl. Other forms require synthesis.
- **infer** a type: retain Ann only if the underlying term is a
  checking-only introduction (Lam, Pack, Refl); recurse into the body in
  checking mode and the witness type in formation mode. A normal
  synthesizing term (variable, global, application, split, J, etc.) can
  instead synthesize directly. The operator of application and scrutinee
  of split/J require synthesis; operands/branches are checked; motives
  are formed.

There are two isolated variants: `--check-only` strips Ann only where an
expected type exists; the default additionally removes redundant Ann on
syntactically synthesizing expressions. The conservative exporter is itself
unchanged: witness insertion followed by projection is the simplest experiment
that isolates the effect. This does not determine the final IR or require
a particular producer/checker implementation architecture.

Projection is binder-preserving. It does not modify any variable index,
binder arity, global identity, declaration ordering, or opacity; it performs
no substitution or normalization. A memo table per mode shares immutable
projected structure by raw node identity. Tables are local to each projection
call; they cache **only syntax**, not a typing or equality judgment. Returning
the same transformed node under another surrounding scope is valid for this
context-free traversal; each use still receives its actual context in the
independent checker. No memoization by printed name or broad semantic type
identity is used. Distinct declarations and opaque seals cannot collapse.

**This projection is not an input validator.** Removing a redundant annotation
also removes the claim it would have made. The resulting witness, not the
discarded claim, must independently be checked. The experiment accepts
ordinary #55 producer output as its candidate input; the checker does
not trust the producer, projector or its cache. The experiment is not a
security sandbox or proof of a projection theorem. A concrete ordinary test
makes the distinction: raw `Ann(Word,Word)` is rejected as an invalid
ascription, the projection may drop that assertion leaving the valid
`Word : U`, and the source producer still rejects
`(: bad U) (define bad (ann Word Word))` before projection. Therefore the
boundary is independently typed *output*, not validation of discarded
source assertions. The unchanged verifier's accepted mathematical judgment
is about exactly the projected witness. It proves neither validity of
discarded annotations nor fidelity of source elaboration; the old-source
differential test is empirical evidence for fidelity over the tested cases,
not an elaborator correctness proof. Retain source qualification/checking
in the producer.

## Why not just erase all evidence?

The following unchanged source illustrates a genuinely necessary witness.

```racket
(: idw (-> Word Word))
(define idw
  ((ann (lambda (A x) x)
         (Pi ([A : U] [x : A]) A))
   Word))
```

After projection:

```text
App(Ann(Lam(Lam(Var 0)), Pi(Univ, Pi(Var 0, Var 1))), Word)
```

The operator must synthesize; an unannotated lambda cannot. The inner
lambda is checked using the outer Pi and needs no evidence of its own.
Independent verification accepts the projected version and erases it to
`App(Lam(Lam(Var 0)), Word)`, exactly stock. Removing the remaining
witness fails in the unchanged verifier. This is checked in `smoke.rkt`.

The earlier Terra Refl/Sigma counterexamples remain regression inputs;
after precise projection these particular declarations need zero Ann.
The conservative producer must still transport correct evidence through
dependent substitution (the #55 fix remains); projection is not a reason
to drop that responsibility prematurely.

## Validation

From the root of the #55-based research branch with Racket 9.3:

```sh
d=research/experiments/checked-core/sharing
sh "$d/run-regression.sh"
racket "$d/assembled.rkt"
racket "$d/assembled.rkt" --check-only  # expected record budget HOLD
racket "$d/record-prefix.rkt"
racket "$d/threshold.rkt"              # optional fixed-budget binary search
```

`compare.rkt --budget 100000000 --no-prefix-rechecks --compare-coarse FILE`
can be applied to an independently assembled source unit. For #54, assemble
the source exactly as its `research/experiments/ctp-constructors/check.rkt`
did at `6be253f5`; no duplication of that test source in this experiment.

The regression harness checks stock source, coarse export, independent
verification of projected evidence, exact stock/coarse/projected core
and type erasure, including opaque RHS before sealing and consistent
declaration-order renaming of separately generated global IDs. On small
ordinary files it additionally checks individual declarations against their
verified prefix, comparing the independent verifier's exact returned core.
On large assembled units it performs aggregate independent signature
verification and full per-declaration exact producer erasure comparison.

33 smoke tests include open ΠΣId / J / dependent split; the very same immutable
node in check and infer position; the same lambda object used under two
distinct expected contexts, with valid and invalid second field; even when
syntax sharing occurs, the independent verifier rejects the ill-typed
second field; two opaque identities with the same diagnostic name remain
distinct; necessary explicit Ann and missing-evidence rejection.

| Ordinary or assembled acceptance unit | Declarations | Coarse #55 verifier | Precise verifier | Exact stock/coarse/precise erasure |
|---|---:|---|---|---|
| 10 ordinary source units from #55 | 279 | pass | pass | yes |
| Three Terra independent fixtures | 6 | pass | pass | yes |
| executable + shared/variants | 43 | pass | pass | yes |
| product-layout + open-composition/stages | 54 | pass | pass | yes |
| ctp/category + expanded dependent-records | 53 | 100M no judgment | **pass** | yes |
| #54 complete separate 103 declarations | 103 | 100M no judgment | **pass** | yes |

The 97 assembled declarations include their repeated prefixes; the 53 and
103 units also overlap other tests. The earlier 100M cumulative failing
record prefix at statement 49 (Tdemo) is eliminated: all 53 pass at the
same fixed budget. Exact recheck fuel threshold measured by binary search
for all 53: 31,542,479 no judgment, 31,542,480 pass. Previously stock took
22,063,278 ticks and conservative verification exceeded 100M. No budget increase, extra universe, axioms, or new
formation/typing/definitional-equality rule.

## Performance and limits

Numbers are actual tree occurrences (not machine heap usage or evaluator
steps). The unique node count uses object identity, not semantic equality.

| Fixture | Coarse tree nodes / Ann / distinct objects | Precise tree nodes / Ann / distinct objects |
|---|---:|---:|
| Integrated 53 declarations | 4,181,258 / 45,870 / 1,658,512 | 145,102 / 0 / 76,439 |
| Tdemo declaration | 2,133,551 / 23,135 / 709,841 | 25,143 / 0 / 12,377 |
| #54 103 declarations | 223,107 / 2,379 / 52,528 | 58,272 / 6 / 40,151 |

The check-only variant reduces the integrated record witness to 2,528,543
nodes / 27,161 Ann / 1,260,229 unique objects, but still exhausts 100M.
Only after removing redundant witnesses at synthesizing forms does the
whole record unit verify. The effect is therefore primarily **precision of
witness placement**, rather than mere memoization or deletion of adjacent
duplicate annotations. The final 53-declaration evidence is exactly as
large as its erasure; #54 still contains six retained synthesis witnesses.

Single local observations (milliseconds, not stable benchmarks):

| Fixture | Stock checker | Conservative export | Projection | Precise independent verify |
|---|---:|---:|---:|---:|
| 53 integrated records | 1643 | 7393 | 64 | 2485 |
| #54 103 declarations | 318 | 2059 | 25 | 2987 |

The conservative producer still constructs its large witness tree:
26,570,483 annotation traversal steps for the integrated example, so we
have not removed that upstream cost. The independent verifier still uses
frozen normalization and checks the entire output. No formal completeness
proof for the transformation, no universal performance claim, no durable
serialization or arbitrary #lang module support.

A principled next step, only if approved, is to factor the evidence-producing
traversal into explicit formation/check/infer interfaces so it does **not**
construct witnesses that the independent consumer will erase. Preserve this
projection as a comparison oracle, validate substitutions under all binders,
and recheck resulting witnesses with the unchanged verifier. Any future
memoization of actual judgments must account for exact signature identity,
opacity, local context/telescope, expected type and scope; current structural
sharing gives no authority to reuse those judgments. Keep normalization
research independent of representation decisions.
