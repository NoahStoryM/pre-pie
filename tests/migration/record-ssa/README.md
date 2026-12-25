# Record schema / local SSA interaction

Integrated candidate first parent #89 `0e46691e9a8eb1015e82be2bd33c297e56e16ef3`, second parent #90 `2dcd152763e76ffdc7e60305f1e9be4dba13d0d5`; both share master `a45c1b61af1f9dcbc70c9254fb143174a75c5829`. The sole textual merge conflict was the two tutorial positive module entries; retain both. The surface merged without manual changes, preserving #89's host-transformer? / checked schema descriptor and #90's separate declaration-history and currently-visible owner sets. No new trusted rules or source semantics.

- Imported/renamed/re-exported constructor pattern fields revoke the same lexical owner, never clear same-block declaration history. A hygiene-distinct field does not revoke the user's owner; non-shadowed earlier ordinary owners remain valid.
- Imported schema type-name, only-in named construction, renamed/re-exported set! and native macro expansion use existing binding identity, not text.
- Old closure still sees its own captured version after set! changes type to opaque Record; a consumer cannot read the hidden carrier as Word through a pattern.
- Exact scoped Core of imported-schema versioning matches fresh-name let*. The separate Record and SSA suites still run unchanged, including their own exact comparisons and old negatives.

Run `RACKET=/path/to/racket python3 tests/migration/record-ssa/run.py`; both source modes use actual `#lang pre-pie` and positive traces must be identical. This is a supplemental finite test, not a general proof. The official Racket 9.3 historical gate remains mandatory before formal adoption.
