# Local version migration (#86 → formal candidate)

Base: master `a45c1b61af1f9dcbc70c9254fb143174a75c5829` (tree `e9bfb684e5b785cfb0cdfadb2cd4de0c9db9ac4e`, after #87). Historical research #86 `35f8710f106eb58423c7b1a93f5706a546c3027c` is preserved unchanged. No trusted-core/evidence/normalizer/rechecker change.

- `set!` is a leading local-body versioning form, not an expression. It consumes the existing ordinary transparent local compiler: old scope for RHS, fresh scoped canonical version for the continuation. The current target must be a still-visible named ordinary local definition in that body; a pattern shadow removes this privilege, never the same-block duplicate-definition history.
- Only `(set! x e)` is valid. Write `(set! x (ann e T))` for an ascription. The old #86 experimental inline `(set! x : T e)` is deliberately rejected. Existing ann checks are unchanged, including formation and abstract λ checking.
- Previous values, closure references, type dependencies and proofs remain scoped to their original versions. Unused RHS is checked and retained as evidence. No new store, Void, join, scoped-Core form, axioms or type-universe rules.
- Repeated ordinary local define stays illegal, even after a set! or match-define. Subordinate body scopes have independent owner sets. Source keyword identity, hygiene, native require/prefix/rename and host Racket boundary stay intact.

Run `RACKET=/path/to/racket python3 tests/migration/ssa-local/run.py`.
Both source modes use actual `#lang pre-pie` modules. Exact Core comparisons use independent checked-source verification; the old repeated-define positive is replaced by fresh ordinary definitions (repeated-define is now a negative). The old inline-typed positive is replaced by explicit ann vs typed let*. No historical fixture is deleted; the old research branch is not migrated in place. CI also reruns the #87, surface, core, historical, checked-boundary, math and tutorial groups.

Local CS 8.16 receipt: 90/90 source/independent-mode expectations and byte-identical positive traces. All three exact scoped-Core contrasts passed (fresh definitions/let*, unused RHS witness, ann vs typed let*). The first comparator entry from research #86 still referenced the removed research-only local-check module; the formal comparator now uses #87's source-locals/check.rkt entry, with source-locals enabled under the existing trusted check path. This was a test harness fix only. The official 9.3 full-history CI is a separate gate.
