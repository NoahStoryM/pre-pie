#lang pre-pie
(define-syntax-rule (identity z) z)
(define (bad [A : U] [a : A]) : (Σ ([x : A]) (= A x x))
  (typed-list*/source A (identity a) (= A a a) (refl A a)))
