#lang pre-pie
(require "family.rkt")
(imports family-cons)
(define (bad [A : U] [a : A]) : (Pair A U)
  (family-cons A a (lambda (x) U) A))
