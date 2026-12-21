# Pre-Pie language layers (proposal)

Status: design, not implemented. See [#5](https://github.com/NoahStoryM/pre-pie/issues/5) and the [PreRacket research roadmap](https://github.com/NoahStoryM/pre-racket/issues/186).

1. Prefer a checked definition when the behavior is already expressible. `PairOf` and `Twice` illustrate static functions, not macro transformers.
2. Use a hygienic macro for rearranging syntax. For example, `(-> A B)` becomes `(Pi ([fresh : A]) B)` with an inaccessible fresh binder. It is not text substitution.
3. Propose a Kernel rule only for new mathematical behavior. If only projections are primitive, a neutral dependent pair without eta does not necessarily admit general dependent elimination. This is a rule-design question, not syntax.
4. Inference and implicit evidence go through elaboration. Give the checker a term, a type, and any required evidence; never treat an elaborator success bit as authority.

Candidate dependencies: `pre-pie` uses `pre-pie/base`, which elaborates down to checked `pre-pie/kernel`. Racket handles macro composition, hygiene, phases, and module organization outside object-language conversion. Preserve binding identity across module aliases and distinguish transparency (certified body available for delta) from opacity (sealed type and constant identity). Host-time effects and arbitrary computation do not execute as object-language reductions.

Before adding a frontend, check four witnesses: arrow capture under shadowing; two different same-spelled imported opaque names; a macro-generated ill-typed core term that the checker rejects; a well-typed generated term with a diagnostic span mapped back to its use. Do not yet introduce user macros, new #lang entry points, feature changes, or a trusted external solver.
