#lang pre-pie
(define (bad [A : U] [a : A]) : U
  (ann (Σ ([X : U] [y : X]) (Pair (= X y y) Null)) U))
