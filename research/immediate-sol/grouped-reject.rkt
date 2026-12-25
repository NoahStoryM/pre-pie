#lang pre-pie
(define (bad [w : Word]) : Word
  (((λ ([T : Type0] [U : Type0]) : U w) Word) Word))
