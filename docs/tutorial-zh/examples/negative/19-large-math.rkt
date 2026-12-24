#lang pre-pie
(require pre-pie/math/identity)
(imports sym)
; The ordinary library function is generic only over small A : U.
(define (bad [p : (= U Word Word)]) : (= U Word Word)
  (sym U Word Word p))
