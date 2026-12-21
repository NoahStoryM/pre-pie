# Refine as a proposition-fibered projection

Research-only result for [#16](https://github.com/NoahStoryM/pre-pie/issues/16).
[Executable ordinary terms](experiments/refine/subset.pp) and
[checks](experiments/refine/check.rkt) run on the frozen Id baseline
3672fb4778adb7881437941233aeea602fad1804. No language rules, public keywords
or runtime machinery changed.

## Derivation and counterexample

For small A and P:A→U, set S=Σ(x:A).P(x). Formation is Σ formation,
introduction is pack(x,p), inclusion i is the first projection, membership
can be the second projection, and dependent elimination is split. A raw
Σ carries data; it is not an unconditional subset.

Require a checked local witness H : Πx:A.Πp,q:P(x).Id(P(x),p,q).
Applying congruence of pack(x,−) to H(x,p,q) yields
Id(S,pack(x,p),pack(x,q)). Still, the two packs with distinct neutral
witnesses have different normal forms and refl at their identity is
rejected. H explains propositional equality, not conversion, erasure,
or existence of a witness. For endpoints x,y related by e:Id(A,x,y),
split then J transport the first certificate; H compares it with the
second, giving a path of pairs. The implementation checks this
point-injectivity for arbitrary members and a composite nested example.

The stronger inclusion criterion is that every homotopy fiber is a
proposition. A fiber Σ(r:S).Id(A,i(r),x) has maps to and from P(x):
transport the second field along the given path, and send p to
pack(pack(x,p),refl). The first composite is β; split then J establish
the other pointwise inverse (no function extensionality). Thus the fiber
is a proposition iff P(x) is. The experiment checks both maps and the
conditional fiber-is-prop proof. Plain point-injectivity into a higher
type does not imply an embedding: a contractible total path space
Σ(x:A).Id(A,a,x) maps into A, with fiber Id(A,a,x), which need not be
a proposition. For a set-level base, the embedding is the intended
subobject. Generic library parameters range over small types; explicitly
formed larger motives can use J but are not coded in U.

**Countermodel, not just failed refl.** Use the finite-set semantics of
the core: U indexes hereditarily finite sets, Word={0,1}, with dependent
finite sums/products and discrete Id; large formation uses ambient sets,
without U:U. Interpret checked opaque declarations by their bodies in
the model but do not unfold them in syntax. Put Endo=Word→Word, take
x=λw.w, and let P be constant Word→Word→Word. The closed left and right
selectors give different witnesses at (0,1). The two packs have the
same first projection but denote different pairs, so their Id is empty
in this model. Sealing the same representation does not change this
fact. The code also checks the conditional implication from uniform
projection injectivity to every small type being a proposition; it does
not assert that premise.

## Seal, computation and nesting

Use one checked opaque dependent Σ package for carrier and operations.
The package is large and its carrier projection is a neutral small
type. The minimal interface exports a constructor, inclusion,
point-injectivity and inclusion-of-construction as an Id law. Unlike
the transparent β law, the opaque version does not normalize to the
underlying value; clients use the exported path. Direct cdr/pack at that
carrier and conversion to the visible representation or another seal
are refused. This is a checked opacity boundary, not a module system,
proof of contextual noninterference, or proof erasure.

An arbitrary interface containing only construction, inclusion, β and
point-injectivity does **not** specify the image: if P is empty its
constructor and β may be vacuous while the carrier is not empty.
The fuller checked package also exposes an intentional member(r):
P(view(r)). This differs from extracting a stored witness by direct
projection on the abstract carrier. Where membership data should not be
exposed, specify existence or appropriate respectful elimination as a
separate interface decision. An opaque client gets exactly the declared
laws: the checked transparent embedding theorem is not inferred from
the thin interface. No erasure semantics exists in this experiment.

Nested Σ(r:S).Q(r) can have Q depend on r; the checked QD fixture depends
on the public inclusion of r, not hidden data. Transparent reassociation
to Σ(x:A).Σ(p:P(x)).Q(pack(x,p)) has explicit maps with pointwise inverse
paths, not judgmental Σ-η. Removing dependence on p needs a separate
descent/independence argument. Compose the two inclusions via their
checked paths; no implicit conversions are used.

## Design choices and next gate

- **Local hProp first.** A predicate is a family with supplied local
  witness uniqueness. It requires neither a special universe nor global
  proof irrelevance. H does not produce a proof of membership.
- **Arbitrary proof-relevant input.** If membership means mere
  inhabitation, a per-fiber propositional truncation would suffice:
  Σ(x:A).‖P(x)‖ with injection, proposition property and elimination
  into propositions. Truncating the whole Σ would wrongly identify
  different base values. No general small encoding of this eliminator
  is established here, nor a theorem ruling out all encodings. An
  impredicative quantification over small proposition codes is not a
  small type in this core. Judgmental irrelevance or runtime erasure
  would require separate typing, conversion and elimination arguments.
- **Setoids and category theory.** A setoid can expose equality via i
  with only respectful clients; this is not kernel Id. Refine restricts
  the carrier and inherits its relation; Coarsen changes the public
  equivalence relation. In Set, monos over fixed A up to commuting
  isomorphism are subobjects and characteristic maps to 2 classify
  them via pullback. A native subobject classifier, resizing or
  extensional equality of predicates is not supplied by this result.
- **Comparisons.** [HoTT Book](https://homotopytypetheory.org/book/)
  §§2.7, 3.7, 4.6 for Σ paths, truncation and embeddings;
  [Lean subtypes](https://lean-lang.org/doc/reference/latest/Basic-Types/Subtypes/),
  [Agda Prop](https://agda.readthedocs.io/en/stable/language/prop.html),
  [Rocq SProp](https://rocq-prover.org/doc/master/refman/addendum/sprop.html)
  for stronger conversion or formation choices; and
  [F* refinement/universes](https://fstar-lang.org/tutorial/book/part2/part2_universes.html)
  for native refinement and squashing. These are comparisons, not axioms
  used in the experiment.

Recommendation: keep proof-relevant Σ for certificates and use checked
hProp fibers for subset semantics. No new core rule for that goal.
Proceed to a separate setoid or sealed classifier-image Coarsen study
with a respectful eliminator; do not infer a native quotient or
representative extraction rule.
