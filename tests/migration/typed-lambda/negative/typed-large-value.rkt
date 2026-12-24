#lang pre-pie
(: invalid U)
(define invalid (λ ([A : U] [x : A]) : A x))
