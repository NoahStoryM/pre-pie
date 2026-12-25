#lang pre-pie
(define (f [a : Word]) : Word
  (define x a)
  (set! x : Word a)
  x)
