# Research: native require/provide, demand-rooted mathematical imports

Isolated prototype; **not a production migration**. Intended baseline is master
a8d3d7b4. The patched source inputs were copied from the documentation checkout
and verified by Git blob identifiers: private/surface.rkt
54540e460c4543ca9857d63e3f328be3da923783, math/products.rkt
5fc3ea4d661da08a698f65d1fd105d6157620e5b. Other source files are unchanged.
`surface.patch` applies only to these two source files. Apply it to a disposable
checkout and copy this fixture directory to research/automatic-imports; then run
`RACKET=/path/to/racket python3 research/automatic-imports/run.py`.
Uses Racket's ordinary module expansion and the existing checking and optional
independent rechecking paths. The local runtime used for this report is Racket
CS 8.16, not hosted Racket 9.3 CI.

## Model and boundary

1. Racket resolves require/provide, modifiers, aliases and macro expansion.
   The Base compiler encounters an identifier in a mathematical position,
   resolves existing local and global bindings first, and considers a native
   phase-zero variable binding as a candidate only on an actual reference.
   Free-identifier identity is used to reuse the candidate slot. A future
   local definition may not become a native import merely by forward reference.
2. At initialization, each demanded native value must be a private `term`
   descriptor; an ordinary Racket host procedure or datum cannot pass just by
   having a mathematical-looking name or syntax property. No host procedure is
   called by the mathematical checker. The descriptor carries canonical keys
   and unit graph; canonical identity is not spelling, module path, type
   equality, nor representation equality.
3. The consumer checks the exact union of local declarations and the
   transitive syntactic declaration dependencies of demanded keys. For every
   retained key, both canonical signature and definition body are retained,
   including opaque definitions (conservative evidence retention does not
   grant delta reduction). Dependency order is inherited from the acyclic
   provider graph. Canonical gensyms avoid mistaking equal-spelled bound
   variables for references. Independent source rechecking is unchanged.
4. All declarations of **each instantiated provider** must still check,
   including private/unused declarations. Ordinary Racket require instantiates
   providers and may run ordinary Racket host code. Lazy mathematical slicing
   reduces *consumer rechecking*, not provider instantiation or host effects.
   Module collector still scans reachable unit records and indexes them;
   there is no asymptotic claim about graph traversal or normalization cost.
5. Old public imports explicitly reports its removal. Only math/products.rkt
   needs imports removal for the public aggregate math fixture; all other old
   tutorial/example usages are migration work, not silently supported.

## What this does not establish

- A private runtime descriptor is **not** a static marker proving the original
  binding was introduced by Pre-Pie source. A host module can re-export or
  create an alias to a genuine checked descriptor; the resulting mathematical
  identity is that genuine descriptor's canonical identity, not the host
  alias's new name. An ordinary host value remains inadmissible. If the intended
  policy is that fresh host aliases are forbidden even when they carry genuine
  proof evidence, this experiment is insufficient. An authenticated phase-1
  binding marker, or explicit user-facing mathematical import intent, should be
  investigated separately. A property on syntax is not an authenticated proof.
- It does not create a new semantic module identity abstraction, portable
  artifact format, or general correctness theorem. It uses in-process canonical
  descriptor identities and full frozen-checker rechecking. Cross-process
  serialization and separately certified interface reuse remain outside scope.
- Module require transformers, phase shifts, reexports and mixed host macro
  bindings are handled by the Racket expander; support for every Racket
  customization is not claimed. Ordinary host macros may construct input
  syntax but their expansions receive the same mathematical checking.
- The proposed public language has native define-syntax and for-syntax for
  this fixture; choice of further host forms to expose is a surface decision.
  Host values are not ordinary mathematical expressions and host module effects
  are not mathematical evaluation.

## Recommended next step

Review the native-demand prototype independently, especially key canonicality,
private macro-generated dependencies, opaque imports, phase separation and
cross-module scope. If users want strict static provenance, compare an explicit
for-math import design with an authentic phase-1 marker before formal
migration. A static marker must not grant proof validity itself: check the
canonical terms with the existing trusted checker and independent verifier.
Keep Kernel, normalizer and verifier frozen. No formal source changes or merge
are authorized by this experiment.

## Alternative: explicit for-math

The automatic-default candidate is the most concise under the maintainer's
original proposed syntax. Compare these separate policies before committing:

| Import | Automatic policy | Explicit policy |
| --- | --- | --- |
| `(require M)` | Native phase-0 bindings/macros; demand checked descriptors | Native phase-0 bindings/macros, **no automatic permission to use host-imported values as math** |
| `(require (for-math M))` | Not needed (optional explicit intent) | Select mathematical imports, phase 0 |
| `(require (for-syntax M))` | Racket phase shift | Identical Racket phase shift |
| Imported syntax transformer | Expand, then check | Expand, then check |

