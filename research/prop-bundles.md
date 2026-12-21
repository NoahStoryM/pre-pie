# Prop as a large collection of small propositions

Research only; [ordinary formation examples](experiments/coarsen/prop-bundles.pp).
Let IsProp(A)=Π(x,y:A).Id(A,x,y). For small A:U, this forms a small code.
The collection BProp=Σ(A:U).IsProp(A) instead forms **large** because
its domain is U. It is legal inline as a codomain in X→BProp, with small
types projected from its packages. It is not a term of U, and the
current declaration discipline cannot give it a normal small type alias
by writing (: Prop U). This is predicative and acyclic; it does not
classify U by itself. Returning that large collection as a small code
would require a separate sizing or universe design.

The #17 Refine criterion would require IsProp(IsProp(A)) uniformly to
make these certificates irrelevant in Id. Given h:IsProp(A), each point
contracts A around it, and based J makes its identity fibers hProps.
Thus hProp implies hSet, where IsSet(A)=Πx,y:A.IsProp(Id(A,x,y)).
For h,k:IsProp(A), their outputs are consequently equal **pointwise**.
The usual move to Id(IsProp(A),h,k) uses dependent funext or suitable
hProp Π closure. It is not established by this proof, nor do we claim it
is underivable without a model. The subobject claim is therefore open
even though packages check today. Logical equivalence of two propositions
does not yield identity of their codes; propositional extensionality or
univalence is additional.

## Connectives

| Goal | Available or missing |
| --- | --- |
| True | Derived contractible unit via Σ and Id. |
| Conjunction | Nondependent Σ; proposition-valued Σ over a proposition is a proposition by split, J and local witness equality. |
| Implication and ∀ | Ordinary Π supplies the type and computation. General proposition closure is a distinct claim; the usual proof uses dependent funext. |
| Mere ∃ | Σ gives an actual witness. Mere existence requires the truncation of that Σ or a suitable encoding with those rules. |
| Inclusive ∨ | A tagged sum would retain a branch, even when both sides hold. Mere disjunction requires a suitable sum and truncation or an equivalent eliminator. |
| False | Π(X:U).X is large and eliminates to small types when given an inhabitant. It is not an established small Empty with arbitrary dependent elimination. |

Quantifying over all small proposition packages in a Church encoding
does not yield a small code; proving the encoding a proposition and
its computation laws remains separate. For a genuine Boolean decision
function d, a reflection theorem relates P(x) to Id(Bool,d(x),true).
Local propositionhood does not supply such an algorithm or the proof
of reflection. Word selectors stand for two distinguishable functions
in a model, not a genuine dependent Boolean predecessor.

Use local propositionhood without a new universe or proof irrelevance
axiom. If a program requires mere existence, first study a precisely
sized per-fiber truncation and its elimination target/computation;
stronger computation may have consequences beyond the intended API
(compare the [HoTT library analysis](https://hott.github.io/Coq-HoTT/coqdoc-html/HoTT.Metatheory.TruncImpliesFunext.html)).
[HoTT Book §§3.3–3.7](https://homotopytypetheory.org/book/),
[Lean Prop](https://lean-lang.org/doc/reference/latest/The-Type-System/Propositions/),
[Agda Prop](https://agda.readthedocs.io/en/stable/language/prop.html), and
[Rocq SProp](https://rocq-prover.org/doc/master/refman/addendum/sprop.html)
distinguish their own stronger sort/irrelevance policies from this result.
