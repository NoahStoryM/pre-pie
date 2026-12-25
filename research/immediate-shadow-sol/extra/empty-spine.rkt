#lang pre-pie
(define (good [w : Word]) : Word
  (((λ ([T : Type0]) : T w)) Word))
