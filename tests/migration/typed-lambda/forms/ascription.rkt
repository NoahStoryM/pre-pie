#lang pre-pie
(define id (ann (λ (A x) x) (Π ([A : U] [x : A]) A)))
