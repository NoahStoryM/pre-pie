# Proofs and execution are different judgments

Design note for [#22](https://github.com/NoahStoryM/pre-pie/issues/22)
and [PreRacket #186](https://github.com/NoahStoryM/pre-racket/issues/186).
No production feature or compiler integration.

## Observable distinctions

1. Mere existence gives T(Σ(x:A).P(x)), not an A or an untruncated proof.
2. A unique-output construction can target a proposition such as
   Σ(y:B).Id(B,y,k) or a proof that an output graph is a proposition.
   It yields a logical value with a path to the intended output, without
   choosing a raw representative. It does not certify that this term
   reduces or compiles.
3. Strong normalization says reductions terminate; canonicity adds that
   the normal form of a closed observed data term has its intended
   constructor shape (under the specified signature). An opaque neutral
   is already normal. A β path checked with Id never fires as a β step.
4. Code extraction additionally needs retained representations,
   a semantics for observations and a simulation across erasure/lowering.

For example, for small A and k:A use the proposition
D(k)=Σ(y:A).Id(A,k,y), whose contractibility is proved using split and
based J. Recurse into it from a visible box, supplying a branch returning
(k,refl). Projecting the result has type A and is propositionally k; it
can be stuck at the projection of abstract rec. The fixture uses this
example under **local assumptions**, not an alleged closed counterexample
to the base kernel's canonicity. Introducing genuinely inert primitives
instead would permit a closed neutral in this pattern, e.g. by taking
A=Word→Word and k its closed identity. Even judgmental rec β only helps
when the scrutinee exposes box; an opaque Id still leaves J stuck.
Uniqueness does not synthesize a search procedure or select a hidden
fiber representative.

| Choice | Gain | Cost/boundary |
| --- | --- | --- |
| Inert rec with explicit proposition target | Weak rule, no new root conversion, sufficient for the mathematical examples. | rec can stay neutral; not an executable implementation. |
| Point β as a path | Already obtained from the target's hProp witness. | Transport/path reasoning; same operational behavior as inert rec. |
| Judgmental rec β | Constructor case computes and transports can simplify. | A different normalization and semantics argument; paths between λ expansions from pointwise agreement, and full funext with Πη (see #21). Still no guarantee of closed canonicity over opaque proofs. |
| Separate certified executable fragment | Mathematical logic stays uniform while execution is checked independently. | Need an explicit bridge and sound check. |
| Retain a concrete algorithm with a static certificate | Reliable first engineering target: only the known procedure has to execute. | Not all proofs can generate such a procedure; proof validation and code behavior are distinct. |

## Three layers, no duplicate foundation

- **Racket** binds, organizes and expands syntax. Host computation may
  generate a candidate, but never certifies a proof or changes definitional
  equality. Expanded terms must pass the appropriate trusted checker.
- **Pre-Pie** normalizes the admitted static language and checks explicit
  certificates. A static proof may be opaque or noncomputing; the kernel
  need not normalize it to discover runtime data. Keep logical formation
  and a separate admissibility check for executable exports; reuse types
  and ordinary definition/application rather than copying the logic.
- **PreRacket** runs representation- and effect-aware code. An initial
  bridge is **algorithm + certificate**, e.g. retain a parity classifier
  and check its range, respectfulness and returned label against a
  Pre-Pie specification. Truncated existence alone is not an algorithm
  import. Compile a shared pure fragment only after fixing the syntax,
  a semantics for what remains and a sound lowering relation. A static
  word calculation must agree with the chosen machine semantics; a
  proof of a dependent cast must not dynamically choose layout or ABI.

Candidate acceptance check at the interface: all executable dependencies
are retained algorithms with known representations; erased hypotheses
cannot be used to choose an observable value, branch, layout, or
resource action; casts justified by opaque evidence need a separate
representation-invariance argument, or a retained certified adapter. Check erasure/simulation against
results, ordered effects, ownership/borrowing, failures and divergence
where the runtime observes them. Do not infer licensing from isProp:
D(k) above is a proposition containing a projected value. Blindly
deleting the whole representation also deletes that data path. At
runtime an operation returning unit may write, trap or consume a linear
owner; removing it changes observable behavior. Conversely a certified
pure, total proof step with no relevant uses can be a candidate for
erasure. These are design criteria, not an implemented erasure theorem.

## Comparisons

[Lean on axioms and computation](https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/)
distinguishes kernel normalization, code generation with erased proofs,
and genuinely noncomputable dependencies such as classical choice.
[Agda runtime irrelevance](https://agda.readthedocs.io/en/stable/language/runtime-irrelevance.html)
checks where erased arguments can be used, separately from
[Agda's Prop](https://agda.readthedocs.io/en/stable/language/prop.html).
[Rocq SProp](https://rocq-prover.org/doc/master/refman/addendum/sprop.html)
and [extraction](https://rocq-prover.org/doc/master/refman/addendum/extraction.html)
give separate conversion and generated-code policies.
[F*'s erasure treatment](https://fstar-lang.org/tutorial/book/part4/part4_ghost.html)
distinguishes ghost and computational effects. The
[HoTT treatment](https://homotopytypetheory.org/book/) distinguishes
truncation, computation rules and identities of functions. None of these
policies is silently imported into Pre-Pie or PreRacket.

**Recommendation:** mathematical readiness for continued study, not
production readiness. Compare an explicit executable finite classifier
against the same specification proved via unique existence. Make the
smallest observable static-to-runtime contract and its soundness
obligations concrete before adding native truncation or promising that
logical existence can compile.
