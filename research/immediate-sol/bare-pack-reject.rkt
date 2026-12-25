#lang pre-pie
(define (bad [w : Word]) : Word
  ((λ (p) w) (pack w w)))
