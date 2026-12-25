#lang pre-pie
(define (bad [w : Word]) : Word ((ann (λ (T) w) (Π ([T : Type0]) T)) Word))
