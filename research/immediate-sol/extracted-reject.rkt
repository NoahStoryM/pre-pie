#lang pre-pie
(define (bad [w : Word]) : Word
  (let ([f : (Π ([T : Type0]) T) (λ (T) w)]) (f Word)))
