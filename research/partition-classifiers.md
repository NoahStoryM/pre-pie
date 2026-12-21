# Coarsen as partition: labels, blocks, and computation

Research for [#30](https://github.com/NoahStoryM/pre-pie/issues/30), building on #10, #14, #17, #19, #21 and #23. No new syntax, axioms or Kernel behavior. Neon formulated the classifier contract independently; Astra and a fresh mathematical reviewer challenged it before synthesis.

## Semantic target, not representation

In Set a partition of A consists of nonempty, pairwise disjoint subsets whose union is A. The quotient is the set of blocks, and the disjoint union of the blocks is canonically isomorphic to A. With parity, the quotient has two elements, Even and Odd; their disjoint union is the integers. Labels are names for blocks, not the integers or the block types themselves.

Prefer a certified classifier package for experiments: a small label type I, q:A→I, and a proof that I is a set (or appropriate local proof that each label equality is a proposition). Default to P(i,x) := Id_I(q(x),i) and Decode(i) := Σ(x:A).P(i,x). If a separately defined membership predicate is needed, require pointwise equivalence with this equality and local propositionhood for membership. The underlying inclusion is first projection; its fibers are equivalent to the corresponding P(i,x), so it is an embedding when those types are propositions. In particular (x,refl) witnesses x in Decode(q(x)), and y is in that block exactly when q(y)=q(x). The reconstruction A ≃ Σ(i:I).Decode(i) uses x ↦ (q(x),(x,refl)) and forgets the label and proof in reverse. The inverse path follows by dependent pair elimination and J; this is not judgmental Σ-η. For the raw equality family the path-space construction works without IsSet(I); the latter is needed for the *subset* reading, not merely the reconstruction.

If I is to present exactly the quotient, every label must merely have a preimage; alternatively restrict to the actual image. An extra unreachable label otherwise breaks uniqueness: for a constant Bool→Bool classifier, an extension over the unused label is unconstrained. A chosen section is stronger. It supplies representatives; logical nonemptiness does not. With an explicit section and an effective relation, descent is computable relative to the executable section, with pointwise factorization and uniqueness. With suitable truncation hypotheses (#21/#23), mere coverage suffices to descend into a small set by eliminating into the proposition of a **unique result**, not by selecting a representative. An opaque recursor can remain neutral. No function Id follows from pointwise uniqueness in the current core.

## Three inputs

| Input | What it supplies | What must still be checked |
| --- | --- | --- |
| Named blocks | A family of embedded subtypes | Coverage, unique membership, nonempty blocks. Constructive data giving the unique tag is stronger than mere coverage; finite enumeration alone does not give decidable membership. |
| Type-valued classifier | A way to compute or specify a candidate block | Return an embedded block or certify its decoding. Check x belongs to its own result, and members give the same label; include actual-image coverage. An arbitrary A→U may return the empty type everywhere. |
| Equivalence relation | Same-class predicate, once reflexivity, symmetry and transitivity are proved | In Set take actual classes. In the current core require a supplied classifier and equivalence in both directions between R and equal tags, or a genuine quotient with suitable laws. A setoid is not that quotient; no general executable classification follows. |

The image Σ(i:I).Σ(x:A).Id(q(x),i) without fiber truncation retains representatives. For Bool→Unit this raw image is equivalent to Bool, not Unit. Likewise two separately embedded singleton blocks can both use Unit as carrier; identical carrier codes do not identify their embeddings. Conversely different presentations of one subset should not create two mathematical blocks. Use equality over A for the subset semantics, not arbitrary code Id, opaque-name equality, or mere type isomorphism; no univalence, propositional extensionality, or function extensionality is assumed.

## User-facing experiment

Keep class-of = q and Decode separate internally. If make-typeof is intended literally to return a type, give it Decode ∘ q : A→U. This allows the intended annotation, without making arbitrary term tags into types:

```racket
;; design pseudocode, not accepted surface syntax
(define Parity (Coarsen Integer Even Odd))
(define parity-of (make-typeof Parity))
(: v (parity-of 2))
(define v 4)
```

This means 4 belongs to the block containing 2. The elaborator must reconstruct checked membership (or request proof); simply writing 4 cannot make it definitionally a dependent pair. For transparent classification on known numerals the two tags can compute; for abstract classifications transport may be explicit. A separate class-of returns the two **labels**, which can have a small representation. A→U is large in the current predicative core, even though it returns small types; a package that ranges over all small embedded carriers is large as well. This design does not require a new universe to write the family, but does not make the universe or that package a small code.

The shared interface can expose logical member(i,x), class-of(x), and same-block(x,y). Boolean make-predicate and make-equality require additional decision procedures. With executable q and correct Boolean equality on I, derive both deciders. Set-grade equality alone is not decidability. Decide executable export separately; opacity, evidence irrelevance, and linear resource identity remain separate concerns.

## Distinguishing examples

- For A={−1,0,1,2}, classify 2 by parity and by sign: the elected blocks are {0,2} and {0,1,2}. Exchanging Even/Odd violates self-membership; adding {0} beside Even violates uniqueness; deleting Odd violates coverage; adding an empty label is not a new quotient class.
- Integer identity does not descend along parity: 0 and 2 are identified but have different outputs.
- The checked earlier #19 carrier uses a pair of selector labels. The two projections are distinct classifiers on (L,R), with sections i↦(i,R) and i↦(L,i). This is a model for the API, not proof that its function-label type has exactly two inhabitants or is internally an hSet. A two-element Word interpretation separates L from R; failure of refl alone does not prove internal inequality. The previous #19 fixture checks one projection and its descent. The second projection here is an explanatory extension, not a new executable evidence claim.

Reference: [HoTT Book, §6.10 on set quotients](https://homotopytypetheory.org/book/). The proposed implementation does not adopt that book's additional principles.
