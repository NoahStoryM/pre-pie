#lang pre-pie
(define (bad [A : U] [a : A]) : (List A A)
  (typed-list* A a A a Null null))
