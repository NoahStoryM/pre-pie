#lang pre-pie
(require (prefix-in r: "facade.rkt"))
(define (bad [w : Word]) : Word
  (define x w)
  (r:next x (r:sealed w))
  (match-define (r:assemble T y p) x)
  y)
