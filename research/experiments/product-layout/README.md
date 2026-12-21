# Product trees and ordered machine slots

Isolation for [#28](https://github.com/NoahStoryM/pre-pie/issues/28),
following #26 and #27. [layout.pp](layout.pp) is the source of the
algorithms. [lower.rkt](lower.rkt) checks each named Pre-Pie export and
its pointwise certificate at the **requested source types** before
symbolic interpretation of the normal form. It does not lower
reference witnesses or the handwritten positional test oracle.
No production compiler change.

## Scope and representation

The accepted small type tree has opaque Word leaves, the particular
derived singleton Null, and nondependent binary products. Word inputs
are related abstractly to retained i32 payloads; this fragment has no
Word arithmetic, no general encoder for arbitrary Word syntax, and
no reinterpretation of nominal types based on their layout. At a pair
concatenate left-to-right leaf slots. The checked Null type is
recognized structurally as the singleton total path space of the
identity on Word. Its canonical constructor is admitted; unknown
computations of that type are not silently deleted. A supplied abstract
Null input contributes no slots in this pure represented domain; that
is not proof that an arbitrary computation producing it can be erased.

The symbolic interpreter retains the complete value tree, with distinct
word leaves, null leaves and recursive products. It verifies ordered
shape at each typed boundary and visits both fields even when one has
zero slots. For a well-typed supported open normal form, the structural
argument is: a variable looks up its related symbolic subtree;
construction pairs its related fields; a split interprets its
scrutinee once, binds the two subtrees and evaluates its branch under
the extended environment. Recursively walking the result yields its
ordered positional map. This is an argument for this pure structural
fragment, not a correctness theorem for the full source normalizer or
either implementation backend. Dependent layouts, function values as
retained data, opaque residual J/rec, effects and owners are outside it.

## Results

| Source operation | Slot map (0-based) | Representative result |
| --- | --- | --- |
| Swap Word × (Word × Word) | 1,2,0 | 11,22,33 → 22,33,11 |
| Associate with a nested Null | 0,1,2 | 13,27,55 → 13,27,55 |
| Left/right unitor, both directions | 0 | original word |
| Null identity | no slots | no ABI results |
| Modified source permutation | 2,1,0 | 11,22,33 → 33,22,11 |

The source checks swap/unswap, both associator directions, both unitor
inverse laws and Null contraction using pointwise Id. It does not
equip Σ with judgmental η. In particular swap and its pointwise
specification do not convert, and equal-width input/output trees do
not become interchangeable. The amended source yields a different
permutation; the old certificate is refused. A retained opaque Null
or J is refused even if the total result width is zero. The extra
test refuses a stuck zero-width subtree beside a retained word.

The runner emits nested PreRacket List values **internally** and
public flat i32/Values wrappers, including the zero-result channel.
It also runs a separate flat positional ABI reference from independent
slot expectations. Values is a channel, not a synonym for the
target tensor, and the internal empty product is not logical absence
of a returned value. Nested and flat results agree in Path A and
WABT Wasm with optimization off/on. At opt-on, nested and flat
artifacts are byte-identical for all tested cases. At opt-off they
are byte-identical only for the zero-to-zero case; the other wrappers
can still contain mechanical locals/copies. Optimized associator and
unitor bodies return input slots in order; no extra structural
reordering compared with the flat ABI. The swap body orders
local.get instructions by its actual permutation. None of this
proves zero instructions, host marshaling cost, or zero overhead
for arbitrary compiler surfaces.

## Replay

With Racket CS 9.3, WABT 1.0.36, and a collection link
pre-racket→frozen-PreRacket/pkgs/pre-racket-lib at
865d51b009e3684ec08ca397a79ed661f85f5a07 in PLTCOLLECTS:

    racket main.rkt research/experiments/product-layout/layout.pp
    raco test research/experiments/product-layout/check.rkt
    racket research/experiments/product-layout/run.rkt /tmp/product-layout-replay

The runner writes inspectable nested and flat .rkt, WAT and Wasm
artifacts. Only documented scalar public ABI entries are exposed.
[Structure and ownership note](../../product-structure-and-layout.md).
