#lang pre-pie
(define (f [a : Word] [b : Word]) : (= Word b b)
  (define x a)
  (define p (refl Word x))
  (set! x b)
  p)
