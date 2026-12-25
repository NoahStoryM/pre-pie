#lang pre-pie
(define (bad [w : Word]) : Word
  ((λ ([T : Type0]) : T w) Word))
