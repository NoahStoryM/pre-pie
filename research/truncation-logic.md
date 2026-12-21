# Truncation and the derived logical layer

Paper research for [#20](https://github.com/NoahStoryM/pre-pie/issues/20).
Assume only the candidate small proposition-only interface in
[the companion note](small-propositional-truncation.md). Benefits
do not require that every type be a proposition or that any evidence
is erased.

| Reading | Type-level form | Boundary |
| --- | --- | --- |
| Membership carrying evidence | Σ(x:A).P(x) | Can expose the proof/witness; subset semantics if fibers already hProp (#17). |
| Membership by mere existence | Σ(x:A).T(P(x)) | Embedding over A; truncate **each** fiber, not the whole subset. |
| Merely exists | T(Σ(x:A).P(x)) | Ordinary Σ has an actual witness; rec cannot generally return it. |
| For all / implication | Π(x:A).P(x) / P→Q | Gives the operations and β. To package as hProp generically needs a checked Π-closure principle, usually via funext; T of the Π is already hProp but is a different interface. |
| Conjunction | P×Q | For hProp factors, path of a pair follows from component paths; no funext. |
| Disjunction | T(P+Q) | Needs an appropriate tagged sum and its eliminator; intact sum exposes the branch and is not generally an hProp. Small sums not assumed here. |
| True | Derived small unit via Σ and Id | Contractible propositionally, no η required. |
| False / negation | Empty; P→Empty | Requires a suitable Empty for general dependent elimination. The existing large Π(X:U).X is not that small primitive. General hProp certification of the implication is separate. |

Truncation of Σ gives anonymous existence, not witness erasure or
an unrestricted eliminator. A proposition code is a small type with a
checked isProp certificate; the **collection** of such packages is
large. Truncation neither resizes it nor supplies equality between its
proof certificates or propositional extensionality. A Boolean decision
procedure needs a genuine Bool with suitable elimination and a checked
reflection theorem relating test outcomes to the predicate. hProp alone
neither computes a decision nor guarantees boolean definability.

The Set reflection factors a map as a surjection to its image and a
subset inclusion. Fiberwise truncation supplies an intensional
counterpart using [mere coverage and hProp fibers](images-without-choice.md).
It does not produce arbitrary coequalizers or silently erase higher
path structure. For Refine then Coarsen, a saturated predicate can
descend; otherwise the image condition is only that **some**
representative satisfies it. This is the same distinction as Σ with
data versus mere membership, not an equivalence of all operations.

Next experiment: exercise the inert small interface on actual membership
and image proofs first. Assess the cost of stuck normal forms and
transport in examples before proposing any Kernel addition, universe
change, new computation rule or general native quotient.
