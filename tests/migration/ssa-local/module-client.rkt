#lang pre-pie
(require "module-facade.rkt")
(require (prefix-in m: (only-in pre-pie/base set!)))
(define (client [a : Word] [b : Word]) : (= Word b b)
  (define x a)
  (next x b)
  (m:set! x a)
  (step x b)
  (refl Word x))
