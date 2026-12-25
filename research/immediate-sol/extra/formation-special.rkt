#lang pre-pie
(define (good [w : Word]) : (= Word w w)
  ((ann (λ (T) (refl Word w)) (Π ([T : Type0]) (= T w w))) Word))
