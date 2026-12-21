# Strong normalization for the dependent-pair core

**Status:** a direct classical paper proof for the [frozen Σ calculus](https://github.com/NoahStoryM/pre-pie/tree/research/sigma-baseline), independently reproduced in a blind review. No new language rules, external
normalization theorem, or mechanization. Full contextual reduction is in
scope, including open motives and split branches. The Racket implementation
and fuel budget are not part of the theorem.

## 1. Raw reduction and substitution

First omit δ. Terms are raw scoped syntax modulo α. Parallel β/split
contraction extends the usual complete-development argument. Pi, Sigma and
pack have only component contractions. Split can contract all three
components under their binders; when the original scrutinee is already
a pack it can instead substitute the parallel-contracta of both fields
into the contracted branch. Parallel reduction commutes with simultaneous
capture-avoiding substitution by induction on its derivation. For the
triangle, when the original scrutinee is a pack, the component path can
still contract split at its root; the root path reaches the complete
development by the substitution lemma. The motive is erased on the root
path. When the original scrutinee is not a pack, use component contraction
in the triangle even if a new root redex has appeared. The corresponding
application cases are the standard parallel lambda proof.

Consequently raw reduction is confluent and convertible terms have a
common reduct. Rigid U, Pi, Sigma, and irreducible neutral heads are
disjoint; Pi/Sigma are injective in the domain and open family by common
reduction underneath the unchanged head. Conversion is a substitution
congruence. These arguments use neither typing nor termination.

## 2. Candidates and two partial tables

Let S be the strongly normalizing raw terms (open terms included).
Write [t] for a raw β/split conversion class. For purposes of saturation,
“neutral” means a variable, inert constant such as Word, application or
split, even if the last two are redexes. It excludes λ, pack and type
formers. A candidate is a subset of S closed under contraction (CR2) and
containing each neutral all of whose immediate reducts belong to it (CR3).
Fresh variables belong to every candidate; S itself is a candidate.
Finite branching gives a finite reduction height for each term in S.

Given candidate D for the domain and candidates E(a) for the fibres
[B[a/x]], constant on convertible a in D, define:

- Function candidate: f such that for each a∈D, f a∈E(a).
  Testing f on a fresh variable shows f∈S. Closure follows by congruence.
  For neutral f, prove f a∈E(a) by CR3 and induction on the height of a:
  no root λβ is possible; reducing f uses the hypothesis on its reducts;
  reducing a uses induction, with the same fibre.
- Pair candidate: p∈S such that every p→*pack(a,b) has a∈D and b∈E(a).
  Closure follows by reachability. For neutral p, any path to a pack
  begins with an immediate reduct; all those reducts are in the candidate
  and in S. This proves CR3.

Build a partial map K0 from raw classes to candidates. Seed the classes of
all normal neutral terms with S. At a successor stage add each Pi or Sigma
class whose domain, and all substituted fibre classes for realizers in
that domain, already have entries. Use the candidate constructors above.
Take unions at limits. There is no conflict: seed/constructor keys are
disjoint by raw confluence, and injectivity and substitution congruence
force all presentations of a constructor key to use the same domain and
pointwise fibre keys. Entries, once assigned, never change. The union
through ω1 is closed: raw syntax is countable, so the prerequisite
entries of each rule instance become available below one countable stage.
This is a set-theoretic construction on raw syntax, not a language
universe and not an inaccessible-cardinal assumption.

Define RU={t∈S | [t] has a K0 entry}. CR2 uses invariance of the class.
For CR3, any immediate reduct supplies the same key, or the irreducible
neutral itself is a seed; in either case the neutral is in S. U is not a
K0 key. Build K1 by the same closure from the immutable K0 plus [U]↦RU.
Agreement on K0 follows by the same key argument. **Validity of a key does
not assert that arbitrary representatives of its class normalize.**

## 3. Fundamental lemma

A simultaneous substitution ρ realizes a context when each image belongs
to the candidate of its declared type instantiated by the earlier images.
By mutual induction on declarative derivations, if ρ realizes Γ:

1. If Γ forms A small or large, Aρ is in S and its key is in K0 or K1,
   respectively.
2. If Γ types t at A, Aρ has a K1 key and tρ belongs to its candidate.

Variables follow from the substitution hypothesis; Word is a normal
neutral and belongs to RU. U is formed large only. Formation from t:U
uses both conjuncts of RU. In Pi/Sigma formation, the domain induction
hypothesis and the body hypothesis under *every* domain realizer give the
constructor key at the required level. Instantiating the binder by a fresh
variable gives SN of the open body itself. The components then give SN of
the type constructor. Small Pi/Sigma can therefore be typed at U.
Application uses the function candidate and substitution composition.
Conversion uses identity of raw-class keys and never normalizes arbitrary
untyped expansion steps.

For λ introduction, the body hypothesis gives the result candidate under
every substituted domain realizer and gives open-body SN on a fresh
variable. Apply CR3 to the λ-application and induct on the sum of body
and argument heights: root by the body hypothesis; body contraction by
CR2 after substitution; argument contraction using the unchanged fibre key.
Pack belongs to the pair candidate because every reachable pack consists
of reducts of the given fields, whose membership follows from CR2 and
invariance of the dependent fibre key.

For split, suppress the ambient ρ. Obtain a realized p from the
scrutinee, open SN of C and k using fresh variables in the motive and
dependent telescope, and a result candidate Q=K1([C[p/z]]) via motive formation at p. For each reachable pack(a,b),
pair membership gives a and b in their telescope candidates. Thus
k[a/x,b/y]∈Q by the branch hypothesis: C[pack(a,b)/z] and C[p/z] have
the same raw key. To prove split membership, induct on the sum of the
heights of p, C and k, using CR3 for split:
- The root step has the membership just proved.
- Reducing p narrows the set of reachable packs and preserves Q.
- Reducing C preserves Q by substitution.
- Reducing k preserves the branch premise by CR2 after simultaneous
  substitution.

In particular the proof does **not** erase the motive or require the
scrutinee to become a constructor. It covers large C=U, open branch
reductions and neutral scrutinees. Fresh variables realize the identity
substitution in each well-formed context prefix, proving open SN.

## 4. δ, preservation and conversion

For a finite ordered checked signature, fully expand transparent bodies
in declaration order. Keep opaque identities as distinct rigid variables
with their expanded types in a leading context. Induction on declaration
order together with weakening shows the expansion preserves formation and
typing. Expansion commutes with substitution; conversion is preserved by
the step simulation, which does not assume SN. Opaque bodies are checked
but never unfolded by conversion. Every β/split step maps to a positive
β/split step, even under a binder; δ maps to equality. Thus an infinite
sequence would need an infinite pure-δ suffix. Give each transparent
occurrence the weight 1 plus the sum of the weights of earlier transparent
occurrences in its body. The summed weight strictly decreases on any such
δ step. For confluence, at each end of a source fork expand δ fully, then
join the expanded terms by raw β/split confluence.

Weakening, substitution and context conversion extend underneath the
one motive binder and the dependent pair of branch binders. At the
split root, invert pack, align its telescope by Sigma injectivity, and
substitute in dependency order; the type is C[pack(a,b)/z]. For
congruence, the scrutinee and motive cases use conversion of the
affected instantiated types; the branch case uses induction. λβ uses
ordinary substitution; δ uses the corresponding checked body and
weakening. This yields preservation of the declarative judgments, not
preservation of source synthesis mode.

**Consequence:** unbounded compatible normalization and comparison of
α-normal forms decide conversion on two well-typed terms or formed
types. Soundness uses the paths to the normal forms, completeness uses
confluence. No rule equates reassembled projections with a neutral pair.

## 5. Bidirectionality and remaining obligations

For the ideal unfuelled source rules, induction on the checking and
formation derivations yields declarative soundness, with ascription
erasure, context conversion and substitution. Derived projections use
split and car(pack) β, not η. For the prescribed modes/ascriptions a
syntax-directed algorithm finds any derivation in those modes; conversion
and head exposure terminate on its formed inputs. This does not establish
general inference, completeness on arbitrary unannotated declarative
syntax, or an annotation-insertion theorem. For example a typed split
can synthesize S but reduce to bare pack, which only checks.

The prototype's finite fuel may still yield an inconclusive result.
A machine-checked proof and an implementation-refinement argument
(including its de Bruijn substitution, scope handling and elaborator)
remain open. These results justify taking Id to a **separate design
review**; adding J introduces new reduction and semantic cases, so this
proof alone neither proves that larger calculus nor authorizes its
implementation.
