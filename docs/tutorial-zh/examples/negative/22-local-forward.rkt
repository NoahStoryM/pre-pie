#lang pre-pie
(define (bad [w : Word]) : Word
  (define x y)
  (define y w)
  x)
