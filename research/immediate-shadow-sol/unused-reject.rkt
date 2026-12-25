#lang pre-pie
(define (bad [w : Word]) : Word
 ((λ ([x : Type0] [x : Word]) : Word x) w w))
