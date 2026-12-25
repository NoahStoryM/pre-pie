#lang pre-pie
; A type-valued family would be small if its codomain inhabited Type0.
; This particular dependent telescope contains Type0; it is large.
(define (bad [A : Type0]) : Type0
  (Σ ([T : Type0] [a : A]) T))
