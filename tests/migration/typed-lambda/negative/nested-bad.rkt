#lang pre-pie
(define (invalid [x : Word]) : Word ((λ ([y : Word]) : Word Word) x))
