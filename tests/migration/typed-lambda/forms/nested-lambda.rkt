#lang pre-pie
(define id
  (λ ([A : Type0]) : (Π ([x : A]) A)
    (λ ([x : A]) : A x)))
