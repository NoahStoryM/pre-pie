#lang pre-pie
(record simple ([x : Word]) #:type-name Simple)
(define-syntax-rule (only-def p v) (define p : Simple v))
(define (bad [w : Word]) : Word
  (only-def q (simple w)))
