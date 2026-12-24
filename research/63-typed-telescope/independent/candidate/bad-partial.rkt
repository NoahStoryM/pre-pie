#lang pre-pie
(define (bad [A : U] [a : A]) : (-> A (Pair A A))
  (typed-cons A a))
