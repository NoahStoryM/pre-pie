#lang pre-pie
(define (same [A : U] [a : A]) : (Pair A A)
  (typed-cons A a A a))
