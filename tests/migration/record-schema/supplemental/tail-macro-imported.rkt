#lang pre-pie
(require "provider.rkt")
(define-syntax-rule (only-def p v) (define p : Simple v))
(define (bad [w : Word]) : Word
  (only-def q (simple w)))
