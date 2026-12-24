#lang pre-pie
(define (bad [A : U] [a : A]) : (Σ ([x : A] [y : A]) (= A x x))
  (typed-list*/shadow A a A a (= A a a) (refl A a)))
