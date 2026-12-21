# Pre-Pie

Pre-Pie is an independent Racket research project for a small, typed language of static computation. It does not depend on the PreRacket implementation.

## First experiment

- A writable universe `U` of small types and a separate large formation judgment; never `U : U`.
- A single binding and application model: `Pi`, `lambda`, application, and derived nondependent arrows.
- The same `define` for ordinary typed definitions and type constructors. Transparent definitions unfold; checked opaque definitions retain their identity.
- Bidirectional source checking and capture-avoiding α/β/δ conversion. η is not assumed. Define mathematical rules independently of parser and normalizer choices.
- Use `Word`, `Pair`, `PairOf`, and higher-order `Twice` to demonstrate `Four ≡ (Pair Point Point)`. Include dependent instantiation, scope and opacity counterexamples, no self-classification or recursive δ, and an independent reduction oracle.
- Racket provides host modules and syntax infrastructure; it is not part of Pre-Pie's object language. Do not admit arbitrary host computation into conversion.

No universe hierarchy, Refine, inductives, general recursion, proof search, QTT, resource semantics, or machine backend in this first experiment. Passing tests is evidence about an implementation, not a proof of normalization or consistency.

## Research links

- [PreRacket long-term roadmap (#186)](https://github.com/NoahStoryM/pre-racket/issues/186)
- [Pre-Pie design study and project plan (#185)](https://github.com/NoahStoryM/pre-racket/issues/185#issuecomment-7915045342)
- [F* / Low* research (#1)](https://github.com/NoahStoryM/pre-pie/issues/1), separate from prototype scope
- [Independent resource calculus (#187)](https://github.com/NoahStoryM/pre-racket/issues/187)

Implementation candidates and independent review evidence are submitted separately from this charter. The future PreRacket boundary is checked static information, not backend code or resource authority granted by user terms.
