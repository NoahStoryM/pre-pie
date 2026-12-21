# Abstract type identity and constructor-owned maps

Research only, following [#10](https://github.com/NoahStoryM/pre-pie/issues/10)
and [#13](https://github.com/NoahStoryM/pre-pie/pull/13). Separate the
mathematical representation, the public type identity, and permission to
omit a checked map. A transparent Refine alias of a Σ has exactly that
Σ's type identity. Giving two judgmentally equal types different coercion
behavior based on source spelling would expose macro expansion, alias
unfolding and substitution. Conversely a plain opaque type alias does not
supply either an introduction function or a carrier map.

## Package first, then seal

For a fixed public A, the existing large dependent package
Σ(T:U).(T→A) can group a small abstract type and its forgetful map.
Inside the package, T can be an ordinary evidence Σ; there the introduction,
map and laws are checked against that representation. Seal the whole
checked package S. Outside, T=car(S) is a neutral small code and
inc=cdr(S):T→A is a checked operation. Exports may include introduction,
permitted observations, and explicit propositional Id laws. Opacity hides
internal judgmental computation; supplying a propositional law does not
restore a β or conversion rule. Sealing the type before checking the
implementation can hide needed equations too early.

A scratch example in the Id candidate checked a large package whose
representation is Σ(x:Word).Id(Word,x,x). Its public fields construct
T from Word and forget T to Word. The CLI printed T as a split on a
sealed declaration, not the underlying Σ. This is evidence for plain
opaque package typing, not an implementation of modules or coercions.
For a class map use Σ(T:U).(A→T) and require its quotient laws separately.
Sealing does not itself prove a map is an inclusion/classification,
make arbitrary observers lawful, or turn a setoid into a set quotient.

## Stable identities and finite lookup

Use the rigid linked seal identity plus normalized projection as a key,
not printed names, host syntax properties or the visible representation.
Aliases, import renames and re-exports of one seal preserve its identity.
Two explicit seals are different even if their implementations agree.
Never allocate a fresh seal during β reduction or substitution.
Distinguish future applicative families (same template and normalized
checked arguments) from explicitly generative instantiation at a named
boundary; plain define is not generative.
[Racket binding comparison](https://docs.racket-lang.org/reference/stxcmp.html)
and [transformer bindings](https://docs.racket-lang.org/reference/stxtrans.html)
help resolve hygienic declarations and carry interface metadata, but do
not prove Pre-Pie equality or coherence.
[OCaml generative functors](https://ocaml.org/manual/5.0/generativefunctors.html)
are one reference for the applicative/generative distinction.

An export interface can group the direction, abstract endpoint, carrier,
checked explicit map and declaring identity. Validate ownership of the
edge and laws at export; a function's arrow type alone is not its law.
For the first closed-type experiment, import no opaque carrier information
unless explicitly certified and require one ranked carrier per key and
disjoint roles. Use a checked dependency DAG: every wrapper's carrier
has lower rank, replacing the earlier visible proper-subterm invariant.
Then peel inclusion edges from a known source and reverse class edges
from a known expected type. Two shared keys would force both roles at
the earlier common key. Resolve conversion first. Deduplicate re-exports
of the same edge and reject conflicts, not choose by import order. All
inserted maps are ordinary terms checked by Kernel; the metadata and
search live in elaboration/linking. Substitute the checked argument in
dependent results. Recognition and coherence are relative to a fixed
validated interface; general dependent/parameterized discovery remains
open, as does separate compilation of the interface.

Test same seal reached by aliases, separate equally represented seals,
raw unsealed Σ, conflicting certificate imports, and no implicit inverse.
A representative must remain hidden behind a class, including in
equality, hashing, matching and FFI. A usable representation and its
costs, proof erasure, and preservation of linear authority are separate.

**Recommendation:** prototype a closed sealed refinement package with
explicit checked operations before allowing expected-type insertion.
Validate lawful classifier/image packages separately; defer native
quotients, open coercion registries and implicit conversion in production.
