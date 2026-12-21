# Initial research roadmap

This project is independent of PreRacket's reference implementation. It is
one branch of the [long-term research plan](https://github.com/NoahStoryM/pre-racket/issues/186);
the [Pre-Pie design discussion](https://github.com/NoahStoryM/pre-racket/issues/185)
records prior alternatives. The [resource calculus](https://github.com/NoahStoryM/pre-racket/issues/187)
remains a separate workstream.

1. **Minimal static calculus and baseline.** Check the [rules](../spec/core.md)
   independently of the implementation. Verify type computation, neutral
   terms, lexical binding, size separation, beta-delta conversion, and
   opacity with both positive and negative witnesses. Keep a second reduction
   model for differential tests. Keep syntax, typing, and normalization
   replaceable. Mathematical proof obligations include admissible weakening
   and substitution, subject reduction, and normalization/confluence for
   well-typed terms. The prototype does not discharge these obligations.
2. **Racket macro and module boundary.** Prototype a macro frontend that
   preserves Racket binding origins and source locations, never installs an
   unchecked signature, and separates opaque interfaces from transparent
   bodies. Test identity under import, rename, and re-export, independent
   of surface spelling; no import/linking contract is assumed today.
3. **Follow semantic witnesses.** First-class universes above the small
   universe, eta, richer products or inductives, and Refine/evidence deserve
   separate decisions only when concrete witnesses distinguish the options.
   Compare syntactic reduction and NbE without silently changing equality.
4. **Keep trusted boundaries explicit.** Predicate descriptions and
   inferred layout are not trusted machine capabilities. The future bridge
   may expose checked evidence for representations; this experiment grants
   none. Resource conservation and operational semantics remain independent
   of this static core.

Experimental findings belong in research Issues; the specification describes
the actual promised fragment; CI records reproducible implementation checks.
Success means understanding the model and its limits, not a feature count,
release deadline, or amount of code.
