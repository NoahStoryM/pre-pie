#lang pre-pie
(define id
  (λ ([A : U]) : (Π ([x : A]) A)
    (λ ([x : A]) : A x)))
