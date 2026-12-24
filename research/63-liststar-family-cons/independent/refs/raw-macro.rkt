#lang pre-pie
(define-syntax-rule (identity z) z)
(define (raw-bare [A : U] [a : A]) : (Σ ([x : A]) (= A x x))
  (ann (cons a (refl A a)) (Σ ([x : A]) (= A x x))))
(define (raw-macro [A : U] [a : A]) : (Pair A (= A a a))
  (ann (cons (identity a) (refl A a)) (Σ ([x : A]) (= A a a))))
