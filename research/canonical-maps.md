# Constructor-owned canonical maps

Design follow-up to [#10](https://github.com/NoahStoryM/pre-pie/issues/10#issuecomment-7920703902).
The independent blind review validated uniqueness for fixed endpoints under
the following hypotheses. No language changes. Contrast the wider system in
[Luo, Soloviev and Xue, Coercive subtyping](https://www.cs.rhul.ac.uk/~zhaohui/Subtyping12J.pdf);
its coherence and conservativity results do not transfer automatically.

## C0

At a check boundary with synthesized S and known formed expected T, prefer
S≡T. Otherwise consider only constructor-owned maps:
inc:Refine(A,P)→A and class:A→Coarsen(A,R). The carrier and map are fixed
by a stable normalized key, not spelling, proof search or import order.
The constructor checks saturation of P or the lawful coarser equivalence R.
Elaborator inserts the explicit chain once; Kernel rechecks it without
changing conversion. No inverse, arbitrary user edge, instance search,
variance, guesses in synthesis, or discovery behind opaque heads.

Disjoint visible wrapper heads have one carrier each, a proper normalized
subterm. Any path is inc* then class*: after a class map the outer
Coarsen head prevents an inc. Peel Refine from S and Coarsen from T,
reversing the latter chain. Both spines strictly shorten. If they shared
two keys, proper-subterm descent orders them the same way: continuing from
the larger to the smaller would require the larger to be both Refine and
Coarsen. Thus exactly one path when the spines meet, including composites.
Termination is conditional on conversion and rigid wrapper invariants.
Budget exhaustion is inconclusive. Arbitrary additional edges require
well-foundedness and judgmentally commuting diamonds, or rejection.
Propositional equality of outputs does not silently replace that condition.

This is not coherence across different synthesized types, annotations,
metavariable solutions, or transparency policies. A neutral type can
become recognizable only after instantiation. Transparent aliases have
the same keys; an ordinary definition is not generative. A transparent
Refine-to-Σ expansion erases its syntax head; recognizing old spelling
would violate conversion stability. A prototype needs a stable wrapper
view or must keep explicit maps. Opaque interfaces need a separately
checked export policy before participating.

## Witnesses and boundaries

- Given f:Π(q:Parity).B(q), x:Even, elaborate f(class(inc x)) and
  synthesize B(class(inc x)). Neither raw x nor a representative may
  replace the checked argument. Arbitrary F:U→U does not lift a coercion.
- Integer checks at Parity or Sign when chosen by the expected type.
  Even checks at Integer and Parity. Parity does not check back at
  Integer or across to Sign. Both quotients have two classes, but 0 and 1
  agree only in Sign; mathematical isomorphism is not type equality.
- Check nested inc;inc;class;class. Reject A→Refine(Coarsen(A,R),P)
  and Coarsen(Refine(A,P),R)→A. If unrestricted registration admitted
  class(n+1) in addition to class(n), Even→Parity would have distinct
  outcomes; do not choose by import order.
- Neither raw even? nor positive? expecting Integer takes a Parity
  argument. An explicit respectful descent of even? exists; 1 and −1
  refute descent of positive?. Protect this boundary across equality,
  hashing, patterns, dependent elimination and FFI.

Setoids explain both operations: restrict the carrier and inherit its
equality, or coarsen observation equality and expose classes. Bare
evidence Σ and a setoid with public representatives do not provide the
same contracts as proof-irrelevant refinement and abstract quotient.
Try sealed classifier images and local checked maps before native
quotients. Source omission is not erasure: refinement evidence and
representation need a proof; a retained classifier can compute. First
consider only reusable snapshot quotients in the linear setting, not
owners or permissions. C0 unifies the surface action, not general
subtyping or ownership, layout, and equality rules.
