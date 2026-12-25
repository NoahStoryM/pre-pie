#lang pre-pie
(define id (ann (λ (A x) x) (Π ([A : Type0] [x : A]) A)))
