# Source-once replay for the finite selector

Isolation for [#26](https://github.com/NoahStoryM/pre-pie/issues/26).
The source is the existing [Pre-Pie classifier](../executable/classifier.pp)
from #25: entry classify (and its swap-select helper), checked against
Spec by the opaque theorem correct. [lower.rkt](lower.rkt) reuses the
public checked Pre-Pie reader and normalizer. It checks the named entry
against literal carrier types, then rechecks the named certificate
against Π(x:Select).Spec(x,entry(x)). It does not use a raw host eval,
source result table, the historical direct variant, or the proof body
to pick target instructions. The approved specification remains a
caller/interface obligation: a proof of a different, vacuous predicate
does not certify the intended classifier.

## Contract of this fragment

The admitted inputs are **only** the two designated projections
input0 and input1 (or source terms definitionally equal to them).
Encode them as internal Boolean false and true respectively. At output
the two alpha-equivalent closed projections of Word associate to
machine i32 0 and 1. The emitted module exports two zero-argument i32
wrappers, not arbitrary unvalidated host words or higher-order inputs.
There is no claim that every inhabitant of the typed Church carrier is
one of the two projections.

After checked normalization of the open source function, admit its
lambda body only if it is a projection of a local two-argument label,
or an application ((x e0) e1) of the single selector input to two
recursively admitted bodies. Target code is 0/1 for the projections
and (if bit lower(e1) lower(e0)) for the application. Canonical names
are taken from the checked printer; the matcher distinguishes the
outer binder and each local projection binder.

**Paper reasoning for this grammar:** after substituting the designated
projection, two β steps in an application select e0 or e1. The Boolean
branch in the target selects the corresponding lowered branch. Induct
on that branch, with each leaf related by the output encoding.
No time, evaluation trace, memory, Trap, divergence or ownership
observations are claimed for wider programs. The two languages' bare
source-to-IR and IR-to-Wasm implementations are still empirical in this
experiment: this argument is not a mechanized implementation simulation.

The certificate disappears because it is a separately checked law about
the retained term, not because all propositions or all Id inhabitants
can be erased. A residual J forcing an opaque proof or a split on
opaque rec is rejected even if the entry and its law typecheck.
Typed constructs that have already reduced away in the pure Pre-Pie
normal form are not rejected merely by spelling. The program also
rejects a stale/mismatched certificate or wrong literal carrier.

## Reproduction and checks

Checked on Pre-Pie 45977caad8e3a7d1859b91c0b7e47b740dd8c2a8 and frozen
PreRacket 865d51b009e3684ec08ca397a79ed661f85f5a07, Racket CS 9.3 and
WABT 1.0.36. Configure PLTCOLLECTS with a fresh symlink pre-racket to
the pinned PreRacket checkout's pkgs/pre-racket-lib
([prior frozen-target instructions](../executable/README.md)).
Put the Racket and WABT binaries on PATH. From the Pre-Pie checkout:

    out=$(mktemp -d)
    racket research/experiments/shared/run.rkt "$out"
    raco test research/experiments/shared/erasure-probes.rkt

The script exports actual generated PreRacket source files plus WAT and
Wasm. For the original it emits (if bit 0 1). Changing the source
algorithm to the checked nested-selector mutation emits
(if bit 1 (if bit 1 0)) and changes the result to (0,1). The mutation
has its own exact certificate and separate proofs for its two
represented rows; its row spec is not asserted for arbitrary Select.
The hand-written arithmetic reference computes (1,0) independently and
is not read by the lowerer. Source normalization, Path A, and WABT
execution with optimization off and on each match the literal
independent expectations. Generated .rkt files can run separately;
the tested CLI WAT agrees with the API's optimized output.

The next step is to pin a tiny retained typed IR/ABI adaptor and prove
simulation against a named pure grammar. Keep the resource
counterexamples separate until the relation includes effects and owners.
