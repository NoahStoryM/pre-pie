# Normalization baseline before the surface pilot

Research for #40, using the stock checker on the frozen #39 merge
`db12e723d4e56a4ffa3c2efce0310b69c0b42222` and Racket CS 9.3.
Count the checker's metered visitors, not machine instructions or proof size.
Low-budget exhaustion is explicitly **no judgment**, not rejection.

## Stock baseline

The standalone 43-declaration ctp library takes 860,124 budget ticks;
the 53-declaration integration with #39 records takes 22,063,278.
Both exact thresholds were checked against the ordinary public entry.
Five warm repetitions on the experiment host give median process CPU
around 62 ms versus 1,071 ms; this is not a controlled machine-independent
speed claim. Tdemo and NamedDiagonal account for 9,760,931 and 9,661,346
ticks, together about 88% of the integrated workload. This measures the
whole checking path, not only returned normal forms.

A synthetic dependent-record probe repeated the same last-field projection
12 times at widths 3/6/9. Direct transparent: 3,188 / 10,406 / 20,900
ticks. Direct opaque scrutinee: 2,852 / 9,638 / 19,700. Factoring the typed
projection into transparent declarations: 996 / 2,103 / 3,516; with an
opaque scrutinee: 632 / 1,271 / 2,216. At only one width-9 use, factoring
can slightly increase cost. Keeping much of the overhead after delta
unfolding is blocked isolates repeated type/motive/conversion work;
this does not mean opacity can be inserted invisibly into an API.

## Counterfactuals and recommendation

The stock checker already demands WHNF to see type constructors and
eliminators, but its conversion test fully normalizes both sides.
An in-memory A/B kept the checker frozen on disk. With a syntactic identity
test before full normalization, integrated ticks fell to 4,021,262;
median CPU in the three-run variant experiment was roughly 298 ms
versus 996 ms for its own stock control. A WHNF-recursive conversion
prototype with the same identity test used 4,045,603 ticks (~280 ms).
A zero-shift shortcut alone used 20,707,675 ticks (~971 ms); combined
with the WHNF approach 3,902,414 (~266 ms). Different variants meter
different work, especially if host `equal?` traverses a large tree.
None reaches the current one-million budget on this workload. A change in
meter consumption at fixed fuel does not itself establish a semantic
difference or equivalence; compare accepted judgments at adequate fuel and
exceptions separately.

Prefer a small scoped trial of identical-term conversion and make work
accounting explicit, then reduce repeated surface annotations using checked
named operations. Demand-driven structural comparison is worth revisiting
if measured hard cases remain. Do not switch to NbE on this dataset
alone. A future NbE or delayed-substitution prototype must handle neutral
terms under binders, based J and split motives at their correct binder
depths, and reify without adding eta or equality of proofs. Environment
sharing/caches must key on actual checked identity, reveal signature/view,
and relevant substitutions, not surface names or pretty-printed terms.
Never share across independent seals, leak an opaque delta reduction, or
cache a budget exhaustion as a mathematical result. Separately measure
memory, GC and time, review cold and warm paths, and preserve a hostile
large-term work bound. Likewise reuse checked module interfaces only with
a versioned validation policy, not arbitrary host-provided summaries.

The preferred **metered** equality-first variant visits one tick per
syntactic comparison node, compares opaque globals by their existing
signature identity, and falls back to stock normalization on a miss.
It produced 4,729,382 ticks (246 ms median vs 1,027 ms stock in that
follow-up). The exact residual split is 2,068,354 instantiation +
1,921,739 shift + 708,120 comparison + 31,169 WHNF. Thus about 84% of
its ticks still traverse substitution/shift, a better next profiling
target than a wholesale normalizer swap. Stock integrated ticks break
down as 12,420,904 instantiation, 8,110,983 shift and 1,531,391 WHNF.
The prototype does not additionally meter the fallback's stock
`equal?`. Core, ctp and record submodules passed against the metered
variant in the in-memory review.

Reproduce stock thresholds and the synthetic width experiment with
`racket research/experiments/normalization-baseline/measure.rkt`.
Add `--candidate` to rerun only the counterfactual against a temporary
copy of the frozen checker in addition to the stock measurements. Runtime
figures are samples; the harness prints per-run CPU, wall and GC times.
