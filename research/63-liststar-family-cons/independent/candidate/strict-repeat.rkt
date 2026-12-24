#lang pre-pie
(define (bad [A : U] [a : A]) : (Σ ([x : A] [y : A]) (= A y y))
  (typed-list* A a A a (= A a a) (refl A a)))
