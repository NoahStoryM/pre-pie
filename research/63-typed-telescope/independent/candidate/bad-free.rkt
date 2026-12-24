#lang pre-pie
(define (bad [A : U] [a : A]) : (Pair A A)
  (typed-cons A absent A a))
