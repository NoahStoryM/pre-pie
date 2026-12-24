#lang pre-pie
(define (t [w : Word]) : Word
  ((ann (λ ([x : Word]) x) (Π ([x : Word]) Word)) w))
