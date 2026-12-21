# Two represented inputs, three ways to present one answer

Isolation for [#24](https://github.com/NoahStoryM/pre-pie/issues/24).
The [Pre-Pie fixture](classifier.pp) and [checks](check.rkt) run on
eecc4c17e3236a3bb01a1352daacc2abf7d71a04. No Kernel changes.

| Designated input | Observation as bits | Direct result | Via unique existence | Retained code plus proof |
| --- | --- | --- | --- | --- |
| Left selector | 0 | right selector (1) | Id to right, neutral under abstract rec | right (1) |
| Right selector | 1 | left selector (0) | Id to left, neutral under abstract rec | left (0) |

Only these two designated closed inputs are represented as bits. The
fixture does not assert that every inhabitant of the Church selector
type is one of them. Spec relates a result y to the reference
x(tag1,tag0) by Id. The independent two-row expected table fixes what
the model is meant to represent; the proof is against this explicit
Spec, not a completeness or abstraction theorem about arbitrary selectors.

1. **Direct:** one ordinary definition applies the selector with
   swapped branch labels. It reduces to the expected closed lambdas.
2. **Unique existence:** Answer(x)=Σ(y:Label).Spec(x,y) is contractible
   by split and based J. The illustrative witness is deliberately
   built from the direct algorithm. The separate client receives only
   an abstract truncated Answer and rec; it does not inspect the box,
   choose a representative or call direct to compute its return value.
   At even a visibly boxed witness the client's projection normalizes
   to a neutral split over rec, while the second projection proves
   Spec. This tests the cost of losing computational access through
   an interface, not a proof of existence independent of all algorithms.
3. **Retained and certified:** the algorithm composes a selector swap
   with ordinary application. An independently checked, sealed
   correctness term validates Spec by conversion. The algorithm does
   not inspect that proof. Projecting the certified pair reduces to the
   same result without reducing the proof. In the negative control,
   forcing correct as the scrutinee of J stays neutral even in a closed
   term of the same Label type; there is still an Id to the expected
   answer and refl fails. A sealed proof is therefore not itself a
   problem: relevant dependence on it is.

Burden in this fixture: the direct body is one line; the retained
variant adds a helper and one dependent theorem, checked by a reflexive
proof. The logical variant writes the singleton path lemma, uniqueness,
an explicit inherited interface and the conditional recovery/correctness
functions. Ordinary lemmas share this work; notation could compress it,
but cannot invent an executable implementation for rec. Counts: 31
ordinary declarations including demonstrations, not all essential API.

## Machine contrast (hand-written, not extracted)

[frozen-pre-racket.rkt](frozen-pre-racket.rkt) explicitly interprets only
the designated input table as Boolean false/true, returning i32 1/0
through zero-argument wrappers. It compares the bare runtime function
with the same function plus a checked dependent refinement for the result.
Path A returns (1,0) for both. With Wasm optimization off and on, bare
and certified WAT and Wasm bytes match **within each mode**; validated
Wasm produces the same outputs. This checks erasure of that particular
static refinement and agreement of two directly observed cases. The
runtime code is hand-written, not an extraction of the Pre-Pie theorem.
The Pre-Pie and PreRacket certificates are separately checked; neither
kernel has a bridge theorem about the other. No claim on general Church
values, changed ABI, proof-dependent casts, effects, or ownership.

Reproduce from the Pre-Pie checkout with Racket CS 9.3 and WABT 1.0.36:

    racket main.rkt research/experiments/executable/classifier.pp
    raco test research/experiments/executable/check.rkt
    # With FROZEN set to a checkout at the exact PreRacket research commit:
    git -C "$FROZEN" rev-parse HEAD
    # expected 865d51b009e3684ec08ca397a79ed661f85f5a07
    work=$(mktemp -d)
    mkdir "$work/collects"
    ln -s "$FROZEN/pkgs/pre-racket-lib" "$work/collects/pre-racket"
    PLTCOLLECTS="$work/collects:"       racket research/experiments/executable/frozen-pre-racket.rkt "$work"

The script checks Path A, assembly, validation, byte equality and Wasm
outputs, and errors on a mismatch. No changes to either frozen compiler.
