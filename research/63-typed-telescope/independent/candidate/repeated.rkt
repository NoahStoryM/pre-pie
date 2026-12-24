#lang pre-pie
(define (repeat [A : U] [a : A]) : (Σ ([x : A]) (Σ ([y : A]) (Pair (= A y y) Null)))
  (typed-list A a A a (= A a a) (refl A a)))
