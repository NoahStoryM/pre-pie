#lang pre-pie
(define (bad [w : Word]) : (Π ([T : Type0]) (= T w w))
  (λ (T) (refl Word w)))
