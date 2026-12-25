# Isolated phase-1 descriptor prototype (Sol independent, not Neon source)

Frozen Git base a8d3d7b4, exported into disposable workspace. Only source patch
is private/surface.rkt; no Kernel, normalizer, evidence verifier, production
branch or remote changes. This is a G1 module-closure experiment, not full
migration. Implemented independently from frozen baseline after hearing
Neon's suggested representation; smaller patch than a full library migration.

## Replay

In a clean checkout of a8d3d7b4, apply surface.patch (git apply), install/copy
this directory under research/phase1-bindings, then run ./run.sh. RACKET and
RACO environment variables optionally locate a Racket install with compiler-lib.
Tested Racket CS 8.16, including raco make and fresh runtime processes;
hosted Racket 9.3 CI and Neon Racket 8.7 are not this independent run.
PREPIE_VERIFY_SOURCE=1 enables the unchanged independent source verification
and existing fixed budget. Source fixture modules are relative #lang s-exp to
avoid requiring a globally installed Pre-Pie.

## Binding abstraction

Public mathematical names are immutable opaque phase-1 math-binding(rt-id)
values via native define-syntax. Constructor and accessor are internal and
unexported. Native host expansion invokes the procedure property and rejects
ordinary expression usage. Runtime term descriptor stays in hidden phase-zero
binding generated with generate-temporaries. Native require/provide,
prefix/rename/reexport and lexical private macro references retain scoped
identities. The Base compiler handles mathematical marker before ordinary
macro transformer procedure dispatch, lazily obtains private slot syntax
with syntax-local-value, and demand keys deduplicate by free-identifier=?
of native runtime slot. Prior local definitions use ordinary prior compiler
environment; current/future declarations explicitly reject (no recursive or
forward references). Builtins refl/null/cons participate in same abstraction.
Existing closure initialization checks actual private term descriptors, frozen
source checker and independent rechecker; no authenticity granted merely by
syntax properties, names or shape.

Conservative reserved-name policy: mathematical core atoms and operators are
currently textual keywords in frozen stock language, so reject a *bound*
identifier of the same spelling in reserved context. This is not a security
sandbox. The policy prevents the unambiguous wrong behavior of silently
ignoring a native binding (host raw renamed Word/Pi, genuine math terms
renamed Word/Pi all reject). Pre-Pie-authored hygienic macros producing
unbound lambda, Pi, Word pass. Native host Racket macros generating unbound
Pi/Word also pass; a host-authored hygienic syntax-rule that produces Racket's
bound lambda is rejected. A host macro explicitly constructing caller-scoped
mathematical lambda with datum->syntax passes. This is a real ergonomics
tradeoff, not a blanket endorsement of stricter policy. A cleaner future
design gives kernel keyword forms dedicated mathematical syntax identities
and explicit recognition; do not mistake macro provenance or spelling for
mathematical equality. Its migration/interaction with native host macro
syntax requires separate study.

## Concrete results and limits

- Valid provider with transparent and opaque definitions, facade rename,
  two aliases of same opaque identity, private macro-generated dependency,
  and equal applications checked in use.rkt with independent verifier.
- Ordinary raw host integer rejects when used as math. Direct host
  (z 1), direct refl identifier, and fresh phase-zero (define host-alias id)
  reject during expansion. A same-name but unrelated struct marker rejects.
- **Authentic marker transfer limit:** host-syntax-alias.rkt deliberately
  does (define-syntax alias (syntax-local-value #'z)). This copies the
  authentic opaque marker rather than forging it; use-host-syntax-alias
  passes and resolves the same mathematical term. Native
  make-rename-transformer alias also passes. Ordinary struct->vector reveals an
  opaque representation, not slot. This is not cryptographic proof that
  every public identifier was declared in Pre-Pie, nor a sandbox against
  arbitrary Racket inspector/reflection privileges. If policy requires
  direct declaration provenance, distinguish source marking from authentic
  descriptor aliasing, not type checking. One potential experiment stores
  origin identifier in descriptor and checks free-id identity at use:
  legitimate rename/reexport vs newly copied descriptor would need testing.
- Only for-syntax provider import cannot supply a phase-zero mathematical
  name. Host syntax macro with for-syntax racket/base works. Ordinary host
  effects and module instantiation are not mathematical computation.
- **Phase1 marker is NOT checked certificate.** INVALID unused provider
  fixture compiles with raco make but runtime import rejects even though
  consumer never references its bad term. Phase1 marker exists during
  expansion and is not proof that source has checked; G1 check at
  initialize/instantiation and independent verifier remain mandatory.
- G1 whole reachable provider closure retained, dedup unit by identity
  and selected references by slot ID. This avoids repeated provider
  instances in a single closure; not a cost theorem. No standalone
  serializer or stable cross-process mathematical identity is claimed.
- Astra's phase-zero design permits host aliasing a genuine runtime term,
  this phase-one design rejects direct host-runtime aliasing but allows
  authentic syntax-marker transfer. Neither grants arbitrary host datum
  mathematical authority. Both preserve checked source semantics and
  reject spoofed terms via actual private descriptor check in tested cases.
  Astra G2 selects declaration transitive dependencies conservatively,
  including checking opaque bodies; this is a separate performance policy,
  not inherent to phase1 or phase0. This experiment does not implement G2
  and purposely retains whole module closure including unused private terms.
- No full package migration, general phase transformations, exported schema
  identities for records, or term evaluator/compiler changes. Existing
  imports rejected by experiment; library/tutorial migration still needed.
  No independent claim about all macros and no benchmark beyond tests.

Run output and representative raw per-fixture logs are included.
