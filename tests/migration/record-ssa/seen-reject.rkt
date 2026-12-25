#lang pre-pie
(require (prefix-in r: "facade.rkt"))
(define (bad [q : r:API] [w : Word]) : Word
  (define x w)
  (r:next x w)
  (match-define (r:assemble T x p) q)
  (define x w)
  x)
