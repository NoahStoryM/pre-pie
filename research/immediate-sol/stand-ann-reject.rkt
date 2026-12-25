#lang pre-pie
(define (bad [w : Word]) : (Π ([T : Type0]) T)
  (ann (λ (T) w) (Π ([T : Type0]) T)))
