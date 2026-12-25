#lang pre-pie
(define (bad [w : Word]) : (Π ([T : Type0] [T : Type0]) T) (λ (T T) w))
