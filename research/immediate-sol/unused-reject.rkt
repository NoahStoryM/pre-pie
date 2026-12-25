#lang pre-pie
(define (bad [w : Word]) : Word
  ((λ ([_ : Type0]) : Word w) w))
