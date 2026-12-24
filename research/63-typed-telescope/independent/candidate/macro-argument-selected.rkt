#lang pre-pie
(define-syntax-rule (idexpr z) z)
(define (macro-argument [A : U] [a : A]) : (Σ ([x : A]) (= A x x))
  (typed-cons A (idexpr a) (= A a a) (refl A a)))
