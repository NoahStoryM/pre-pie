#lang pre-pie
(require "family.rkt")
(imports family-cons)
(define (bad [A : U] [a : A]) : (Σ ([X : U]) X)
  (family-cons U A (lambda (X) X) a))
