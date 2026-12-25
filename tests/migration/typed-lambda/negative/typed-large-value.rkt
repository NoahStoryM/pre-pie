#lang pre-pie
(: invalid Type0)
(define invalid (λ ([A : Type0] [x : A]) : A x))
