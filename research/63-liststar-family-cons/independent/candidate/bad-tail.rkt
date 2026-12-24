#lang pre-pie
(define (bad [A : U] [a : A] [b : A]) : (Σ ([x : A]) (= A x x))
  (typed-list* A a (= A a a) (refl A b)))
