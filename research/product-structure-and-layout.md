# Mathematics, identity and layout are three layers

Research for [#28](https://github.com/NoahStoryM/pre-pie/issues/28),
[PreRacket #186](https://github.com/NoahStoryM/pre-racket/issues/186)
and [#187](https://github.com/NoahStoryM/pre-racket/issues/187).

A typed tree explains legal inputs and operations; an ordered layout
describes retained slots; a relation explains which source values
those slots represent. Typed equality is not inherited from layout
equality: differently associated trees and Word versus Null×Word
can have identical slot counts and positions without being definitionally
equal. Abstract types can share a layout and still expose different
operations and ownership authority. Export metadata must keep the
source and target declaration identities, type tree, representation
version and ABI separately.

## What structure might be preserved

Consider only a total pure represented copy-and-discard fragment.
Objects have typed representation witnesses; morphisms are checked
maps modulo pointwise agreement on represented observations, not
Id of functions. Candidate target objects have the corresponding
layouts. To justify calling the translation a functor one needs
representation adequacy, well-definedness under the chosen arrow
equivalence, F(id) observationally identity, and simulation of
composition (including a correct boundary adapter). The current
structural replay is evidence for constructor maps, not the complete
open-term or module-linking theorem.

Ordered slot concatenation and ε suggest symmetric monoidal comparison
maps for the product and unit. Their coherence for positional maps can
be verified by ordered leaf positions (not by counts or unsorted
multisets). Naturality requires the equations also commute with
admitted maps, and symmetric coherence requires the correct block
permutation for each width including empty children. An arbitrary
involution is not sufficient to show swap is implemented correctly.
A *cartesian* preservation claim needs natural duplication and discard,
induced projections and pairing; mere availability of tensor and unit
does not grant these. See [Selinger on coherence](https://arxiv.org/abs/0908.3347)
and [Benton's linear/nonlinear account](https://www.cl.cam.ac.uk/techreports/UCAM-CL-TR-352.html).

The associator and unitors act as identity maps on flattened order.
That fact permits an implementation without a shuffle, but actual
stack scheduling, copies, store/load or ABI adaptation still need
inspection. Swap is generally a block permutation. Byte equality with
a flat reference on specific optimized functions demonstrates no
**additional** structural machine cost there, not no instructions
in an absolute sense.

## Shared split shape, different permissions

An ordinary product projection may discard the other component;
computing both projections separately may duplicate the producer.
Neither is valid for arbitrary linear owners. One split can bind both
components exactly once and preserve lineage, provided its target
lowering has a matching consumption/borrow contract. For repeatable
projection, prove discard and duplication permissions where used,
not merely a Copy-like name. Result slot counts need not count live
owners. A zero-slot owner in #187 is still an authority that must be
transferred or consumed. A producer returning an ordinary unit may
also Trap, diverge or perform a release. Deleting the result slot
does not authorize deleting the producer. In a strict target, discarding
an unused second field must not remove its effects or reorder them.
The isolated structural model excludes such computations and rejects
retained neutral proof dependence rather than erasing it.

A future open-term/module contract must validate the matching typed
representation at every import; two equal ABI layouts do not permit
link substitution. Keep observational equality stable under admitted
contexts, and preserve evaluation once, written order where observable,
borrow scopes, first Trap and resource identity when extending this
relation to linear code. Compile-time layout evidence can disappear as
a term while verified slot order and metadata remain.

**Next:** verify composition of open pure maps across a checked
first-order boundary, then separate module linking, then a single linear
resource. No shared Kernel or common IR commitment is needed to prove
those steps. Check each lowering against the small typed contract;
share a representation description only if it improves that boundary.
