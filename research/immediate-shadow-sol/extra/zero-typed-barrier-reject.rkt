#lang pre-pie
(define (f [w : Word]) : Word
 ((λ () : (Π ([T : Type0]) T) (λ (T) w)) Word))
