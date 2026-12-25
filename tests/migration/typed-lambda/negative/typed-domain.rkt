#lang pre-pie
(: invalid (-> Word Word))
(define invalid (λ ([x : Type0]) : Type0 x))
