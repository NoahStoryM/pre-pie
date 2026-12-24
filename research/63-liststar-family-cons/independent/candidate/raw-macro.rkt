#lang pre-pie
(define-syntax-rule (identity z) z)
(define (raw-bare [A : U] [a : A]) : (Σ ([x : A]) (= A x x))
  (typed-list*/source A a (= A a a) (refl A a)))
(define (raw-macro [A : U] [a : A]) : (Pair A (= A a a))
  (typed-list*/source A (identity a) (= A a a) (refl A a)))