`for-math` would classify **intent**, not change Racket's phase level or prove
well-typedness. In particular, mathematical computation being static does not
make the mathematical binding a Racket phase-1 binding. Its values and
definitional equality belong to Pre-Pie's language, not Racket's transformer
environment. A programmer would write
`(require (for-math (only-in pre-pie/math sym)) (for-syntax racket/base))`
under the strict explicit variant. An alternative retains plain require as the
default mathematical path and uses for-math as an optional narrower intent.
Neither should be advertised as a phase shift or a security sandbox.

An explicit wrapper can be built using Racket's existing require-transformer
protocol, not a second module resolver. That protocol obtains the actual
expanded import descriptors via `expand-import`, including local identifiers,
source origin and import mode. It needs to process that selected native import
set if it wants to register separate intent, but need not inspect every
Pre-Pie exported declaration or add any mathematical term to the dependency
closure before occurrence. With `only-in` etc *inside* the wrapper, the
selection already reflects those modifiers; arbitrary nesting *outside* the
wrapper requires explicit compatibility tests (e.g. `rename-in (for-math M)`).
The wrapper should forward the original native descriptors and phases without
reconstructing names. A less invasive syntax layer can enforce a single
documented placement of the wrapper; the precise cost/limitation belongs in
migration notes.

Merely recording a set of spelling strings is unsound across rename,
shadow/reexport and macro hygiene. Even recorded binding identifiers are
not a fully specified policy for a mathematical macro whose expansion
references its provider's private mathematical binding (not explicitly named
in the consumer's import list). There are two different reasonable policies:

- Require explicit intent for direct user-written imported mathematical
  names, while permit macro-generated references to genuine checked
  descriptors in the macro's lexical environment. Then the authenticated
  descriptor and full checked core, rather than for-math, are the ultimate
  proof trust boundary. Ordinary native require still imports macros and
  host names. Implementation must actually distinguish expansion provenance
  rather than infer it from a user-supplied syntax property.
- Require every referenced binding to carry an authenticated mathematical
  binding marker. Such a marker may itself travel via native rename/reexport
  and private macro references. That is a larger representation change.
  The marker cannot be just a public Racket syntax property. It may classify
  native bindings statically but still cannot grant unchecked mathematical
  truth. In this model for-math is at most documentary/narrowing intent,
  since imported checked definitions are already distinguishable.

A strict wrapper without such a policy either rejects legitimate private
macro references or silently accepts ordinary host-imported aliases outside its
stated contract. Explicit import intent alone cannot ensure authenticity:
`(require (for-math host-module))` still cannot make an unverified host
procedure a theorem. Conversely, a host alias holding a genuine descriptor
does not fabricate mathematical evidence in the automatic prototype; it
aliases an existing checked canonical identity. If strict provenance is
required independently of semantic validity, the automatic candidate's
accepted authentic-alias fixture is the concrete distinguishing case.

Demand slicing is independent of intent: either policy can retain exactly the
canonical declaration dependency closure at consumer check time. Both still
have native provider initialization cost. Recommendation for this isolated
round is to retain the verified automatic candidate and present explicit
for-math as a separate ergonomic/provenance decision, not rush a second
unvalidated module resolver or phase system into Base.

## Reserved core spelling: confirmed review counterexample

`reserved-word.rkt` imports an ordinary Racket number as `Word` and then
writes `(define T : U Word)`. The frozen prototype accepts the module
with an independently verified core trace `(: ... U) (define ... Word)`.
The imported number is **not** interpreted as a mathematical term: the old
surface compiler recognizes core atoms by spelling before discovering native
variables, so the imported binding is ignored in a mathematical position.
This is a naming/semantic surprise, not proof fabrication. The same question
arises for reserved operator heads and prefix macro expansion.

For atoms `U` and `Word`, a narrowly scoped candidate is to reject a native
module binding for the reserved word at the occurrence before emitting its
core token. Longer-term, define authentic surface syntax bindings for core
forms and dispatch by hygienic identity, leaving the core checker syntax
unchanged. Be careful: blindly rejecting all module-bound operator spellings
would potentially reject valid host macros that emit e.g. `lambda` with native
lexical bindings, or compiler-generated core forms. Token recognition, macro
expansion conventions and import conflicts should be reviewed together; avoid
untrusted syntax properties as evidence. This round preserves the observed
legacy semantics in the frozen automatic candidate and reports the ambiguity
rather than silently changing core syntax.

Run the counterexample separately with
`PREPIE_VERIFY_SOURCE=1 PREPIE_PRINT_EXPANSION=1 racket research/automatic-imports/reserved-word.rkt`.
