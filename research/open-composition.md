# Identity and composition on an open pure product fragment

Research for #31, following #27–#29 and NoahStoryM/pre-racket#186. Source Pre-Pie and target PreRacket production trees are unchanged.

## What is established

Objects in the routing model are **typed product trees** over Word and the particular derived singleton Null, with ordered Word paths L(A). A routing f:A→B selects an input path for each output path; write p_f:L(B)→L(A). Each related input vector v is sent to v∘p_f. Identity selects each position once in place; applying g after f gives p_f∘p_g, so the two ways of composing agree at every output position for all related Word payloads, not just the sample integers. Duplication and discard are permitted by this pure structural model. The path maps run opposite to the arrows; the associated payload functions run in the same direction.

This is a direct identity/composition lemma **for the routing model**. A typed middle carrier is necessary: left- and right-associated triples both occupy three slots but have first projections of widths one and two. Composing on equal counts alone is not sound. Each composition below uses a checked intermediate equality before lowering. Abstractly this is the cancellation of typed, inverse encode/decode maps on canonical represented values; it does not require allocating vectors on the machine. A coherent explicit reassociation is an arrow, not type equality. Open binding tracks occurrences, so a repeated source variable can select the same leaf more than once, and two distinct variables cannot be conflated just because their types/widths match.

## What the runner independently compares

One list of names builds a checked Pre-Pie lambda by nested applications. Whole-source normalization derives its routes. Each original stage is also lowered separately using #29's typed, shape-preserving interpreter. This second path generates distinct first-order target functions and builds a caller using nested **target calls**, not their pre-composed map. The reflexive Id fixtures tie each lowered function to the declared typed arrow, not to an independent functional specification; hand-computed expected positions and the target replays provide the independent behavioral check.

Both paths actually run in frozen PreRacket 865d51b: Path A and WABT-validated Wasm with optimization off/on. The closed wrappers expose flat result Values for the ABI; the functions under test still consume an open variable holding a typed nested product. Gates check every stage, even if normalizing the aggregate could hide it. The cases cover identity, inverse asymmetric swap, nested associator/reordering with an explicit shadowed name, unitors, zero results, duplication and discard. Matched results are the gate, not raw bytes; unexported call structure can remain in the emitted code. Equal-width mismatched middle types (including a one-slot wrong-side singleton), the direct incompatible PreRacket call, and forced opaque proof computation at zero width are rejected. In the last case whole-source normalization alone does accept: the consumer ignores that intermediate, so the two routes have separate admission obligations.

## What this does not establish

No theorem about compiler correctness, all Pre-Pie functions, or production interchange. Positions do not implement general arithmetic, dependent data, opaque work, resource consumption or Trap. It is not proved that all individually admissible source functions have their composite admitted under the checker/normalizer budget. The runner checks open binding and selected typed substitutions within the admitted structural grammar; no general preservation theorem is claimed. No use is made of function extensionality or judgmental Σ-η.

The next useful experiment is **independent module linking**, still on this pure fragment: separately checked exports and imports, pinned typed schemas and ordered layouts, explicit adapters and negative tests where equal layouts mask different carriers. Canonical input assumptions, symbols/ABI and outcome observations must survive the boundary. Do not introduce a shared IR or translate linear resources merely to test this interface.
