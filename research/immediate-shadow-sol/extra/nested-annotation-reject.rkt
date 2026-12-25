#lang pre-pie
(define (bad [w : Word]) : Word
  (((λ ([T : Type0]) : (Π ([U : Type0]) U) (λ (U) w)) Word) Word))
