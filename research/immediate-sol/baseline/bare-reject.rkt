#lang pre-pie
(define (bad [w : Word]) : Word ((λ (T) w) Word))
