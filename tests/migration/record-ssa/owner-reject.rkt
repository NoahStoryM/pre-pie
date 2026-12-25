#lang pre-pie
(require (prefix-in r: "facade.rkt"))
(define (bad [q : r:API] [w : Word]) : Word
  (define x w)
  (match-define (r:assemble T x p) q)
  (r:next x w)
  w)
