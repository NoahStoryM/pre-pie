# Each case is isolated. A nonzero exit is insufficient without a
# Pre-Pie diagnostic; this prevents accepting a missing import or host crash.
CASES = {
 "large-domain-pair": "(define (bad [a : Word]) : (Σ ([T : Type0]) T) (cons* Type0 Word (λ ([T : Type0]) : Type0 T) a))",
 "large-domain-first": "(define (bad [p : (Σ ([T : Type0]) T)]) : Type0 (car* Type0 (λ ([T : Type0]) : Type0 T) p))",
 "large-family-output": "(define (bad [a : Word] [T : Type0]) : (Pair Word Type0) (cons* Word a (λ ([_ : Word]) : Type0 Type0) T))",
 "large-ordinary-cons": "(define (bad [a : Word] [T : Type0]) : (Pair Word Type0) (cons Word a Type0 T))",
 "large-ordinary-cdr": "(define (bad [p : (Pair Word Type0)]) : Type0 (cdr Word Type0 p))",
 "large-domain-second": "(define (bad [p : (Σ ([T : Type0]) T)]) : (split p (z Type0) ((T v) T)) (cdr* Type0 (λ ([T : Type0]) : Type0 T) p))",
 "neutral-eta-not-defeq": "(define (bad [A : Type0] [F : (-> A Type0)] [p : (Σ ([x : A]) (F x))]) : (= (Σ ([x : A]) (F x)) p (cons* A (car* A F p) F (cdr* A F p))) (refl (Σ ([x : A]) (F x)) p))",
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
 "large-ordinary-car": "(define (bad [p : (Pair Type0 Word)]) : Type0 (car Type0 Word p))",
 "bad-dependent-tail": "(define (bad [w : Word]) : (Σ ([x : Word]) (= Word x x)) (cons* Word w (λ (x) (= Word x x)) null))",
})
