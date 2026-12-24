#lang pre-pie
(define (bad [A : U] [a : A] [b : A]) : (Σ ([x : A]) (Pair (= A x x) Null))
  (typed-list A a (= A a a) (refl A b)))
