# Each case is isolated. A nonzero exit is insufficient without a
# Pre-Pie diagnostic; this prevents accepting a missing import or host crash.
CASES = {
 "large-domain-pair": "(define (bad [a : Word]) : (Σ ([T : U]) T) (cons* U Word (λ ([T : U]) : U T) a))",
 "large-domain-first": "(define (bad [p : (Σ ([T : U]) T)]) : U (car* U (λ ([T : U]) : U T) p))",
 "large-family-output": "(define (bad [a : Word] [T : U]) : (Pair Word U) (cons* Word a (λ ([_ : Word]) : U U) T))",
 "large-ordinary-cons": "(define (bad [a : Word] [T : U]) : (Pair Word U) (cons Word a U T))",
 "large-ordinary-cdr": "(define (bad [p : (Pair Word U)]) : U (cdr Word U p))",
 "large-domain-second": "(define (bad [p : (Σ ([T : U]) T)]) : (split p (z U) ((T v) T)) (cdr* U (λ ([T : U]) : U T) p))",
 "neutral-eta-not-defeq": "(define (bad [A : U] [F : (-> A U)] [p : (Σ ([x : A]) (F x))]) : (= (Σ ([x : A]) (F x)) p (cons* A (car* A F p) F (cdr* A F p))) (refl (Σ ([x : A]) (F x)) p))",
 "nonvariable-not-abstracted": "(define (id [x : Word]) : Word x)\n(define (bad [a : Word]) : (Σ ([x : Word]) (= Word x x)) (list* Word (id a) (= Word a a) (refl Word a)))",
 "duplicate-shadows-first": "(define (bad [a : Word]) : (Σ ([u : Word] [v : Word]) (= Word u u)) (list* Word a Word a (= Word a a) (refl Word a)))",
 "old-unary-car-not-projection": "(define (bad [p : (Pair Word Word)]) : Word (car p))",
 "old-unary-cdr-not-projection": "(define (bad [p : (Pair Word Word)]) : Word (cdr p))",
}
CASES.update({
 "old-family-cons": "(define (bad [w : Word]) : (Σ ([x : Word]) (= Word x x)) (cons Word w (λ (x) (= Word x x)) (refl Word w)))",
 "bare-project": "(define bad : Word project-first)",
 "project-no-arity": "(define bad : Word (project-first))",
 "pack-no-expected-type": "(define (bad [a : Word]) : Word (split (pack a a) (z Word) ((x y) x)))",
 "old-pair": "(define bad : Word pair)",
 "old-1st": "(define bad : Word 1st)",
 "old-2nd": "(define bad : Word 2nd)",
})

CASES.update({
 "bare-project-second": "(define bad : Word project-second)",
 "project-first-call": "(define (bad [p : (Pair Word Word)]) : Word (project-first p))",
 "project-second-call": "(define (bad [p : (Pair Word Word)]) : Word (project-second p))",
 "large-ordinary-car": "(define (bad [p : (Pair U Word)]) : U (car U Word p))",
 "bad-dependent-tail": "(define (bad [w : Word]) : (Σ ([x : Word]) (= Word x x)) (cons* Word w (λ (x) (= Word x x)) null))",
})
