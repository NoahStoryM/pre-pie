#lang pre-pie
(define (bad [x : Word] [z : Word]) : Word
  ((λ ([x : Word] [q : (= Word x x)]) : Word x) z (refl Word x)))
