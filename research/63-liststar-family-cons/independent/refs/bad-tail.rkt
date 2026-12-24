#lang pre-pie
(define (bad [A : U] [a : A] [b : A]) : (Σ ([x : A]) (= A x x))
  (ann (cons a (refl A b)) (Σ ([x : A]) (= A x x))))
