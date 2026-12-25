#lang pre-pie
(require pre-pie/math/identity)
; The ordinary library function is generic only over small A : Type0.
(define (bad [p : (= Type0 Word Word)]) : (= Type0 Word Word)
  (sym Type0 Word Word p))
